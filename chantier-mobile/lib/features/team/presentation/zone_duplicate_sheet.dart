import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Nombre maximal de copies d'une sous-zone d'un coup (le serveur refuse au-dela).
const int maxZoneCopies = 50;

/// « Dupliquer » une zone avec tout son contenu : un **bloc** se copie sous un nouveau nom, une
/// **sous-zone** se copie a cote de l'originale (autant de copies que voulu, numerotees a la
/// suite, cote facultative). Le serveur fait la copie ; le telephone range le resultat dans sa
/// base locale. Renvoie le nombre de zones creees, `null` si l'utilisateur renonce.
Future<int?> showZoneDuplicateSheet(
  BuildContext context, {
  required TeamRemote remote,
  required ZonesRepository zones,
  required String siteId,
  required ZoneRow zone,
  required int containedCount,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _ZoneDuplicateSheet(
    remote: remote,
    zones: zones,
    siteId: siteId,
    zone: zone,
    containedCount: containedCount,
  ),
);

class _ZoneDuplicateSheet extends StatefulWidget {
  const _ZoneDuplicateSheet({
    required this.remote,
    required this.zones,
    required this.siteId,
    required this.zone,
    required this.containedCount,
  });

  final TeamRemote remote;
  final ZonesRepository zones;
  final String siteId;
  final ZoneRow zone;
  final int containedCount;

  @override
  State<_ZoneDuplicateSheet> createState() => _ZoneDuplicateSheetState();
}

class _ZoneDuplicateSheetState extends State<_ZoneDuplicateSheet> {
  /// Cree a l'ouverture : un renvoi ne copie rien de plus (regle 6).
  final String _clientId = generateClientId();
  final TextEditingController _block = TextEditingController();
  final TextEditingController _count = TextEditingController(text: '1');
  final TextEditingController _elevation = TextEditingController();
  var _submitted = false;
  var _saving = false;
  String? _error;

  bool get _isBlock => widget.zone.parentId == null;

  @override
  void dispose() {
    _block.dispose();
    _count.dispose();
    _elevation.dispose();
    super.dispose();
  }

  int? get _countValue {
    final value = parseCountInput(_count.text);
    return value != null && value <= maxZoneCopies ? value : null;
  }

  bool get _elevationOk =>
      _elevation.text.trim().isEmpty ||
      parseElevationInput(_elevation.text) != null;

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    if (_isBlock) {
      if (_block.text.trim().isEmpty) return;
    } else if (_countValue == null || !_elevationOk) {
      setState(() => _error = l10n.zoneDuplicateInvalid);
      return;
    }
    setState(() => _saving = true);
    try {
      final rows = await widget.remote.duplicateZone(
        siteId: widget.siteId,
        zoneId: widget.zone.id,
        clientId: _clientId,
        block: _isBlock ? _block.text : null,
        count: _isBlock ? null : _countValue,
        elevation: _isBlock || _elevation.text.trim().isEmpty
            ? null
            : parseElevationInput(_elevation.text),
      );
      await widget.zones.applyServerZones(rows);
      if (mounted) Navigator.of(context).pop(rows.length);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is NetworkApiException || error is TimeoutApiException
            ? l10n.zoneNeedsNetwork
            : apiErrorMessage(l10n, error);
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
              _isBlock
                  ? l10n.zoneDuplicateTitleBlock
                  : l10n.zoneDuplicateTitleZone,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              l10n.zoneDuplicateContains(widget.containedCount),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            if (_isBlock)
              TextField(
                controller: _block,
                textCapitalization: TextCapitalization.sentences,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.zoneDuplicateBlockName,
                  hintText: l10n.zoneDuplicateBlockHint,
                  errorText: _submitted && _block.text.trim().isEmpty
                      ? l10n.zoneDuplicateBlockRequired
                      : null,
                ),
              )
            else ...[
              TextField(
                controller: _count,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.zoneDuplicateCount,
                  errorText: _submitted && _countValue == null
                      ? l10n.zoneDuplicateInvalid
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _elevation,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.zoneDuplicateElevation,
                  errorText: _submitted && !_elevationOk
                      ? l10n.zoneDuplicateInvalid
                      : null,
                ),
              ),
            ],
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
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
                  : const Icon(Icons.copy_all),
              label: Text(l10n.zoneDuplicateSave),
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
