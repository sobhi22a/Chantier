import 'dart:async';
import 'dart:typed_data';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/cash/data/cash_follow_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_photo_viewer.dart';
import 'package:chantier_mobile/features/cash/presentation/widgets/cash_follow_widgets.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Une depense vue par la direction : detail, justificatifs et controle (approuver, demander un
/// complement, rejeter, annuler le controle). Jamais sa propre depense, jamais sur une caisse
/// cloturee ; le serveur refuse de toute facon.
class CashFollowExpenseScreen extends StatefulWidget {
  const CashFollowExpenseScreen({
    required this.remote,
    required this.viewer,
    required this.boxId,
    required this.expenseId,
    required this.userId,
    required this.canControl,
    super.key,
  });

  final CashFollowRemote remote;
  final CashPhotoViewer viewer;
  final String boxId;
  final String expenseId;
  final String userId;

  /// `CashExpenses.Control`.
  final bool canControl;

  @override
  State<CashFollowExpenseScreen> createState() =>
      _CashFollowExpenseScreenState();
}

class _CashFollowExpenseScreenState extends State<CashFollowExpenseScreen> {
  CashExpenseDetailResponse? _expense;
  var _boxOpen = false;
  ApiException? _error;
  var _loading = true;
  var _sending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final expense = await widget.remote.expense(
        widget.boxId,
        widget.expenseId,
      );
      final box = await widget.remote.box(widget.boxId);
      if (!mounted) return;
      setState(() {
        _expense = expense;
        _boxOpen = box.cashBox.status == CashBoxStatus.open;
        _loading = false;
      });
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = error;
      });
    }
  }

  /// Envoie un controle, puis relit la depense (aussi en cas d'echec : version perimee).
  Future<void> _send(Future<void> Function() action, String done) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text(done)));
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(l10n, error))),
      );
    }
    if (!mounted) return;
    setState(() => _sending = false);
    await _load();
  }

  Future<String?> _askNote(String title, String label) =>
      showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _NoteSheet(title: title, label: label),
      );

  Future<void> _requestInfo(CashExpenseDetailResponse expense) async {
    final l10n = AppLocalizations.of(context);
    final note = await _askNote(
      l10n.cashFollowRequestInfo,
      l10n.cashFollowRequestInfoNote,
    );
    if (note == null) return;
    await _send(
      () => widget.remote.requestInfo(expense, note: note),
      l10n.cashFollowRequestInfoDone,
    );
  }

  Future<void> _undo(CashExpenseDetailResponse expense) async {
    final l10n = AppLocalizations.of(context);
    final note = await _askNote(l10n.cashFollowUndo, l10n.cashFollowUndoNote);
    if (note == null) return;
    await _send(
      () => widget.remote.undoReview(expense, note: note),
      l10n.cashFollowUndone,
    );
  }

  Future<void> _reject(CashExpenseDetailResponse expense) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final List<String> reasons;
    try {
      reasons = await widget.remote.rejectionReasons();
    } on ApiException catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(apiErrorMessage(l10n, error))),
      );
      return;
    }
    if (!mounted) return;
    final choice = await showModalBottomSheet<(String, String?)>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _RejectSheet(reasons: reasons),
    );
    if (choice == null) return;
    await _send(
      () =>
          widget.remote.reject(expense, reasonCode: choice.$1, note: choice.$2),
      l10n.cashFollowRejectDone,
    );
  }

  List<Widget> _actions(CashExpenseDetailResponse expense) {
    final l10n = AppLocalizations.of(context);
    if (!widget.canControl ||
        !_boxOpen ||
        expense.holderUserId == widget.userId) {
      return const [];
    }
    final status = expense.status;
    final pending =
        status == CashExpenseStatus.submitted ||
        status == CashExpenseStatus.needsInfo;
    final reviewed =
        status == CashExpenseStatus.approved ||
        status == CashExpenseStatus.rejected;
    return [
      if (pending) ...[
        FilledButton.icon(
          style: FilledButton.styleFrom(backgroundColor: AppColors.success),
          onPressed: _sending
              ? null
              : () => _send(
                  () => widget.remote.approve(expense),
                  l10n.cashFollowApproved,
                ),
          icon: const Icon(Icons.check_circle),
          label: Text(l10n.cashFollowApprove),
        ),
        if (status == CashExpenseStatus.submitted) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _sending ? null : () => _requestInfo(expense),
            icon: const Icon(Icons.help_outline),
            label: Text(l10n.cashFollowRequestInfo),
          ),
        ],
        const SizedBox(height: 8),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(foregroundColor: AppColors.error),
          onPressed: _sending ? null : () => _reject(expense),
          icon: const Icon(Icons.cancel),
          label: Text(l10n.cashFollowReject),
        ),
      ],
      if (reviewed)
        OutlinedButton.icon(
          onPressed: _sending ? null : () => _undo(expense),
          icon: const Icon(Icons.undo),
          label: Text(l10n.cashFollowUndo),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    final expense = _expense;
    final review = expense?.review;
    final actions = expense == null ? const <Widget>[] : _actions(expense);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          expense == null
              ? ''
              : Formatters.isolateLtr(
                  '${expense.siteCode} / ${expense.number}',
                ),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : expense == null
            ? CashLoadError(error: _error!, onRetry: _load)
            : Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      children: [
                        Text(
                          cashMoneyText(expense.amount),
                          style: theme.textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 8),
                        CashExpenseStatusBadge(expense.status.json ?? ''),
                        CashMarks([
                          for (final mark in expense.marks)
                            cashExpenseMarkLabel(l10n, mark.json ?? ''),
                        ]),
                        const SizedBox(height: 16),
                        CashFigure(
                          l10n.cashFollowHolder,
                          Formatters.isolateName(expense.holderName),
                        ),
                        CashFigure(
                          l10n.cashExpenseFormCategory,
                          (arabic ? expense.categoryNameAr : null) ??
                              expense.categoryNameFr,
                        ),
                        CashFigure(
                          l10n.cashExpenseFormDate,
                          Formatters.isolateLtr(Formatters.date(expense.date)),
                        ),
                        if (expense.beneficiaryName != null)
                          CashFigure(
                            l10n.cashExpenseFormBeneficiary,
                            Formatters.isolateName(expense.beneficiaryName!),
                          ),
                        if (expense.note != null)
                          CashFigure(l10n.cashExpenseFormNote, expense.note!),
                        if (expense.holderReply != null)
                          CashFigure(
                            l10n.cashFollowHolderReply,
                            expense.holderReply!,
                          ),
                        if (review?.reasonCode != null)
                          CashFigure(
                            l10n.cashFollowReason,
                            cashReasonLabel(l10n, review!.reasonCode!),
                          ),
                        if (review?.note != null)
                          CashFigure(l10n.cashFollowReviewNote, review!.note!),
                        const SizedBox(height: 16),
                        Text(
                          l10n.cashExpenseFormPhotos,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        if (expense.photos.isEmpty)
                          Text(
                            expense.noProofReasonCode == null
                                ? l10n.cashExpenseFormNoPhoto
                                : '${l10n.cashExpenseFormNoPhoto} : '
                                      '${cashReasonLabel(l10n, expense.noProofReasonCode!)}',
                          ),
                        for (final photo in expense.photos)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child:
                                photo.contentStatus ==
                                    PhotoContentStatus.pending
                                ? Text(l10n.photoPendingSend)
                                : _Photo(
                                    key: ValueKey(photo.id),
                                    photoId: photo.id,
                                    viewer: widget.viewer,
                                  ),
                          ),
                      ],
                    ),
                  ),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: actions,
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}

