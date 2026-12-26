import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart' as api;
import 'package:chantier_mobile/core/l10n/error_messages.dart';
import 'package:chantier_mobile/core/l10n/formatters.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/core/theme/app_sizes.dart';
import 'package:chantier_mobile/features/sites/data/sites_admin_remote.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/option_chips.dart';
import 'package:chantier_mobile/l10n/generated/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Code d'un chantier : majuscules, chiffres et tirets, 3 a 30 caracteres (comme le web).
final RegExp siteCodePattern = RegExp(r'^[A-Z0-9][A-Z0-9-]{2,29}$');

/// Nombre saisi (virgule ou point) ; `null` si vide ou illisible.
double? parseSiteNumber(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));

/// Creation et modification d'un chantier (US-SOCLE-008), **en ligne** : le chantier modifie est lu
/// sur le serveur (version, montant du marche). Le code se donne a la creation et ne change plus.
/// Le montant n'existe qu'avec `ContractAmount.View` et n'est jamais envoye sans ce droit.
/// Renvoie `true` (via `pop`) quand le chantier a ete enregistre.
class SiteFormScreen extends StatefulWidget {
  const SiteFormScreen({
    required this.remote,
    required this.canEditAmount,
    this.siteId,
    super.key,
  });

  final SitesAdminRemote remote;
  final bool canEditAmount;

  /// Chantier a modifier ; absent pour une creation.
  final String? siteId;

  @override
  State<SiteFormScreen> createState() => _SiteFormScreenState();
}

