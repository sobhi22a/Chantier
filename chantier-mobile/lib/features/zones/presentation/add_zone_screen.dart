import 'dart:async';
import 'dart:convert';

import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/core/utils/client_id.dart';
import 'package:chantier_mobile/core/widgets/ltr_text.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:chantier_mobile/features/zones/domain/zone_format.dart';
import 'package:chantier_mobile/features/zones/domain/zone_rules.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/room_type_sheet.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

enum _ElevationMode { chip, custom, none }

/// « Ajouter une zone » (US-SOCLE-011), **hors ligne** : bloc et cote preselectionnes (derniere
/// zone utilisee), type de local en pastilles, numero avec « + / − », « Enregistrer ».
/// 5 gestes depuis « Mes chantiers », moins de 30 s (CA-011.1).
///
/// Le `clientId` est cree a l'ouverture du formulaire ; le bouton est inactif des l'appui
/// (anti-doublon, CA-011.4).
class AddZoneScreen extends StatefulWidget {
  const AddZoneScreen({
    required this.siteId,
    required this.userId,
    required this.repository,
    this.replacing,
    this.editing,
    this.remote,
    this.canCreateRoomType = false,
    super.key,
  });

  final String siteId;
  final String userId;
  final ZonesRepository repository;

  /// « Corriger » : l'operation refusee a remplacer ; le formulaire reprend ses valeurs.
  final OutboxRow? replacing;

  /// « Modifier » : la zone du serveur a corriger. L'enregistrement se fait **en ligne**
  /// (`PUT /zones/{id}`, `version` contre une modification concurrente) et exige [remote].
  final ZoneRow? editing;

  /// Types de local du serveur (en ligne) : mise a jour de la liste a l'ouverture et creation
  /// d'un nouveau type. Absent : liste memorisee seulement.
  final TeamRemote? remote;

  /// Droit `RoomTypes.Create` : « Nouveau type de local » n'est propose qu'avec ce droit.
  final bool canCreateRoomType;

  @override
  State<AddZoneScreen> createState() => _AddZoneScreenState();
}

class _AddZoneScreenState extends State<AddZoneScreen> {
  /// Cree a l'ouverture du formulaire, jamais a l'envoi.
  final String _clientId = generateClientId();

  List<ZoneRow> _zones = const [];
  bool _loaded = false;
  bool _saving = false;

  String? _block;
  bool _newBlock = false;
  final _blockController = TextEditingController();

  _ElevationMode _elevationMode = _ElevationMode.chip;
  Decimal? _elevation;
  final _elevationController = TextEditingController();
  String? _elevationError;

  String? _roomType;
  int _roomNumber = 1;
  bool _numberTouched = false;
  final _roomLabelController = TextEditingController();
  String? _roomLabelError;
  String? _blockError;

  final _areaController = TextEditingController();
  String? _areaError;

  // Ancres des sections, pour faire defiler jusqu'a la premiere erreur.
  final _blockKey = GlobalKey();
  final _elevationKey = GlobalKey();
  final _roomKey = GlobalKey();
  final _areaKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _blockController.dispose();
    _elevationController.dispose();
    _roomLabelController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  /// Met a jour la liste des types de local depuis le serveur ; hors ligne, la liste memorisee
  /// reste proposee.
  Future<void> _refreshRoomTypes() async {
    final remote = widget.remote;
    if (remote == null) return;
    try {
      RoomTypeNames.replace(await remote.roomTypes());
      if (mounted) setState(() {});
    } on ApiException {
      // Hors ligne ou droit manquant : la liste memorisee suffit.
    }
  }

  Future<void> _newRoomType() async {
    final remote = widget.remote;
    if (remote == null) return;
    final created = await showRoomTypeSheet(context, remote: remote);
    if (created == null || !mounted) return;
    setState(() {
      _roomType = created.code;
      _numberTouched = false;
      _roomNumber = _nextRoomNumber();
    });
  }

