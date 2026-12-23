import 'dart:async';

import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_settings.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_cubit.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_photo_gallery.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart'
    show QueueResult;
import 'package:chantier_mobile/features/materials/data/photo_capture.dart';
import 'package:chantier_mobile/features/materials/data/photo_files.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/reason_sheet.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/request_widgets.dart';
import 'package:chantier_mobile/features/materials/presentation/widgets/text_prompt_dialog.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Depense editable (`Submitted`, `NeedsInfo` seulement, ADR 0023).
bool cashExpenseIsEditable(String status) =>
    status == 'Submitted' || status == 'NeedsInfo';

/// Detail d'une depense : montant, categorie, beneficiaire, remarque, statut, motif du
/// controleur, justificatifs ; actions **Corriger**, **Annuler**, **Renvoyer** (si `NeedsInfo`)
/// et **Ajouter un justificatif**.
class CashExpenseDetailScreen extends StatefulWidget {
  const CashExpenseDetailScreen({
    required this.userId,
    required this.repository,
    required this.capture,
    required this.files,
    required this.viewer,
    required this.onEdit,
    this.onReview,
    super.key,
  });

  final String userId;
  final CashRepository repository;
  final PhotoCapture capture;
  final PhotoFiles files;
  final CashPhotoViewer viewer;
  final void Function(CashExpenseView view) onEdit;

  /// « A verifier » : une saisie de cette depense est refusee ou en conflit.
  final void Function(CashExpenseView view)? onReview;

  @override
  State<CashExpenseDetailScreen> createState() =>
      _CashExpenseDetailScreenState();
}

class _CashExpenseDetailScreenState extends State<CashExpenseDetailScreen> {
  bool _busy = false;
  CashSettings _settings = const CashSettings();

  @override
  void initState() {
    super.initState();
    unawaited(_loadSettings());
  }

  Future<void> _loadSettings() async {
    final settings = await widget.repository.settings();
    if (mounted) setState(() => _settings = settings);
  }