/// Justificatif deja envoye, charge a la demande et garde en memoire seulement (ADR 0025).
class _Photo extends StatefulWidget {
  const _Photo({required this.photoId, required this.viewer, super.key});

  final String photoId;
  final CashPhotoViewer viewer;

  @override
  State<_Photo> createState() => _PhotoState();
}

class _PhotoState extends State<_Photo> {
  Uint8List? _bytes;
  String? _error;
  var _loading = false;

  Future<void> _show() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final bytes = await widget.viewer.load(widget.photoId);
      if (mounted) setState(() => _bytes = bytes);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _error = apiErrorMessage(l10n, error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bytes = _bytes;
    if (bytes != null) {
      // Pincer pour lire un recu en plein soleil.
      return InteractiveViewer(
        maxScale: 5,
        child: Image.memory(bytes, fit: BoxFit.contain, cacheWidth: 1440),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          onPressed: _loading ? null : _show,
          icon: _loading
              ? const SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 3),
                )
              : const Icon(Icons.image),
          label: Text(l10n.photoShow),
        ),
        if (_error != null)
          Text(_error!, style: const TextStyle(color: AppColors.error)),
      ],
    );
  }
}

/// Saisie d'un texte obligatoire (complement demande, annulation du controle).
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.title, required this.label});

  final String title;
  final String label;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  final _note = TextEditingController();

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.screenPadding,
        right: AppSizes.screenPadding,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom + AppSizes.screenPadding,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(widget.title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _note,
            autofocus: true,
            maxLines: 3,
            minLines: 1,
            maxLength: 200,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: widget.label),
          ),
          FilledButton(
            onPressed: _note.text.trim().isEmpty
                ? null
                : () => Navigator.of(context).pop(_note.text.trim()),
            child: Text(l10n.actionConfirm),
          ),
        ],
      ),
    );
  }
}

/// Rejet : motif obligatoire, remarque obligatoire pour « Autre ».
class _RejectSheet extends StatefulWidget {
  const _RejectSheet({required this.reasons});

  final List<String> reasons;

  @override
  State<_RejectSheet> createState() => _RejectSheetState();
}

class _RejectSheetState extends State<_RejectSheet> {
  final _note = TextEditingController();
  String? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final note = _note.text.trim();
    final reason = _reason;
    final ready = reason != null && (reason != 'Other' || note.isNotEmpty);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSizes.screenPadding,
        right: AppSizes.screenPadding,
        bottom:
            MediaQuery.viewInsetsOf(context).bottom + AppSizes.screenPadding,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.cashFollowReject,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(l10n.cashFollowRejectIntro),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final code in widget.reasons)
                  ChoiceChip(
                    label: Text(cashReasonLabel(l10n, code)),
                    selected: reason == code,
                    onSelected: (_) => setState(() => _reason = code),
                  ),
              ],
            ),
            TextField(
              controller: _note,
              maxLines: 3,
              minLines: 1,
              maxLength: 200,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l10n.cashExpenseFormNote),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.error),
              onPressed: ready
                  ? () => Navigator.of(
                      context,
                    ).pop((reason, note.isEmpty ? null : note))
                  : null,
              child: Text(l10n.cashFollowReject),
            ),
          ],
        ),
      ),
    );
  }
}