  Future<void> _load() async {
    unawaited(_refreshRoomTypes());
    final zones = await widget.repository.watchZones(widget.siteId).first;
    final replacing = widget.replacing;
    final last = replacing == null
        ? await widget.repository.lastUsedZone(widget.userId)
        : null;
    if (!mounted) return;
    setState(() {
      _zones = zones;
      _loaded = true;
      if (widget.editing != null) {
        _applyZone(widget.editing!);
      } else if (replacing != null) {
        _applyPayload(replacing);
      } else if (last != null && last.siteId == widget.siteId) {
        // Derniere zone utilisee : bloc et cote preselectionnes (CA-011.1).
        _block = last.block;
        _elevation = last.elevation;
        _elevationMode = last.elevation == null
            ? _ElevationMode.none
            : _ElevationMode.chip;
      } else if (zones.isNotEmpty) {
        _block = zones.first.block;
        _elevation = zones.first.elevation;
        _elevationMode = zones.first.elevation == null
            ? _ElevationMode.none
            : _ElevationMode.chip;
      } else {
        _newBlock = true;
        _elevationMode = _ElevationMode.custom;
      }
      if (widget.editing == null) _roomNumber = _nextRoomNumber();
    });
  }

  /// « Modifier » : reprend les valeurs de la zone.
  void _applyZone(ZoneRow zone) {
    _block = zone.block;
    _elevation = zone.elevation;
    _elevationMode = zone.elevation == null
        ? _ElevationMode.none
        : _ElevationMode.chip;
    _roomType = zone.roomType;
    _roomNumber = zone.roomNumber ?? 1;
    _numberTouched = true;
    _roomLabelController.text = zone.roomLabel ?? '';
    final area = zone.area;
    if (area != null) {
      _areaController.text = area.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  /// « Corriger » : reprend les valeurs de la saisie refusee.
  void _applyPayload(OutboxRow row) {
    final payload = Map<String, Object?>.from(
      jsonDecode(row.payloadJson) as Map,
    );
    final block = payload['block'] as String?;
    if (block != null) {
      if (_zones.any((z) => z.block == block)) {
        _block = block;
      } else {
        _newBlock = true;
        _blockController.text = block;
      }
    }
    final elevation = payload['elevation'];
    if (elevation is num) {
      _elevation = Decimal.parse(elevation.toStringAsFixed(2));
      final known = _zones.any(
        (z) => z.block == block && z.elevation == _elevation,
      );
      if (known) {
        _elevationMode = _ElevationMode.chip;
      } else {
        _elevationMode = _ElevationMode.custom;
        _elevationController.text = _elevation!
            .toStringAsFixed(2)
            .replaceAll('.', ',');
      }
    } else {
      _elevationMode = _ElevationMode.none;
    }
    _roomType = payload['roomType'] as String?;
    _roomNumber = (payload['roomNumber'] as int?) ?? 1;
    _numberTouched = true;
    _roomLabelController.text = (payload['roomLabel'] as String?) ?? '';
    final area = payload['area'];
    if (area is num) {
      _areaController.text = area.toStringAsFixed(2).replaceAll('.', ',');
    }
  }

  /// Numero suivant libre pour (bloc, cote, type) : souvent aucun reglage a faire (5 gestes).
  int _nextRoomNumber() {
    if (_roomType == null) return 1;
    final used = [
      for (final z in _zones)
        if (z.id != widget.editing?.id &&
            z.block == _effectiveBlock &&
            z.elevation == _effectiveElevation &&
            z.roomType == _roomType &&
            z.roomNumber != null)
          z.roomNumber!,
    ];
    return used.isEmpty ? 1 : used.reduce((a, b) => a > b ? a : b) + 1;
  }

  String? get _effectiveBlock =>
      _newBlock ? _blockController.text.trim() : _block;

  Decimal? get _effectiveElevation => switch (_elevationMode) {
    _ElevationMode.chip => _elevation,
    _ElevationMode.none => null,
    _ElevationMode.custom => ZoneRules.parseElevation(
      _elevationController.text,
    ).value,
  };

  void _refreshNumber() {
    if (!_numberTouched) _roomNumber = _nextRoomNumber();
  }

  List<String> get _blocks => [
    for (final block in {for (final z in _zones) z.block}) block,
  ];

  List<Decimal> get _elevations {
    final values = {
      for (final z in _zones)
        if (z.block == _block && z.elevation != null) z.elevation!,
    }.toList()..sort();
    return values;
  }

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    final block = _effectiveBlock ?? '';
    String? blockError;
    String? elevationError;
    String? labelError;
    Decimal? elevation;

    if (block.isEmpty || block.length > ZoneRules.blockMaxLength) {
      blockError = l10n.zoneBlockRequired;
    }
    switch (_elevationMode) {
      case _ElevationMode.chip:
        elevation = _elevation;
      case _ElevationMode.none:
        elevation = null;
      case _ElevationMode.custom:
        final parsed = ZoneRules.parseElevation(_elevationController.text);
        elevation = parsed.value;
        elevationError = switch (parsed.problem) {
          null => null,
          ElevationProblem.invalid => l10n.zoneElevationInvalid,
          ElevationProblem.outOfRange => l10n.zoneElevationOutOfRange(
            ZoneRules.minLabel,
            ZoneRules.maxLabel,
          ),
        };
    }
    final roomLabel = _roomLabelController.text.trim();
    if (_roomType == 'Other' && roomLabel.isEmpty) {
      labelError = l10n.zoneRoomLabelRequired;
    }
    final area = ZoneRules.parseArea(_areaController.text);
    final areaError = area.invalid ? l10n.zoneAreaInvalid : null;

    if (blockError != null ||
        elevationError != null ||
        labelError != null ||
        areaError != null) {
      setState(() {
        _blockError = blockError;
        _elevationError = elevationError;
        _roomLabelError = labelError;
        _areaError = areaError;
      });
      unawaited(HapticFeedback.heavyImpact());
      // Fait defiler jusqu'a la premiere section en erreur (sinon elle peut rester hors ecran).
      final firstError = blockError != null
          ? _blockKey
          : elevationError != null
          ? _elevationKey
          : labelError != null
          ? _roomKey
          : _areaKey;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = firstError.currentContext;
        if (target != null) {
          unawaited(
            Scrollable.ensureVisible(
              target,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            ),
          );
        }
      });
      return;
    }

