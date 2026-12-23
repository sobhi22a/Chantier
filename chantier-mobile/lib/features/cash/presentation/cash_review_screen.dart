import 'dart:async';
import 'dart:convert';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_format.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/cash/presentation/cash_expense_detail_screen.dart'
    show cashExpenseIsEditable;
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// « A verifier » (ADR 0011, 0023, 0026) : une saisie de depense ou de remise refusee ou en
/// conflit. Meme principe que `ConflictReviewScreen` (materiaux), adapte aux deux entites de la
/// caisse : rien n'est supprime tant que l'utilisateur n'a pas choisi.
///
/// * « Garder la version du serveur » (avec confirmation) : la saisie est abandonnee ;
/// * « Refaire ma modification » : correction d'une depense en conflit de version ;
/// * « Corriger ma saisie » : creation (depense ou restitution) refusee, formulaire preremplie.
class CashReviewScreen extends StatelessWidget {
  const CashReviewScreen({
    required this.userId,
    required this.operationId,
    required this.outbox,
    required this.repository,
    required this.onRedoExpense,
    required this.onCorrectExpenseCreate,
    required this.onCorrectReturnCreate,
    super.key,
  });

  final String userId;

  /// Identifiant (`id`) de la ligne de la file d'envoi.
  final int operationId;
  final OutboxRepository outbox;
  final CashRepository repository;

  /// Formulaire de correction de la depense : [expense] (etat du serveur) avec [draft] (mes
  /// valeurs).
  final void Function(
    CashExpenseRow expense,
    CashExpenseDraft draft,
    OutboxRow operation,
  )
  onRedoExpense;

  /// Creation de depense refusee : formulaire preremplie avec ma saisie.
  final void Function(CashExpenseDraft draft, OutboxRow operation)
  onCorrectExpenseCreate;

  /// Creation de restitution refusee : formulaire preremplie avec ma saisie.
  final void Function(CashReturnDraft draft, OutboxRow operation)
  onCorrectReturnCreate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.conflictTitle)),
      body: SafeArea(
        child: StreamBuilder<List<OutboxRow>>(
          stream: outbox.watch(userId),
          builder: (context, snapshot) {
            final rows = snapshot.data;
            if (rows == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final operation = rows
                .where((r) => r.id == operationId)
                .firstOrNull;
            if (operation == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    l10n.conflictGone,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            }
            return _Review(screen: this, operation: operation);
          },
        ),
      ),
    );
  }
}

class _Review extends StatefulWidget {
  const _Review({required this.screen, required this.operation});

  final CashReviewScreen screen;
  final OutboxRow operation;

  @override
  State<_Review> createState() => _ReviewState();
}

class _ReviewState extends State<_Review> {
  CashExpenseRow? _expense;
  Map<String, CashCategoryRow> _categories = const {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final op = widget.operation;
    final categories = await widget.screen.repository.watchCategories().first;
    final expense = op.isCashExpenseOperation || op.isCashPhotoOperation
        ? await widget.screen.repository.expenseFor(op)
        : null;
    if (!mounted) return;
    setState(() {
      _expense = expense;
      _categories = {for (final c in categories) c.id: c};
      _loaded = true;
    });
  }

  OutboxRow get _op => widget.operation;

  Map<String, Object?> get _server {
    final text = _op.conflictJson;
    if (text == null) return const {};
    try {
      final decoded = jsonDecode(text);
      return decoded is Map ? Map<String, Object?>.from(decoded) : const {};
    } on FormatException {
      return const {};
    }
  }

  List<String> get _conflictFields {
    final text = _op.conflictFields;
    if (text == null) return const [];
    try {
      final decoded = jsonDecode(text);
      return decoded is List ? [for (final f in decoded) '$f'] : const [];
    } on FormatException {
      return const [];
    }
  }

  String _categoryName(String id) => _categories[id]?.nameFr ?? id;