class _SiteFormScreenState extends State<SiteFormScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  final _nameAr = TextEditingController();
  final _owner = TextEditingController();
  final _contractNumber = TextEditingController();
  final _amount = TextEditingController();
  final _delay = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  TextEditingController? _communeField;

  api.SiteResponse? _site;
  List<api.SiteTypeResponse> _types = const [];
  List<api.WilayaResponse> _wilayas = const [];
  List<api.CommuneResponse> _communes = const [];
  String _type = '';
  String _wilaya = '';
  String _commune = '';
  DateTime? _ods;
  ApiException? _loadError;
  String? _error;
  String? _notice;
  var _loading = true;
  var _saving = false;
  var _submitted = false;

  bool get _isCreation => widget.siteId == null;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    for (final controller in [
      _code,
      _name,
      _nameAr,
      _owner,
      _contractNumber,
      _amount,
      _delay,
      _latitude,
      _longitude,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final results = await Future.wait<Object?>([
        widget.remote.siteTypes(includeInactive: false),
        widget.remote.wilayas(),
        if (!_isCreation) widget.remote.site(widget.siteId!),
      ]);
      if (!mounted) return;
      final types = results[0]! as List<api.SiteTypeResponse>;
      final wilayas = results[1]! as List<api.WilayaResponse>;
      final site = _isCreation ? null : results[2]! as api.SiteResponse;
      setState(() {
        _types = types;
        _wilayas = wilayas;
        _site = site;
        _loading = false;
      });
      if (site != null) {
        _fill(site);
      } else if (_type.isEmpty && types.isNotEmpty) {
        setState(() => _type = types.first.code);
      }
      unawaited(_loadCommunes());
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _loadError = error;
        _loading = false;
      });
    }
  }

  void _fill(api.SiteResponse site) {
    setState(() {
      _code.text = site.code;
      _name.text = site.name;
      _nameAr.text = site.nameAr ?? '';
      _owner.text = site.owner;
      _contractNumber.text = site.contractNumber ?? '';
      _amount.text = site.contractAmount == null
          ? ''
          : _plain(site.contractAmount!);
      _delay.text = site.delayDays?.toString() ?? '';
      _latitude.text = site.latitude == null ? '' : _plain(site.latitude!);
      _longitude.text = site.longitude == null ? '' : _plain(site.longitude!);
      _type = site.type;
      _wilaya = site.wilaya;
      _commune = site.commune;
      _ods = site.odsDate;
    });
  }

  static String _plain(double value) => value == value.roundToDouble()
      ? value.toInt().toString()
      : value.toString();

  Future<void> _loadCommunes() async {
    final code = _wilayas.where((w) => w.nameFr == _wilaya).firstOrNull?.code;
    if (code == null) {
      if (mounted) setState(() => _communes = const []);
      return;
    }
    try {
      final communes = await widget.remote.communes(code);
      if (mounted) setState(() => _communes = communes);
    } on ApiException {
      // Une saisie libre de la commune reste acceptee.
    }
  }

  Future<void> _suggestCode() async {
    try {
      final code = await widget.remote.suggestCode(
        type: _type,
        name: _name.text,
      );
      if (code != null && mounted) setState(() => _code.text = code);
    } on ApiException catch (error) {
      if (mounted) setState(() => _error = _message(error));
    }
  }

  Future<void> _pickOds() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _ods ?? now,
      firstDate: DateTime(now.year - 10),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) setState(() => _ods = picked);
  }

  String _message(ApiException error) {
    final l10n = AppLocalizations.of(context);
    return error is NetworkApiException || error is TimeoutApiException
        ? l10n.siteFormOnline
        : apiErrorMessage(l10n, error);
  }

  // --- validation (le serveur reste juge) ---------------------------------------------------

  String? _required(String value) => _submitted && value.trim().isEmpty
      ? AppLocalizations.of(context).siteFormRequired
      : null;

  String? _numberError(
    String text, {
    double? min,
    double? max,
    bool integer = false,
    String? message,
  }) {
    if (!_submitted || text.trim().isEmpty) return null;
    final l10n = AppLocalizations.of(context);
    final value = parseSiteNumber(text);
    if (value == null ||
        (min != null && value < min) ||
        (max != null && value > max) ||
        (integer && value != value.roundToDouble())) {
      return message ?? l10n.siteFormNumberInvalid;
    }
    return null;
  }

  bool get _valid {
    final l10n = AppLocalizations.of(context);
    final hasLat = _latitude.text.trim().isNotEmpty;
    final hasLon = _longitude.text.trim().isNotEmpty;
    return (!_isCreation || siteCodePattern.hasMatch(_code.text.trim())) &&
        _name.text.trim().isNotEmpty &&
        _type.isNotEmpty &&
        _wilaya.isNotEmpty &&
        _currentCommune.isNotEmpty &&
        _owner.text.trim().isNotEmpty &&
        _numberError(_amount.text, min: 0) == null &&
        _numberError(
              _delay.text,
              min: 1,
              integer: true,
              message: l10n.siteFormDelayInvalid,
            ) ==
            null &&
        _numberError(_latitude.text, min: -90, max: 90) == null &&
        _numberError(_longitude.text, min: -180, max: 180) == null &&
        hasLat == hasLon;
  }

  String get _currentCommune => (_communeField?.text ?? _commune).trim();

  Future<void> _save() async {
    if (_saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() {
      _submitted = true;
      _error = null;
      _notice = null;
    });
    if (!_valid) return;
    final input = SiteInput(
      name: _name.text,
      nameAr: _nameAr.text,
      type: _type,
      wilaya: _wilaya,
      commune: _currentCommune,
      owner: _owner.text,
      contractNumber: _contractNumber.text,
      contractAmount: parseSiteNumber(_amount.text),
      delayDays: parseSiteNumber(_delay.text)?.toInt(),
      odsDate: _ods,
      latitude: parseSiteNumber(_latitude.text),
      longitude: parseSiteNumber(_longitude.text),
    );
    setState(() => _saving = true);
    try {
      final site = _site;
      if (site == null) {
        await widget.remote.createSite(
          SiteInput(
            name: input.name,
            nameAr: input.nameAr,
            type: input.type,
            wilaya: input.wilaya,
            commune: input.commune,
            owner: input.owner,
            contractNumber: input.contractNumber,
            contractAmount: widget.canEditAmount ? input.contractAmount : null,
            delayDays: input.delayDays,
            odsDate: input.odsDate,
            latitude: input.latitude,
            longitude: input.longitude,
          ),
          code: _code.text,
        );
      } else {
        await widget.remote.updateSite(
          site.id,
          input,
          version: site.version,
          withAmount: widget.canEditAmount,
        );
      }
      if (!mounted) return;
      unawaited(HapticFeedback.mediumImpact());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isCreation ? l10n.siteFormCreated : l10n.siteFormUpdated,
          ),
        ),
      );
      Navigator.of(context).pop(true);
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = _message(error);
      });
      if (error is ConflictApiException && !_isCreation) {
        // Version perimee : on relit le chantier, la personne verifie et enregistre a nouveau.
        await _load();
        if (mounted) {
          setState(() {
            _error = null;
            _notice = l10n.siteFormReloaded;
          });
        }
      }
    }
  }

  // --- affichage -----------------------------------------------------------------------------

  Widget _section(String label, Widget child) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );

  Widget _field(
    TextEditingController controller,
    String label, {
    String? error,
    TextInputType? keyboard,
    List<TextInputFormatter>? formatters,
    int? maxLength,
    bool ltr = false,
    TextCapitalization capitalization = TextCapitalization.none,
    Widget? suffix,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: TextField(
      controller: controller,
      keyboardType: keyboard,
      inputFormatters: formatters,
      maxLength: maxLength,
      textCapitalization: capitalization,
      textDirection: ltr ? TextDirection.ltr : null,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        suffixIcon: suffix,
      ),
    ),
  );

  static final _decimal = FilteringTextInputFormatter.allow(
    RegExp(r'[0-9.,\-]'),
  );

  Widget _form(AppLocalizations l10n, bool arabic) {
    final theme = Theme.of(context);
    final codeError = _submitted && !siteCodePattern.hasMatch(_code.text.trim())
        ? l10n.siteFormCodeInvalid
        : null;
    final coordinatesError =
        _submitted &&
            (_latitude.text.trim().isEmpty != _longitude.text.trim().isEmpty)
        ? l10n.siteFormCoordinatesTogether
        : null;
    return ListView(
      padding: const EdgeInsets.all(AppSizes.screenPadding),
      children: [
        if (_notice != null)
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_notice!),
            ),
          ),
        if (_isCreation)
          _field(
            _code,
            l10n.siteFormCode,
            error: codeError,
            ltr: true,
            maxLength: 30,
            capitalization: TextCapitalization.characters,
            formatters: [
              FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9-]')),
              TextInputFormatter.withFunction(
                (old, value) => value.copyWith(text: value.text.toUpperCase()),
              ),
            ],
            suffix: IconButton(
              tooltip: l10n.siteFormCodeSuggest,
              icon: const Icon(Icons.auto_fix_high),
              onPressed: _suggestCode,
            ),
          ),
        if (_isCreation)
          Text(l10n.siteFormCodeHelp, style: theme.textTheme.bodySmall),
        _field(
          _name,
          l10n.siteFormName,
          error: _required(_name.text),
          maxLength: 200,
        ),
        _field(_nameAr, l10n.siteFormNameAr, maxLength: 200),
        _section(
          l10n.siteType,
          OptionChips<api.SiteTypeResponse>(
            options: _types,
            selected: _types.where((t) => t.code == _type).firstOrNull,
            searchText: (type) => type.nameFr,
            labelBuilder: (context, type, style) => Text(
              arabic && (type.nameAr ?? '').isNotEmpty
                  ? type.nameAr!
                  : type.nameFr,
              style: style,
            ),
            onSelected: (type) => setState(() => _type = type.code),
          ),
        ),
        _section(
          l10n.siteWilaya,
          OptionChips<api.WilayaResponse>(
            options: _wilayas,
            selected: _wilayas.where((w) => w.nameFr == _wilaya).firstOrNull,
            searchText: (w) => '${w.code} ${w.nameFr} ${w.nameAr}',
            labelBuilder: (context, w, style) => Text(
              Formatters.isolateName(arabic ? w.nameAr : w.nameFr),
              style: style,
            ),
            onSelected: (w) {
              setState(() {
                _wilaya = w.nameFr;
                _commune = '';
                _communeField?.clear();
                _communes = const [];
              });
              unawaited(_loadCommunes());
            },
          ),
        ),
        if (_submitted && _wilaya.isEmpty)
          Text(
            l10n.siteFormRequired,
            style: TextStyle(color: theme.colorScheme.error),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Autocomplete<String>(
            key: ValueKey('commune-$_wilaya-${_communes.length}'),
            initialValue: TextEditingValue(text: _commune),
            optionsBuilder: (value) {
              final query = value.text.trim().toLowerCase();
              return [
                for (final commune in _communes)
                  if (query.isEmpty ||
                      commune.nameFr.toLowerCase().contains(query))
                    commune.nameFr,
              ];
            },
            onSelected: (value) => setState(() => _commune = value),
            fieldViewBuilder: (context, controller, focus, onSubmit) {
              _communeField = controller;
              return TextField(
                controller: controller,
                focusNode: focus,
                maxLength: 100,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: l10n.siteCommune,
                  errorText: _submitted && _currentCommune.isEmpty
                      ? l10n.siteFormRequired
                      : null,
                ),
              );
            },
          ),
        ),
        _field(
          _owner,
          l10n.siteOwner,
          error: _required(_owner.text),
          maxLength: 200,
        ),
        _field(
          _contractNumber,
          l10n.siteContractNumber,
          maxLength: 100,
          ltr: true,
        ),
        if (widget.canEditAmount)
          _field(
            _amount,
            '${l10n.siteContractAmount} (DZD)',
            keyboard: const TextInputType.numberWithOptions(decimal: true),
            formatters: [_decimal],
            ltr: true,
            error: _numberError(_amount.text, min: 0),
          ),
        _field(
          _delay,
          l10n.siteFormDelayLabel,
          keyboard: TextInputType.number,
          formatters: [FilteringTextInputFormatter.digitsOnly],
          ltr: true,
          error: _numberError(
            _delay.text,
            min: 1,
            integer: true,
            message: l10n.siteFormDelayInvalid,
          ),
        ),
        _section(
          l10n.siteFormOdsDate,
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickOds,
                  icon: const Icon(Icons.event_outlined),
                  label: Text(
                    _ods == null
                        ? l10n.siteFormNoDate
                        : Formatters.isolateLtr(Formatters.date(_ods!)),
                  ),
                ),
              ),
              if (_ods != null)
                IconButton(
                  tooltip: l10n.siteFormNoDate,
                  icon: const Icon(Icons.close),
                  onPressed: () => setState(() => _ods = null),
                ),
            ],
          ),
        ),
        _field(
          _latitude,
          l10n.siteFormLatitude,
          keyboard: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          formatters: [_decimal],
          ltr: true,
          error:
              _numberError(_latitude.text, min: -90, max: 90) ??
              coordinatesError,
        ),
        _field(
          _longitude,
          l10n.siteFormLongitude,
          keyboard: const TextInputType.numberWithOptions(
            decimal: true,
            signed: true,
          ),
          formatters: [_decimal],
          ltr: true,
          error: _numberError(_longitude.text, min: -180, max: 180),
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              _error!,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _saving ? null : _save,
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(AppSizes.primaryButtonHeight),
          ),
          child: _saving
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isCreation ? l10n.siteFormCreate : l10n.siteFormSave),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isCreation ? l10n.siteFormCreateTitle : l10n.siteFormEditTitle,
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_message(_loadError!), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: Text(l10n.actionRetry),
                    ),
                  ],
                ),
              ),
            )
          : _form(l10n, arabic),
    );
  }
}
