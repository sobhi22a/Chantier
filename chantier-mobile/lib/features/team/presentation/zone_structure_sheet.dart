import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_colors.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/room_type_sheet.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';

/// Types proposes pour un niveau : la hierarchie d'un immeuble d'abord, puis tous les types du
/// contrat (cantine, refectoire, facade, autre : rien ne doit manquer).
const List<String> structureRoomTypes = [
  roomTypeFloor,
  roomTypeApartment,
  roomTypeBedroom,
  ...roomTypeValues,
];

/// « Creer un bloc » ou « Ajouter des sous-zones » : decrit des niveaux (6 etages, 4 appartements
/// par etage, 3 chambres par appartement) avec superficies et cotes ; le serveur cree toutes les
/// zones d'un coup. Sans [parent], le bloc est nomme ici. Renvoie le nombre de zones creees
/// (`0` si elles existaient deja), `null` si l'utilisateur renonce.
Future<int?> showZoneStructureSheet(
  BuildContext context, {
  required TeamRemote remote,
  required ZonesRepository zones,
  required String siteId,
  ZoneRow? parent,
  String? parentTitle,
  bool canCreateRoomType = false,
}) => showModalBottomSheet<int>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  useSafeArea: true,
  builder: (_) => _ZoneStructureSheet(
    remote: remote,
    zones: zones,
    siteId: siteId,
    parent: parent,
    parentTitle: parentTitle,
    canCreateRoomType: canCreateRoomType,
  ),
);

class _LevelDraft {
  _LevelDraft(ZoneLevelSpec spec)
    : roomType = spec.roomType,
      sameLevel = spec.sameLevel,
      count = TextEditingController(text: '${spec.count}');

  String roomType;

  /// Au meme niveau que le niveau precedent (et non a l'interieur).
  bool sameLevel;
  final TextEditingController count;
  final TextEditingController startNumber = TextEditingController();
  final TextEditingController area = TextEditingController();
  final TextEditingController elevationStart = TextEditingController();
  final TextEditingController elevationStep = TextEditingController();

  void dispose() {
    count.dispose();
    startNumber.dispose();
    area.dispose();
    elevationStart.dispose();
    elevationStep.dispose();
  }

  bool get valid =>
      parseCountInput(count.text) != null &&
      _optionalOk(startNumber, parseStartNumberInput) &&
      _optionalOk(area, parseAreaInput) &&
      _optionalOk(elevationStart, parseElevationInput) &&
      _optionalOk(elevationStep, parseElevationInput);

  static bool _optionalOk(
    TextEditingController controller,
    Object? Function(String) parse,
  ) => controller.text.trim().isEmpty || parse(controller.text) != null;

  ZoneLevelSpec get spec => ZoneLevelSpec(
    roomType: roomType,
    count: parseCountInput(count.text)!,
    startNumber: parseStartNumberInput(startNumber.text),
    area: parseAreaInput(area.text),
    elevationStart: parseElevationInput(elevationStart.text),
    elevationStep: parseElevationInput(elevationStep.text),
    sameLevel: sameLevel,
  );
}

class _ZoneStructureSheet extends StatefulWidget {
  const _ZoneStructureSheet({
    required this.remote,
    required this.zones,
    required this.siteId,
    required this.parent,
    required this.parentTitle,
    required this.canCreateRoomType,
  });

  final TeamRemote remote;
  final ZonesRepository zones;
  final String siteId;
  final ZoneRow? parent;
  final String? parentTitle;

  /// Droit `RoomTypes.Create` : « Nouveau type de zone » n'est propose qu'avec ce droit.
  final bool canCreateRoomType;

  @override
  State<_ZoneStructureSheet> createState() => _ZoneStructureSheetState();
}

class _ZoneStructureSheetState extends State<_ZoneStructureSheet> {
  /// Cree a l'ouverture : un renvoi ne cree rien de plus (regle 6).
  final String _clientId = generateClientId();
  final TextEditingController _block = TextEditingController();
  late final List<_LevelDraft> _levels = [
    for (final spec in defaultStructureLevels(widget.parent)) _LevelDraft(spec),
  ];
  var _submitted = false;
  var _saving = false;
  String? _error;

  @override
  void dispose() {
    _block.dispose();
    for (final level in _levels) {
      level.dispose();
    }
    super.dispose();
  }

