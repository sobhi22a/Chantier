import 'package:chantier_mobile/database/app_database.dart';

/// Un niveau d'une structure de zones : [count] zones du meme type dans chaque zone du niveau
/// precedent (ex. 4 appartements par etage), avec leur superficie et, pour les etages, la cote.
///
/// Ce sont des **entrees** : le serveur calcule les cotes (`elevationStart` + i x `elevationStep`)
/// et cree les zones ; le telephone n'additionne rien.
class ZoneLevelSpec {
  const ZoneLevelSpec({
    required this.roomType,
    required this.count,
    this.startNumber,
    this.area,
    this.elevationStart,
    this.elevationStep,
    this.sameLevel = false,
  });

  final String roomType;
  final int count;
  final int? startNumber;
  final double? area;
  final double? elevationStart;
  final double? elevationStep;

  /// Cree au meme niveau que le niveau precedent (memes parents), et non a l'interieur.
  final bool sameLevel;
}

/// Nombre maximal de niveaux d'une structure (le serveur refuse au-dela).
const int maxStructureLevels = 4;

/// Nombre maximal de lignes de niveaux (comme le back-office).
const int maxStructureEntries = 12;

/// Nombre maximal de zones creees d'un coup (le serveur refuse au-dela).
const int maxStructureZones = 1000;

/// Nombre de zones qu'une structure va creer : 6 etages x 4 appartements x 3 chambres ->
/// 6 + 24 + 72 = 102. Simple denombrement pour prevenir l'utilisateur ; le serveur fait foi.
///
/// [sameLevel] (meme longueur que [counts]) : un niveau « au meme niveau » s'ajoute a la
/// profondeur du precedent (3 chambres + 1 couloir par appartement = 4 zones par appartement).
int structureZoneCount(List<int> counts, {List<bool>? sameLevel}) {
  final depths = <int>[];
  for (var i = 0; i < counts.length; i++) {
    if (i > 0 && (sameLevel?[i] ?? false)) {
      depths[depths.length - 1] += counts[i];
    } else {
      depths.add(counts[i]);
    }
  }
  var perParent = 1;
  var total = 0;
  for (final count in depths) {
    perParent *= count;
    total += perParent;
    if (total > maxStructureZones) return total;
  }
  return total;
}

/// Nombre de profondeurs : les niveaux « au meme niveau » n'en ajoutent pas.
int structureDepth(List<bool> sameLevel) => [
  for (var i = 0; i < sameLevel.length; i++)
    if (i == 0 || !sameLevel[i]) i,
].length;

/// Types proposes par niveau, du plus haut au plus bas : bloc -> etage -> appartement -> chambre.
const String roomTypeFloor = 'Floor';
const String roomTypeApartment = 'Apartment';
const String roomTypeBedroom = 'Bedroom';

/// Niveaux proposes par defaut sous [parent] (`null` : sous un nouveau bloc).
List<ZoneLevelSpec> defaultStructureLevels(ZoneRow? parent) =>
    switch (parent?.roomType) {
      null => const [
        ZoneLevelSpec(roomType: roomTypeFloor, count: 6),
        ZoneLevelSpec(roomType: roomTypeApartment, count: 4),
        ZoneLevelSpec(roomType: roomTypeBedroom, count: 3),
      ],
      roomTypeFloor => const [
        ZoneLevelSpec(roomType: roomTypeApartment, count: 4),
        ZoneLevelSpec(roomType: roomTypeBedroom, count: 3),
      ],
      roomTypeApartment => const [
        ZoneLevelSpec(roomType: roomTypeBedroom, count: 3),
      ],
      _ => const [ZoneLevelSpec(roomType: roomTypeBedroom, count: 1)],
    };

/// Arbre des zones d'un chantier, construit en memoire depuis la liste locale : un parent absent
/// de la liste (pas encore recu) laisse la zone au premier niveau plutot que de la perdre.
class ZoneTree {
  ZoneTree(Iterable<ZoneRow> zones) : _byId = {for (final z in zones) z.id: z} {
    for (final zone in _byId.values) {
      final parent = zone.parentId;
      if (parent != null && _byId.containsKey(parent)) {
        _children.putIfAbsent(parent, () => []).add(zone);
      } else {
        roots.add(zone);
      }
    }
  }

  final Map<String, ZoneRow> _byId;
  final Map<String, List<ZoneRow>> _children = {};

  /// Zones de premier niveau, dans l'ordre de la liste d'origine.
  final List<ZoneRow> roots = [];

  ZoneRow? byId(String id) => _byId[id];

  List<ZoneRow> childrenOf(String id) => _children[id] ?? const [];

  int childCount(String id) => childrenOf(id).length;

  /// Nombre de zones contenues, a tous les niveaux.
  int descendantCount(String id) {
    var total = 0;
    final stack = [...childrenOf(id)];
    while (stack.isNotEmpty) {
      final zone = stack.removeLast();
      total++;
      stack.addAll(childrenOf(zone.id));
    }
    return total;
  }

  /// Chemin du premier niveau jusqu'a [id] compris.
  List<ZoneRow> pathTo(String id) {
    final path = <ZoneRow>[];
    var current = _byId[id];
    var guard = 0;
    while (current != null && guard++ < 16) {
      path.insert(0, current);
      final parent = current.parentId;
      current = parent == null ? null : _byId[parent];
    }
    return path;
  }
}

/// Nombre de zones d'un niveau : entier de 1 a 200 ; sinon `null`.
int? parseCountInput(String text) {
  final value = int.tryParse(text.trim());
  return value != null && value >= 1 && value <= 200 ? value : null;
}

/// Numero de depart : entier de 1 a 999 ; sinon `null`.
int? parseStartNumberInput(String text) {
  final value = int.tryParse(text.trim());
  return value != null && value >= 1 && value <= 999 ? value : null;
}

/// Superficie en m² : positive, 2 decimales au plus (virgule ou point) ; sinon `null`.
double? parseAreaInput(String text) {
  final trimmed = text.trim();
  if (!RegExp(r'^\d{1,6}(?:[.,]\d{1,2})?$').hasMatch(trimmed)) return null;
  final value = double.tryParse(trimmed.replaceAll(',', '.'));
  return value != null && value > 0 ? value : null;
}

/// Cote ou ecart en metres : signe permis, 2 decimales au plus ; sinon `null`.
double? parseElevationInput(String text) {
  final trimmed = text.trim().replaceAll('−', '-');
  if (!RegExp(r'^-?\d{1,2}(?:[.,]\d{1,2})?$').hasMatch(trimmed)) return null;
  return double.tryParse(trimmed.replaceAll(',', '.'));
}
