import 'package:chantier_mobile/core/l10n/labels.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/zones/presentation/widgets/room_type_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/pump_app.dart';

class _Remote extends Mock implements TeamRemote {}

void main() {
  late _Remote remote;
  RoomTypeName? result;

  setUp(() {
    remote = _Remote();
    result = null;
    RoomTypeNames.replace(const []);
  });

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async =>
                    result = await showRoomTypeSheet(context, remote: remote),
                child: const Text('ouvrir'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('ouvrir'));
    await tester.pumpAndSettle();
  }

  testWidgets('le nom en francais est obligatoire', (tester) async {
    await open(tester);

    await tester.tap(find.text('Créer le type'));
    await tester.pumpAndSettle();

    expect(find.text('Le nom en français est obligatoire.'), findsOneWidget);
    verifyNever(
      () => remote.createRoomType(
        nameFr: any(named: 'nameFr'),
        nameAr: any(named: 'nameAr'),
      ),
    );
  });

  testWidgets('cree le type, le memorise et le propose aussitot', (
    tester,
  ) async {
    when(
      () => remote.createRoomType(
        nameFr: any(named: 'nameFr'),
        nameAr: any(named: 'nameAr'),
      ),
    ).thenAnswer(
      (_) async =>
          const RoomTypeName(code: 'Garage', nameFr: 'Garage', nameAr: 'مرآب'),
    );
    await open(tester);

    await tester.enterText(find.byType(TextField).first, 'Garage');
    await tester.enterText(find.byType(TextField).last, 'مرآب');
    await tester.tap(find.text('Créer le type'));
    await tester.pumpAndSettle();

    verify(
      () => remote.createRoomType(nameFr: 'Garage', nameAr: 'مرآب'),
    ).called(1);
    expect(result?.code, 'Garage');
    expect(roomTypeChoices(), contains('Garage'));
    expect(roomTypeChoices().last, 'Other');
  });

  testWidgets('nom deja pris : erreur sous le champ', (tester) async {
    when(
      () => remote.createRoomType(
        nameFr: any(named: 'nameFr'),
        nameAr: any(named: 'nameAr'),
      ),
    ).thenThrow(
      const BusinessRuleApiException(status: 422, code: 'TYPE_LOCAL_EXISTANT'),
    );
    await open(tester);

    await tester.enterText(find.byType(TextField).first, 'Classe');
    await tester.tap(find.text('Créer le type'));
    await tester.pumpAndSettle();

    expect(find.text('Un type de local porte déjà ce nom.'), findsOneWidget);
    expect(result, isNull);
  });

  testWidgets('hors ligne : message clair', (tester) async {
    when(
      () => remote.createRoomType(
        nameFr: any(named: 'nameFr'),
        nameAr: any(named: 'nameAr'),
      ),
    ).thenThrow(const NetworkApiException());
    await open(tester);

    await tester.enterText(find.byType(TextField).first, 'Garage');
    await tester.tap(find.text('Créer le type'));
    await tester.pumpAndSettle();

    expect(
      find.text('Connexion requise pour créer un type de local.'),
      findsOneWidget,
    );
  });
}
