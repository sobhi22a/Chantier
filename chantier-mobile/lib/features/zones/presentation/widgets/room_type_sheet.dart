import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Longueur maximale d'un nom de type de local (comme le formulaire web et le serveur).
const int roomTypeNameMaxLength = 50;

/// « Nouveau type de local » : nom en francais (obligatoire) et en arabe (facultatif), comme le
/// formulaire du back-office. Le serveur cree le type et lui donne son code ; le type est
/// aussitot memorise sur le telephone. **En ligne seulement.** Renvoie le type cree, `null` si
/// l'utilisateur renonce.
Future<RoomTypeName?> showRoomTypeSheet(
  BuildContext context, {
  required TeamRemote remote,
}) => showModalBottomSheet<RoomTypeName>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _RoomTypeSheet(remote: remote),
);

class _RoomTypeSheet extends StatefulWidget {
  const _RoomTypeSheet({required this.remote});

  final TeamRemote remote;

  @override
  State<_RoomTypeSheet> createState() => _RoomTypeSheetState();
}

class _RoomTypeSheetState extends State<_RoomTypeSheet> {
  final TextEditingController _nameFr = TextEditingController();
  final TextEditingController _nameAr = TextEditingController();
  var _saving = false;
  String? _nameError;
  String? _error;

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
      setState(() => _nameError = l10n.roomTypeNameRequired);
      return;
    }
    setState(() {
      _saving = true;
      _nameError = null;
      _error = null;
    });
    try {
      final created = await widget.remote.createRoomType(
        nameFr: _nameFr.text,
        nameAr: _nameAr.text,
      );
      RoomTypeNames.add(created);
      if (mounted) Navigator.of(context).pop(created);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        if (error.code == 'TYPE_LOCAL_EXISTANT') {
          _nameError = apiErrorMessage(l10n, error);
        } else {
          _error = error is NetworkApiException || error is TimeoutApiException
              ? l10n.roomTypeNeedsNetwork
              : apiErrorMessage(l10n, error);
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
            Text(l10n.roomTypeNewTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 16),
            TextField(
              controller: _nameFr,
              maxLength: roomTypeNameMaxLength,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.roomTypeNameFr,
                errorText: _nameError,
              ),
              onChanged: (_) => setState(() => _nameError = null),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nameAr,
              maxLength: roomTypeNameMaxLength,
              textDirection: TextDirection.rtl,
              decoration: InputDecoration(labelText: l10n.roomTypeNameAr),
            ),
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
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add),
              label: Text(l10n.roomTypeCreate),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(
                  AppSizes.primaryButtonHeight,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
