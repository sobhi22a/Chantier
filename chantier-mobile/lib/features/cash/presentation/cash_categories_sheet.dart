import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_categories_remote.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Longueur maximale d'un nom de categorie (comme le serveur).
const int cashCategoryNameMaxLength = 100;

String _message(AppLocalizations l10n, ApiException error) =>
    error is NetworkApiException || error is TimeoutApiException
    ? l10n.cashCategoryNeedsNetwork
    : apiErrorMessage(l10n, error);

/// « Nouvelle categorie » ou « Modifier la categorie » [category] : noms, personne et remarque
/// obligatoires. **En ligne seulement.** Renvoie la categorie enregistree, `null` si l'utilisateur
/// renonce. La categorie est aussitot reprise sur le telephone.
Future<CashCategoryRow?> showCashCategoryEditor(
  BuildContext context, {
  required CashCategoriesRemote remote,
  required CashRepository repository,
  CashCategoryRow? category,
}) => showModalBottomSheet<CashCategoryRow>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _CategoryEditor(
    remote: remote,
    repository: repository,
    category: category,
  ),
);

/// « Gerer les categories » : toutes les categories (desactivees comprises), avec ajout,
/// modification et desactivation / reactivation. **En ligne seulement.**
Future<void> showCashCategoriesSheet(
  BuildContext context, {
  required CashCategoriesRemote remote,
  required CashRepository repository,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _CategoriesList(remote: remote, repository: repository),
);

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({
    required this.remote,
    required this.repository,
    required this.category,
  });

  final CashCategoriesRemote remote;
  final CashRepository repository;
  final CashCategoryRow? category;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  late final TextEditingController _nameFr = TextEditingController(
    text: widget.category?.nameFr,
  );
  late final TextEditingController _nameAr = TextEditingController(
    text: widget.category?.nameAr,
  );
  late bool _requiresPerson = widget.category?.requiresPerson ?? false;
  late bool _requiresNote = widget.category?.requiresNote ?? false;
  var _saving = false;
  String? _nameError;
  String? _error;

  /// « Avance ouvrier » : la personne reste obligatoire.
  bool get _system => widget.category?.systemCode != null;

  @override
  void dispose() {
    _nameFr.dispose();
    _nameAr.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    if (_nameFr.text.trim().isEmpty) {
      setState(() => _nameError = l10n.cashCategoryNameRequired);
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
      _error = null;
    });
    try {
      final current = widget.category;
      final saved = current == null
          ? await widget.remote.create(
              nameFr: _nameFr.text,
              nameAr: _nameAr.text,
              requiresPerson: _requiresPerson,
              requiresNote: _requiresNote,
            )
          : await widget.remote.update(
              current,
              nameFr: _nameFr.text,
              nameAr: _nameAr.text,
              requiresPerson: _requiresPerson,
              requiresNote: _requiresNote,
            );
      await widget.repository.applyServerCategory(saved);
      if (mounted) Navigator.of(context).pop(saved);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (error.code == 'CATEGORIE_EXISTANTE') {
          _nameError = apiErrorMessage(l10n, error);
        } else {
          _error = _message(l10n, error);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.screenPadding,
          0,
          AppSizes.screenPadding,
          AppSizes.screenPadding,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.category == null
                  ? l10n.cashCategoryNew
                  : l10n.cashCategoryEditTitle,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameFr,
              maxLength: cashCategoryNameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.cashCategoryNameFr,
                errorText: _nameError,
              ),
              onChanged: (_) => setState(() => _nameError = null),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameAr,
              maxLength: cashCategoryNameMaxLength,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: l10n.cashCategoryNameAr),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.cashCategoryRequiresPerson),
              value: _requiresPerson,
              onChanged: _system
                  ? null
                  : (value) => setState(() => _requiresPerson = value),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.cashCategoryRequiresNote),
              value: _requiresNote,
              onChanged: (value) => setState(() => _requiresNote = value),
            ),
            if (_system)
              Text(l10n.cashCategorySystem, style: theme.textTheme.bodyMedium),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
              child: _saving
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(strokeWidth: 3),
                    )
                  : Text(l10n.cashCategorySave),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoriesList extends StatefulWidget {
  const _CategoriesList({required this.remote, required this.repository});

  final CashCategoriesRemote remote;
  final CashRepository repository;

  @override
  State<_CategoriesList> createState() => _CategoriesListState();
}

class _CategoriesListState extends State<_CategoriesList> {
  String? _busyId;

  Future<void> _toggle(CashCategoryRow category) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busyId = category.id);
    try {
      final saved = await widget.remote.setActive(
        category.id,
        active: !category.isActive,
      );
      await widget.repository.applyServerCategory(saved);
    } on ApiException catch (error) {
      messenger.showSnackBar(SnackBar(content: Text(_message(l10n, error))));
    } finally {
      if (mounted) setState(() => _busyId = null);
    }
  }

  Future<void> _edit([CashCategoryRow? category]) => showCashCategoryEditor(
    context,
    remote: widget.remote,
    repository: widget.repository,
    category: category,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.8,
      maxChildSize: 0.95,
      builder: (context, scroll) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.screenPadding,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.cashCategoriesTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  onPressed: _edit,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.cashCategoryNew),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: StreamBuilder<List<CashCategoryRow>>(
              stream: widget.repository.watchAllCategories(),
              builder: (context, snapshot) {
                final categories = snapshot.data ?? const [];
                return ListView.builder(
                  controller: scroll,
                  itemCount: categories.length,
                  itemBuilder: (context, index) {
                    final category = categories[index];
                    final busy = _busyId == category.id;
                    return ListTile(
                      title: Text(
                        category.nameFr,
                        style: category.isActive
                            ? null
                            : TextStyle(color: theme.disabledColor),
                      ),
                      subtitle: Text(
                        [
                          if (!category.isActive) l10n.cashCategoryInactive,
                          if (category.systemCode != null)
                            l10n.cashCategorySystem,
                          if (category.requiresPerson)
                            l10n.cashCategoryRequiresPerson,
                          if (category.requiresNote)
                            l10n.cashCategoryRequiresNote,
                        ].join(' · '),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: l10n.cashCategoryEditTitle,
                            onPressed: busy ? null : () => _edit(category),
                            icon: const Icon(Icons.edit_outlined),
                          ),
                          if (category.systemCode == null)
                            IconButton(
                              tooltip: category.isActive
                                  ? l10n.cashCategoryDisable
                                  : l10n.cashCategoryEnable,
                              onPressed: busy ? null : () => _toggle(category),
                              icon: busy
                                  ? const SizedBox.square(
                                      dimension: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Icon(
                                      category.isActive
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                    ),
                            ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
