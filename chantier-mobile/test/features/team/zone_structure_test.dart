import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/features/team/domain/zone_structure.dart';
import 'package:chantier_mobile/features/team/presentation/zone_structure_sheet.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fixtures.dart';

void main() {
  group('structureZoneCount', () {
    test('6 etages x 4 appartements x 3 chambres', () {
      expect(structureZoneCount([6, 4, 3]), 6 + 24 + 72);
    });

    test('un seul niveau', () => expect(structureZoneCount([5]), 5));

    test('s arrete au-dela du maximum', () {
      expect(structureZoneCount([100, 20]), greaterThan(maxStructureZones));
    });
  });

  group('saisies', () {
    test('nombre : 1 a 200', () {
      expect(parseCountInput('6'), 6);
      expect(parseCountInput('0'), isNull);
      expect(parseCountInput('201'), isNull);
      expect(parseCountInput(''), isNull);
    });

    test('superficie : virgule ou point, 2 decimales, positive', () {
      expect(parseAreaInput('85,5'), 85.5);
      expect(parseAreaInput('14.25'), 14.25);
      expect(parseAreaInput('14.256'), isNull);
      expect(parseAreaInput('0'), isNull);
      expect(parseAreaInput('abc'), isNull);
    });

    test('cote : signe permis', () {
      expect(parseElevationInput('3,20'), 3.2);
      expect(parseElevationInput('−1,90'), -1.9);
      expect(parseElevationInput('0'), 0);
      expect(parseElevationInput('1000'), isNull);
    });
  });

  group('niveaux au meme niveau', () {
    test('3 chambres + couloir + douche dans 4 appartements : 4 + 4 x 5', () {
      expect(
        structureZoneCount([4, 3, 1, 1], sameLevel: [false, false, true, true]),
        4 + 4 * 5,
      );
    });

    test('la profondeur ignore les niveaux au meme niveau', () {
      expect(structureDepth([false, false, true, true]), 2);
      expect(structureDepth([false, true]), 1);
      expect(structureDepth([false, false, false]), 3);
    });
  });

  group('types proposes', () {
    test(
      'tous les types du contrat sont proposes (cantine, refectoire, facade)',
      () {
        expect(structureRoomTypes, containsAll(roomTypeValues));
        expect(
          structureRoomTypes,
          containsAll(['Canteen', 'Refectory', 'Facade']),
        );
      },
    );
  });

  group('niveaux proposes', () {
    test('sous un nouveau bloc : etages, appartements, chambres', () {
      expect(defaultStructureLevels(null).map((l) => l.roomType), [
        roomTypeFloor,
        roomTypeApartment,
        roomTypeBedroom,
      ]);
    });

    test('sous un etage : appartements puis chambres', () {
      final floor = zoneRow(roomType: roomTypeFloor, roomNumber: 1);
      expect(defaultStructureLevels(floor).map((l) => l.roomType), [
        roomTypeApartment,
        roomTypeBedroom,
      ]);
    });

    test('sous un appartement : des chambres', () {
      final apartment = zoneRow(roomType: roomTypeApartment);
      expect(
        defaultStructureLevels(apartment).single.roomType,
        roomTypeBedroom,
      );
    });
  });

  group('ZoneTree', () {
    final block = zoneRow(
      id: 'bloc',
      elevation: null,
      roomType: null,
      roomNumber: null,
    );
    final floor = zoneRow(
      id: 'etage-1',
      parentId: 'bloc',
      roomType: roomTypeFloor,
      roomNumber: 1,
    );
    final apartment = zoneRow(
      id: 'appt-1',
      parentId: 'etage-1',
      roomType: roomTypeApartment,
      roomNumber: 1,
      area: '85.50',
    );
    final room = zoneRow(
      id: 'ch-1',
      parentId: 'appt-1',
      roomType: roomTypeBedroom,
      roomNumber: 1,
    );
    final flat = zoneRow(id: 'plat', block: 'Bloc 02');

    test('seules les zones de premier niveau sont des racines', () {
      final tree = ZoneTree([block, floor, apartment, room, flat]);
      expect(tree.roots.map((z) => z.id), ['bloc', 'plat']);
    });

    test('enfants directs et descendance', () {
      final tree = ZoneTree([block, floor, apartment, room, flat]);
      expect(tree.childrenOf('bloc').map((z) => z.id), ['etage-1']);
      expect(tree.childCount('plat'), 0);
      expect(tree.descendantCount('bloc'), 3);
    });

    test('chemin du bloc jusqu a la chambre', () {
      final tree = ZoneTree([block, floor, apartment, room]);
      expect(tree.pathTo('ch-1').map((z) => z.id), [
        'bloc',
        'etage-1',
        'appt-1',
        'ch-1',
      ]);
    });

    test('un parent absent laisse la zone au premier niveau', () {
      final tree = ZoneTree([floor]);
      expect(tree.roots.map((z) => z.id), ['etage-1']);
    });
  });
}