  Future<void> _keepServer() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.conflictKeepServerTitle),
        content: Text(l10n.conflictKeepServerBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.conflictKeepServer),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    unawaited(HapticFeedback.mediumImpact());
    await widget.screen.outbox.abandon(_op);
    if (mounted) Navigator.of(context).pop();
  }

  // --- Contenu -------------------------------------------------------------------------------------------

  String _showExpenseField(String field, Object? value) {
    if (value == null) return AppLocalizations.of(context).fieldEmpty;
    switch (field) {
      case CashExpenseFieldNames.amount:
        final amount = Decimal.tryParse('$value');
        return amount == null ? '$value' : cashAmountText(amount);
      case CashExpenseFieldNames.date:
        final date = DateTime.tryParse('$value');
        return date == null
            ? '$value'
            : Formatters.isolateLtr(Formatters.date(date));
      case CashExpenseFieldNames.categoryId:
        return _categoryName('$value');
      case CashExpenseFieldNames.noProofReasonCode:
        return cashReasonLabel(AppLocalizations.of(context), '$value');
      default:
        return '$value';
    }
  }

  List<_Line> _yourLines(AppLocalizations l10n) {
    final payload = _op.cashPayload;
    if (_op.isCashExpenseOperation) {
      if (_op.operation == CashExpenseEntity.update) {
        final changes = payload['changes'];
        if (changes is! Map) return const [];
        return [
          for (final entry in changes.entries)
            _Line(
              cashExpenseFieldLabel(l10n, '${entry.key}'),
              _showExpenseField('${entry.key}', entry.value),
              flagged: _conflictFields.contains('${entry.key}'),
            ),
        ];
      }
      if (_op.operation == CashExpenseEntity.transition) {
        return _transitionLines(l10n, payload);
      }
      // Creation refusee : la saisie complete.
      final draft = draftFromExpenseCreatePayload(payload);
      if (draft == null) return const [];
      return [
        _Line(l10n.cashExpenseFormAmount, cashAmountText(draft.amount)),
        _Line(
          l10n.cashExpenseFormDate,
          Formatters.isolateLtr(Formatters.date(draft.date)),
        ),
        _Line(l10n.cashExpenseFormCategory, _categoryName(draft.categoryId)),
        if ((draft.beneficiaryName ?? '').isNotEmpty)
          _Line(l10n.cashExpenseFormBeneficiary, draft.beneficiaryName!),
        if ((draft.note ?? '').isNotEmpty) _Line(l10n.fieldNote, draft.note!),
        if ((draft.noProofReasonCode ?? '').isNotEmpty)
          _Line(
            l10n.cashExpenseFormNoProofReason,
            cashReasonLabel(l10n, draft.noProofReasonCode!),
          ),
      ];
    }
    if (_op.isCashTransferOperation) {
      if (_op.operation == CashTransferEntity.transition) {
        return _transitionLines(l10n, payload);
      }
      // Creation refusee (restitution) : la saisie complete.
      final draft = draftFromReturnCreatePayload(payload);
      if (draft == null) return const [];
      return [
        _Line(l10n.cashExpenseFormAmount, cashAmountText(draft.amount)),
        _Line(
          l10n.cashExpenseFormDate,
          Formatters.isolateLtr(Formatters.date(draft.date)),
        ),
        _Line(
          l10n.cashTransferPaymentModeLabel,
          cashPaymentModeLabel(l10n, draft.paymentMode),
        ),
        if ((draft.reference ?? '').isNotEmpty)
          _Line(l10n.cashTransferReferenceLabel, draft.reference!),
        if ((draft.note ?? '').isNotEmpty) _Line(l10n.fieldNote, draft.note!),
      ];
    }
    // Justificatif (metadonnees seulement).
    return [_Line(null, l10n.conflictYourPhoto(''))];
  }

  List<_Line> _transitionLines(
    AppLocalizations l10n,
    Map<String, Object?> payload,
  ) {
    final action = '${payload['action']}';
    return [
      _Line(
        null,
        l10n.conflictYourAction(cashConflictActionLabel(l10n, action)),
      ),
      if (payload['reasonCode'] is String)
        _Line(
          l10n.requestDetailReason,
          cashReasonLabel(l10n, payload['reasonCode']! as String),
        ),
      if (payload['reasonNote'] is String)
        _Line(l10n.fieldNote, payload['reasonNote']! as String),
      if (payload['reply'] is String)
        _Line(l10n.cashExpenseHolderReplyLabel, payload['reply']! as String),
    ];
  }

  List<_Line> _serverLines(AppLocalizations l10n) {
    final server = _server;
    if (server.isEmpty) return const [];
    final status = server['status'];
    final statusLabel = status is! String
        ? null
        : _op.isCashTransferOperation
        ? cashTransferStatusLabel(l10n, status)
        : cashExpenseStatusLabel(l10n, status);
    final fields = _op.operation == CashExpenseEntity.update
        ? [
            for (final entry
                in (_op.cashPayload['changes'] as Map? ?? const {}).keys)
              '$entry',
          ]
        : const <String>[];
    return [
      if (statusLabel != null)
        _Line(null, l10n.conflictServerStatus(statusLabel)),
      for (final field in fields)
        _Line(
          cashExpenseFieldLabel(l10n, field),
          _showExpenseField(field, server[field]),
          flagged: _conflictFields.contains(field),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final screen = widget.screen;
    final code = _op.lastErrorCode;
    final reason = errorMessageForCode(l10n, code) ?? l10n.errorUnknown;

    final isCreate =
        _op.operation == CashExpenseEntity.create ||
        _op.operation == CashTransferEntity.create;
    final isUpdate = _op.operation == CashExpenseEntity.update;
    final expense = _expense;
    final canRedo =
        isUpdate &&
        code == 'CONFLIT_VERSION' &&
        expense != null &&
        cashExpenseIsEditable(expense.status) &&
        _loaded;
    final changes = isUpdate
        ? Map<String, Object?>.from(
            (_op.cashPayload['changes'] as Map?) ?? const {},
          )
        : const <String, Object?>{};

    final yours = _yourLines(l10n);
    final servers = _serverLines(l10n);

    return ListView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      children: [
        Text(_op.label, style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Text(l10n.pendingReason(reason), style: theme.textTheme.bodyLarge),
        const SizedBox(height: 4),
        Text(
          l10n.conflictIntro,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        if (_conflictFields.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.conflictFieldsInDisagreement(
              _conflictFields
                  .map((field) => cashExpenseFieldLabel(l10n, field))
                  .join(', '),
            ),
            style: theme.textTheme.titleSmall,
          ),
        ],
        const SizedBox(height: 16),
        LayoutBuilder(
          builder: (context, box) {
            final yourCard = _VersionCard(
              title: l10n.conflictYourVersion,
              lines: yours,
            );
            final serverCard = _VersionCard(
              title: l10n.conflictServerVersion,
              lines: servers,
            );
            if (box.maxWidth < 400 || servers.isEmpty) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  yourCard,
                  if (servers.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    serverCard,
                  ],
                ],
              );
            }
            return Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: yourCard),
                const SizedBox(width: 12),
                Expanded(child: serverCard),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
        if (canRedo)
          FilledButton(
            onPressed: () => screen.onRedoExpense(
              expense,
              draftFromExpenseRow(expense, changes: changes),
              _op,
            ),
            child: Text(l10n.conflictRedo),
          ),
        if (isCreate && _op.isCashExpenseOperation)
          FilledButton(
            onPressed: () {
              final draft = draftFromExpenseCreatePayload(_op.cashPayload);
              if (draft != null) screen.onCorrectExpenseCreate(draft, _op);
            },
            child: Text(l10n.conflictCorrect),
          ),
        if (isCreate && _op.isCashTransferOperation)
          FilledButton(
            onPressed: () {
              final draft = draftFromReturnCreatePayload(_op.cashPayload);
              if (draft != null) screen.onCorrectReturnCreate(draft, _op);
            },
            child: Text(l10n.conflictCorrect),
          ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: _keepServer,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
          ),
          child: Text(isCreate ? l10n.pendingAbandon : l10n.conflictKeepServer),
        ),
      ],
    );
  }
}

class _Line {
  const _Line(this.label, this.value, {this.flagged = false});

  final String? label;
  final String value;

  /// Champ en desaccord : signale par une icone **et** le texte, jamais la couleur seule.
  final bool flagged;
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({required this.title, required this.lines});

  final String title;
  final List<_Line> lines;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final line in lines)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (line.flagged)
                      const Padding(
                        padding: EdgeInsetsDirectional.only(end: 4),
                        child: Icon(
                          Icons.warning_amber,
                          size: 18,
                          color: AppColors.warning,
                        ),
                      ),
                    Expanded(
                      child: Text(
                        line.label == null
                            ? line.value
                            : '${line.label} : ${line.value}',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