  Future<void> _cancel() async {
    final view = context.read<CashExpenseDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final reason = await showReasonSheet(
      context,
      title: l10n.cashExpenseCancelReasonTitle,
      reasons: _settings.reasons['expenseCancellation'] ?? const ['Other'],
      confirmLabel: l10n.cashExpenseCancelConfirm,
      noteMaxLength: _settings.noteMaxLength,
      labelFor: cashReasonLabel,
    );
    if (reason == null || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.cancelExpense(
      view: view,
      userId: widget.userId,
      clientId: generateClientId(),
      label: cashAmountText(view.row.amount),
      reasonCode: reason.code,
      reasonNote: reason.note,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.cashExpenseCancelled
              : l10n.cashExpenseAlreadyQueued,
        ),
      ),
    );
  }

  Future<void> _resubmit() async {
    final view = context.read<CashExpenseDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final reply = await showTextPromptDialog(
      context,
      title: l10n.cashExpenseResubmitTitle,
      hint: l10n.cashExpenseResubmitHint,
      confirmLabel: l10n.cashExpenseActionResubmit,
    );
    if (reply == null || !mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.resubmitExpense(
      view: view,
      userId: widget.userId,
      clientId: generateClientId(),
      label: cashAmountText(view.row.amount),
      reply: reply,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result == QueueResult.queued
              ? l10n.cashExpenseResubmitted
              : l10n.cashExpenseAlreadyQueued,
        ),
      ),
    );
  }

  Future<void> _addPhotos() async {
    final view = context.read<CashExpenseDetailCubit>().state.view;
    if (view == null || _busy) return;
    final l10n = AppLocalizations.of(context);
    final taken = await widget.capture.takePhoto();
    if (taken == null || !mounted) return;
    final photo = await widget.files.importCaptured(
      source: taken,
      ownerUserId: widget.userId,
      clientId: generateClientId(),
      takenAt: DateTime.now().toUtc(),
      maxBytes: _settings.maxPhotoBytes,
    );
    if (!mounted) return;
    setState(() => _busy = true);
    final result = await widget.repository.addPhotos(
      view: view,
      userId: widget.userId,
      photos: [photo],
      photoLabel: l10n.cashExpensePhotoLabel,
      maxPhotos: _settings.maxPhotosPerExpense,
    );
    if (!mounted) return;
    setState(() => _busy = false);
    unawaited(HapticFeedback.mediumImpact());
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case CashSaved():
      case CashAlreadySaved():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.cashExpensePhotoAdded)),
        );
      case CashTooManyPhotos():
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.cashExpenseTooManyPhotos(_settings.maxPhotosPerExpense),
            ),
          ),
        );
      case CashUnchanged():
      case CashBusy():
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final state = context.watch<CashExpenseDetailCubit>().state;
    final view = state.view;

    if (!state.loaded || view == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.cashBoxDetailExpensesTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final row = view.row;
    final editable = cashExpenseIsEditable(row.status);
    final canAddPhoto =
        editable &&
        row.photoCount + row.pendingPhotoCount < _settings.maxPhotosPerExpense;

    return Scaffold(
      appBar: AppBar(title: LtrText(row.number ?? l10n.requestPendingSend)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSizes.screenPadding),
          children: [
            Text(
              cashAmountText(row.amount),
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(row.categoryNameFr, style: theme.textTheme.bodyLarge),
            Text(Formatters.isolateLtr(Formatters.date(row.date))),
            if (row.beneficiaryName != null) Text(row.beneficiaryName!),
            if (row.note != null) ...[
              const SizedBox(height: 8),
              Text(row.note!),
            ],
            const SizedBox(height: 12),
            StateBadge(
              icon: Icons.info,
              text: cashExpenseStatusLabel(l10n, row.status),
              color: AppColors.primary,
            ),
            if (view.needsCheck && widget.onReview != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FilledButton(
                  onPressed: () => widget.onReview!(view),
                  child: Text(l10n.pendingView),
                ),
              ),
            if (row.reviewNote != null) ...[
              const SizedBox(height: 16),
              Text(
                l10n.cashExpenseReviewNoteLabel,
                style: theme.textTheme.titleSmall,
              ),
              Text(row.reviewNote!),
            ],
            if (row.holderReply != null) ...[
              const SizedBox(height: 16),
              Text(
                l10n.cashExpenseHolderReplyLabel,
                style: theme.textTheme.titleSmall,
              ),
              Text(row.holderReply!),
            ],
            const SizedBox(height: 16),
            Text(
              l10n.cashExpensePhotosTitle,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (state.photos.isEmpty)
              Text(l10n.cashExpenseNoPhotos)
            else
              StreamBuilder<List<PendingCashPhotoFileRow>>(
                stream: widget.repository.watchPendingPhotoFiles(widget.userId),
                builder: (context, snapshot) => CashPhotoGallery(
                  photos: state.photos,
                  viewer: widget.viewer,
                  files: widget.files,
                  ownerUserId: widget.userId,
                  pendingPaths: {
                    for (final file
                        in snapshot.data ?? const <PendingCashPhotoFileRow>[])
                      file.clientId: file.relativePath,
                  },
                ),
              ),
            if (canAddPhoto)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: OutlinedButton.icon(
                  onPressed: _busy ? null : _addPhotos,
                  icon: const Icon(Icons.photo_camera),
                  label: Text(l10n.cashExpenseActionAddPhoto),
                ),
              ),
            const SizedBox(height: 24),
            if (editable) ...[
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy ? null : () => widget.onEdit(view),
                  child: Text(l10n.cashExpenseActionCorrect),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (row.status == 'NeedsInfo') ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _busy ? null : _resubmit,
                  child: Text(l10n.cashExpenseActionResubmit),
                ),
              ),
              const SizedBox(height: 8),
            ],
            if (editable)
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _busy ? null : _cancel,
                  child: Text(l10n.cashExpenseActionCancel),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