  List<int> get _counts => [
    for (final level in _levels) parseCountInput(level.count.text) ?? 0,
  ];

  List<bool> get _sameLevels => [for (final level in _levels) level.sameLevel];

  int get _zoneCount => structureZoneCount(_counts, sameLevel: _sameLevels);

  int get _total => _zoneCount + (widget.parent == null ? 1 : 0);

  /// Types proposes, y compris ceux ajoutes depuis cette version de l'application.
  List<String> get _typeCodes => [
    ...{...structureRoomTypes, ...RoomTypeNames.customCodes},
  ];

  /// Nouvelle zone au meme niveau : premier type que le groupe n'a pas encore (couloir,
  /// sanitaires...), hors hierarchie.
  void _addSibling() {
    final group = <String>[];
    for (var i = _levels.length - 1; i >= 0; i--) {
      group.add(_levels[i].roomType);
      if (!_levels[i].sameLevel) break;
    }
    final codes = _typeCodes;
    final preferred = ['Corridor', 'Sanitary', 'Kitchen', ...codes].firstWhere(
      (code) =>
          codes.contains(code) &&
          !group.contains(code) &&
          code != roomTypeFloor &&
          code != roomTypeApartment,
      orElse: () => 'Corridor',
    );
    setState(
      () => _levels.add(
        _LevelDraft(
          ZoneLevelSpec(roomType: preferred, count: 1, sameLevel: true),
        ),
      ),
    );
  }

  /// Retirer le premier niveau d'une profondeur : le suivant « au meme niveau » en devient le
  /// premier.
  void _removeLevel(int index) => setState(() {
    final wasLeader = index == 0 || !_levels[index].sameLevel;
    _levels.removeAt(index).dispose();
    if (wasLeader && index < _levels.length) _levels[index].sameLevel = false;
  });

  Future<void> _newType() async {
    final created = await showRoomTypeSheet(context, remote: widget.remote);
    if (created == null || !mounted) return;
    setState(() => _levels.last.roomType = created.code);
  }

  Future<void> _save() async {
    setState(() {
      _submitted = true;
      _error = null;
    });
    final l10n = AppLocalizations.of(context);
    if (widget.parent == null && _block.text.trim().isEmpty) return;
    if (!_levels.every((level) => level.valid)) {
      setState(() => _error = l10n.structureInvalid);
      return;
    }
    if (_zoneCount > maxStructureZones) {
      setState(() => _error = l10n.structureTooMany);
      return;
    }
    setState(() => _saving = true);
    try {
      final rows = await widget.remote.createStructure(
        siteId: widget.siteId,
        clientId: _clientId,
        parentId: widget.parent?.id,
        block: widget.parent == null ? _block.text : null,
        levels: [for (final level in _levels) level.spec],
      );
      await widget.zones.applyServerZones(rows);
      if (mounted) Navigator.of(context).pop(rows.length);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error is NetworkApiException || error is TimeoutApiException
            ? l10n.structureNeedsNetwork
            : apiErrorMessage(l10n, error);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tooMany = _zoneCount > maxStructureZones;
    final depth = structureDepth(_sameLevels);
    final canAddEntry = _levels.length < maxStructureEntries;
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
              widget.parent == null
                  ? l10n.structureTitleBlock
                  : l10n.structureTitleChildren,
              style: theme.textTheme.titleLarge,
            ),
            if (widget.parent != null && widget.parentTitle != null) ...[
              const SizedBox(height: 4),
              Text(
                l10n.structureInside(widget.parentTitle!),
                style: theme.textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 16),
            if (widget.parent == null)
              TextField(
                controller: _block,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: l10n.structureBlockName,
                  hintText: l10n.structureBlockHint,
                  errorText: _submitted && _block.text.trim().isEmpty
                      ? l10n.structureBlockRequired
                      : null,
                ),
              ),
            for (var i = 0; i < _levels.length; i++)
              _LevelCard(
                key: ObjectKey(_levels[i]),
                depth: structureDepth(_sameLevels.sublist(0, i + 1)),
                level: _levels[i],
                typeCodes: _typeCodes,
                submitted: _submitted,
                onChanged: () => setState(() {}),
                onRemove: _levels.length > 1 ? () => _removeLevel(i) : null,
              ),
            if (canAddEntry)
              _AddButton(
                label: l10n.structureAddSibling,
                onPressed: _addSibling,
              ),
            if (canAddEntry && depth < maxStructureLevels)
              _AddButton(
                label: l10n.structureAddLevel,
                onPressed: () => setState(
                  () => _levels.add(
                    _LevelDraft(
                      const ZoneLevelSpec(roomType: roomTypeBedroom, count: 1),
                    ),
                  ),
                ),
              ),
            if (widget.canCreateRoomType)
              _AddButton(label: l10n.structureNewType, onPressed: _newType),
            const SizedBox(height: 8),
            Text(
              tooMany ? l10n.structureTooMany : l10n.structureTotal(_total),
              style: theme.textTheme.titleSmall?.copyWith(
                color: tooMany ? theme.colorScheme.error : null,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 12),
            FilledButton(
              onPressed: _saving || tooMany ? null : _save,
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
                  : Text(l10n.structureSave),
            ),
          ],
        ),
      ),
    );
  }
}