    // Bouton inactif des l'appui : un second appui ne part pas (anti-doublon).
    setState(() {
      _saving = true;
      _blockError = _elevationError = _roomLabelError = _areaError = null;
    });

    final editing = widget.editing;
    if (editing != null) {
      await _saveEdit(
        editing,
        block: block,
        elevation: elevation,
        roomLabel: roomLabel,
        area: area.value,
      );
      return;
    }

    final preview = ZoneRow(
      id: _clientId,
      siteId: widget.siteId,
      block: block,
      elevation: elevation,
      roomType: _roomType,
      // Pas de numero sans local, ni pour « Autre » (libelle libre a la place).
      roomNumber: (_roomType == null || _roomType == 'Other')
          ? null
          : _roomNumber,
      roomLabel: _roomType == 'Other' ? roomLabel : null,
      area: area.value,
      version: 0,
      isPending: true,
      createdAt: DateTime.now().toUtc(),
    );
    final result = await widget.repository.save(
      NewZone(
        clientId: _clientId,
        siteId: widget.siteId,
        userId: widget.userId,
        block: block,
        elevation: elevation,
        roomType: preview.roomType,
        roomNumber: preview.roomNumber,
        roomLabel: preview.roomLabel,
        area: area.value,
        label: zoneLabel(l10n, preview),
      ),
      replacing: widget.replacing,
    );
    if (!mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case ZoneSaved():
        unawaited(HapticFeedback.mediumImpact());
        messenger.showSnackBar(SnackBar(content: Text(l10n.zoneSavedPending)));
        Navigator.of(context).pop(true);
      case ZoneAlreadyExists(:final existing):
        // Doublon : on ouvre la zone existante, aucune saisie en double (CA-011.4).
        unawaited(HapticFeedback.heavyImpact());
        await widget.repository.rememberZone(widget.userId, existing.id);
        if (!mounted) return;
        messenger.showSnackBar(SnackBar(content: Text(l10n.zoneExists)));
        Navigator.of(context).pop(false);
      case ZoneAlreadySaved():
        Navigator.of(context).pop(true);
    }
  }

  /// « Modifier » : envoi au serveur (en ligne), puis la zone du serveur remplace la locale.
  Future<void> _saveEdit(
    ZoneRow zone, {
    required String block,
    required Decimal? elevation,
    required String roomLabel,
    required Decimal? area,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final remote = widget.remote;
    if (remote == null) {
      setState(() => _saving = false);
      return;
    }
    final other = _roomType == 'Other';
    try {
      final updated = await remote.updateZone(
        siteId: widget.siteId,
        zone: zone,
        block: block,
        roomType: _roomType,
        roomNumber: (_roomType == null || other) ? null : _roomNumber,
        roomLabel: other ? roomLabel : null,
        elevation: elevation == null
            ? null
            : double.parse(elevation.toStringAsFixed(2)),
        area: area == null ? null : double.parse(area.toStringAsFixed(2)),
      );
      await widget.repository.applyServerZones([updated]);
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      messenger.showSnackBar(SnackBar(content: Text(l10n.zoneUpdated)));
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      unawaited(HapticFeedback.heavyImpact());
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            error is NetworkApiException || error is TimeoutApiException
                ? l10n.teamNeedsNetwork
                : apiErrorMessage(l10n, error),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    Widget section(String title, Widget child, {Key? key}) => Padding(
      key: key,
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleSmall),
          ),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.editing == null ? l10n.zoneAddTitle : l10n.zoneEditTitle,
        ),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.all(AppSizes.screenPadding),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          section(
                            l10n.zoneBlock,
                            _blockSection(l10n),
                            key: _blockKey,
                          ),
                          section(
                            l10n.zoneElevation,
                            _elevationSection(l10n),
                            key: _elevationKey,
                          ),
                          section(
                            l10n.zoneRoomType,
                            _roomSection(l10n),
                            key: _roomKey,
                          ),
                          if (_roomType != null && _roomType != 'Other')
                            section(l10n.zoneRoomNumber, _numberStepper(l10n)),
                          section(
                            l10n.zoneArea,
                            _areaSection(l10n),
                            key: _areaKey,
                          ),
                          _previewCard(l10n),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(AppSizes.screenPadding),
                    child: SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 3,
                                ),
                              )
                            : Text(l10n.zoneSave),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _blockSection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OptionChips<String>(
        options: _blocks,
        selected: _newBlock ? null : _block,
        searchHint: l10n.zoneSearchHint,
        searchText: (b) => b,
        labelBuilder: (context, block, style) => LtrText(block, style: style),
        onSelected: (block) => setState(() {
          _block = block;
          _newBlock = false;
          _elevation = null;
          _elevationMode = _ElevationMode.chip;
          _refreshNumber();
        }),
        trailing: [
          OptionChip(
            selected: _newBlock,
            onSelected: () => setState(() {
              _newBlock = true;
              _refreshNumber();
            }),
            child: (style) => Text(l10n.zoneBlockNew, style: style),
          ),
        ],
      ),
      if (_newBlock) ...[
        const SizedBox(height: 12),
        TextField(
          controller: _blockController,
          maxLength: ZoneRules.blockMaxLength,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            labelText: l10n.zoneBlockNewLabel,
            errorText: _blockError,
          ),
          onChanged: (_) => setState(_refreshNumber),
        ),
      ] else if (_blockError != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            _blockError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
    ],
  );

  Widget _elevationSection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OptionChips<Decimal>(
        options: _newBlock ? const [] : _elevations,
        selected: _elevationMode == _ElevationMode.chip ? _elevation : null,
        searchHint: l10n.zoneSearchHint,
        searchText: signedElevation,
        labelBuilder: (context, value, style) =>
            LtrText(elevationWithUnit(value), style: style),
        onSelected: (value) => setState(() {
          _elevation = value;
          _elevationMode = _ElevationMode.chip;
          _elevationError = null;
          _refreshNumber();
        }),
        trailing: [
          OptionChip(
            selected: _elevationMode == _ElevationMode.custom,
            onSelected: () => setState(() {
              _elevationMode = _ElevationMode.custom;
              _refreshNumber();
            }),
            child: (style) => Text(l10n.zoneElevationOther, style: style),
          ),
          OptionChip(
            selected: _elevationMode == _ElevationMode.none,
            onSelected: () => setState(() {
              _elevationMode = _ElevationMode.none;
              _elevationError = null;
              _refreshNumber();
            }),
            child: (style) => Text(l10n.zoneElevationNone, style: style),
          ),
        ],
      ),
      if (_elevationMode == _ElevationMode.custom) ...[
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextField(
                controller: _elevationController,
                // Clavier numerique decimal, avec le signe ; des lettres sont impossibles a saisir.
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.,+\-−]')),
                ],
                textDirection: TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: l10n.zoneElevationLabel,
                  // L'unite est toujours le metre : affichee, non modifiable.
                  suffixText: 'm',
                  helperText: l10n.zoneElevationHelp(
                    ZoneRules.minLabel,
                    ZoneRules.maxLabel,
                  ),
                  errorText: _elevationError,
                ),
                onChanged: (_) => setState(() {
                  _elevationError = null;
                  _refreshNumber();
                }),
              ),
            ),
            const SizedBox(width: 8),
            // Touche +/- : change le signe sans repasser par le clavier.
            IconButton.outlined(
              tooltip: '+ / −',
              icon: const Icon(Icons.exposure),
              onPressed: _toggleSign,
            ),
          ],
        ),
      ],
    ],
  );

  void _toggleSign() {
    final text = _elevationController.text.trim();
    final flipped = text.startsWith('-') || text.startsWith('−')
        ? text.substring(1)
        : '-$text';
    _elevationController.value = TextEditingValue(
      text: flipped,
      selection: TextSelection.collapsed(offset: flipped.length),
    );
    setState(() => _elevationError = null);
  }

  /// Superficie (m²), facultative : meme champ que le formulaire web.
  Widget _areaSection(AppLocalizations l10n) => TextField(
    controller: _areaController,
    keyboardType: const TextInputType.numberWithOptions(decimal: true),
    inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
    textDirection: TextDirection.ltr,
    decoration: InputDecoration(
      labelText: l10n.zoneAreaLabel,
      suffixText: 'm²',
      helperText: l10n.zoneAreaHelp,
      errorText: _areaError,
    ),
    onChanged: (_) => setState(() => _areaError = null),
  );

  /// Apercu : la zone telle qu'elle sera enregistree (comme « Aperçu » sur le web).
  Widget _previewCard(AppLocalizations l10n) {
    final elevation = _effectiveElevation;
    final block = _effectiveBlock;
    final room = _roomType;
    final preview = ZoneRow(
      id: _clientId,
      siteId: widget.siteId,
      block: block == null || block.isEmpty ? '…' : block,
      elevation: elevation,
      roomType: room,
      roomNumber: (room == null || room == 'Other') ? null : _roomNumber,
      roomLabel: room == 'Other' ? _roomLabelController.text.trim() : null,
      version: 0,
      isPending: true,
      createdAt: DateTime.now().toUtc(),
    );
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppSizes.radius),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.zonePreview, style: theme.textTheme.bodySmall),
          const SizedBox(height: 4),
          LtrText(zoneLabel(l10n, preview), style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }

  Widget _roomSection(AppLocalizations l10n) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      OptionChips<String>(
        options: roomTypeChoices(),
        selected: _roomType,
        searchThreshold: 99,
        searchText: (t) => t,
        labelBuilder: (context, type, style) =>
            Text(roomTypeLabel(l10n, type), style: style),
        onSelected: (type) => setState(() {
          _roomType = type;
          _numberTouched = false;
          _roomNumber = _nextRoomNumber();
        }),
        trailing: [
          OptionChip(
            selected: _roomType == null,
            onSelected: () => setState(() => _roomType = null),
            child: (style) => Text(l10n.zoneRoomNone, style: style),
          ),
          if (widget.canCreateRoomType && widget.remote != null)
            OptionChip(
              selected: false,
              onSelected: _newRoomType,
              child: (style) => Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add, size: 20),
                  const SizedBox(width: 4),
                  Text(l10n.roomTypeNew, style: style),
                ],
              ),
            ),
        ],
      ),
      if (_roomType == 'Other') ...[
        const SizedBox(height: 12),
        TextField(
          controller: _roomLabelController,
          maxLength: ZoneRules.roomLabelMaxLength,
          decoration: InputDecoration(
            labelText: l10n.zoneRoomLabel,
            errorText: _roomLabelError,
          ),
          onChanged: (_) => setState(() => _roomLabelError = null),
        ),
      ],
    ],
  );

  /// Numero avec « − » et « + » de 56 dp (CA-011.1) ; chiffres 0-9, toujours de gauche a droite.
  Widget _numberStepper(AppLocalizations l10n) => Row(
    children: [
      IconButton.filledTonal(
        tooltip: l10n.zoneRoomNumberLess,
        iconSize: 32,
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
        icon: const Icon(Icons.remove),
        onPressed: _roomNumber > ZoneRules.roomNumberMin
            ? () => setState(() {
                _roomNumber--;
                _numberTouched = true;
              })
            : null,
      ),
      Expanded(
        child: Center(
          child: LtrText(
            _roomNumber.toString().padLeft(2, '0'),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      ),
      IconButton.filledTonal(
        tooltip: l10n.zoneRoomNumberMore,
        iconSize: 32,
        constraints: const BoxConstraints.tightFor(width: 56, height: 56),
        icon: const Icon(Icons.add),
        onPressed: _roomNumber < ZoneRules.roomNumberMax
            ? () => setState(() {
                _roomNumber++;
                _numberTouched = true;
              })
            : null,
      ),
    ],
  );
}