/// Un niveau : type, nombre, superficie ; numeros et cotes en option.
class _AddButton extends StatelessWidget {
  const _AddButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(minimumSize: const Size(0, 48)),
      icon: const Icon(Icons.add),
      label: Text(label),
    ),
  );
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({
    required this.depth,
    required this.level,
    required this.typeCodes,
    required this.submitted,
    required this.onChanged,
    required this.onRemove,
    super.key,
  });

  /// Profondeur du niveau (les niveaux « au meme niveau » partagent celle du precedent).
  final int depth;
  final _LevelDraft level;
  final List<String> typeCodes;
  final bool submitted;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  static const _decimal = TextInputType.numberWithOptions(
    decimal: true,
    signed: true,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    String? error(
      TextEditingController controller,
      Object? Function(String) parse, {
      bool optional = true,
    }) {
      if (!submitted) return null;
      final empty = controller.text.trim().isEmpty;
      if (empty && optional) return null;
      return parse(controller.text) == null ? l10n.structureInvalid : null;
    }

    return Container(
      margin: EdgeInsetsDirectional.only(
        top: 16,
        start: level.sameLevel ? 16 : 0,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(
          color: level.sameLevel ? theme.colorScheme.primary : AppColors.steel,
          width: level.sameLevel ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  level.sameLevel
                      ? l10n.structureSameLevel
                      : l10n.structureLevel(depth),
                  style: theme.textTheme.titleMedium,
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: l10n.structureRemoveLevel,
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
          DropdownButtonFormField<String>(
            key: ValueKey(level.roomType),
            initialValue: level.roomType,
            decoration: InputDecoration(labelText: l10n.structureType),
            items: [
              for (final type in {...typeCodes, level.roomType})
                DropdownMenuItem(
                  value: type,
                  child: Text(roomTypeLabel(l10n, type)),
                ),
            ],
            onChanged: (type) {
              level.roomType = type ?? level.roomType;
              onChanged();
            },
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  controller: level.count,
                  keyboardType: TextInputType.number,
                  onChanged: (_) => onChanged(),
                  decoration: InputDecoration(
                    labelText: l10n.structureCount,
                    errorText: error(
                      level.count,
                      parseCountInput,
                      optional: false,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextField(
                  controller: level.area,
                  keyboardType: _decimal,
                  decoration: InputDecoration(
                    labelText: l10n.structureArea,
                    errorText: error(level.area, parseAreaInput),
                    errorMaxLines: 2,
                  ),
                ),
              ),
            ],
          ),
          Theme(
            data: theme.copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              tilePadding: EdgeInsets.zero,
              childrenPadding: const EdgeInsets.only(bottom: 4),
              title: Text(l10n.structureMoreOptions),
              children: [
                TextField(
                  controller: level.startNumber,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: l10n.structureStartNumber,
                    errorText: error(level.startNumber, parseStartNumberInput),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: level.elevationStart,
                        keyboardType: _decimal,
                        decoration: InputDecoration(
                          labelText: l10n.structureElevationStart,
                          errorText: error(
                            level.elevationStart,
                            parseElevationInput,
                          ),
                          errorMaxLines: 2,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: level.elevationStep,
                        keyboardType: _decimal,
                        decoration: InputDecoration(
                          labelText: l10n.structureElevationStep,
                          errorText: error(
                            level.elevationStep,
                            parseElevationInput,
                          ),
                          errorMaxLines: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
