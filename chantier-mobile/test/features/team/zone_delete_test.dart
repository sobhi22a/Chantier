import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/auth/domain/auth_user.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:chantier_mobile/features/team/presentation/zones_screen.dart';
import 'package:chantier_mobile/features/zones/data/zones_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../support/fixtures.dart';
import '../../support/pump_app.dart';

class _Remote extends Mock implements TeamRemote {}

class _Zones extends Mock implements ZonesRepository {}

AuthUser _user(List<String> permissions) => AuthUser(
  id: 'u',
  userName: 'u.dev',
  fullName: 'Nadir S.',
  role: 'ConducteurTravaux',
  language: 'fr',
  mustChangePassword: false,
  permissions: permissions,
  permissionsVersion: 'v',
);

void main() {
  late _Remote remote;
  late _Zones zones;
  bool? deleted;

  setUp(() {
    remote = _Remote();
    zones = _Zones();
    deleted = null;
    when(() => zones.removeZoneTree(any(), any())).thenAnswer((_) async => 3);
  });

  ZoneActions actions(List<String> permissions) => ZoneActions(
    user: _user(permissions),
    remote: remote,
    zones: zones,
    siteId: 'site-uv18',
  );

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async => deleted = await actions([
                  Permissions.zonesDelete,
                ]).delete(context, zoneRow(), containedCount: 2),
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

  test('boutons selon les droits, jamais sur une zone avec ouvrier', () {
    final zone = zoneRow();
    final admin = actions([Permissions.zonesCreate, Permissions.zonesDelete]);
    final lecteur = actions([]);

    expect(admin.canDuplicate(zone, siteActive: true), isTrue);
    expect(admin.canDelete(zone, siteActive: true, hasWorkers: false), isTrue);
    expect(admin.canDelete(zone, siteActive: true, hasWorkers: true), isFalse);
    expect(
      admin.canDelete(zone, siteActive: false, hasWorkers: false),
      isFalse,
    );
    expect(
      admin.canDelete(
        zoneRow(isPending: true, version: 0),
        siteActive: true,
        hasWorkers: false,
      ),
      isFalse,
    );
    expect(lecteur.canDuplicate(zone, siteActive: true), isFalse);
    expect(
      lecteur.canDelete(zone, siteActive: true, hasWorkers: false),
      isFalse,
    );
  });

  testWidgets('confirmation, appel serveur puis nettoyage local', (
    tester,
  ) async {
    when(() => remote.deleteZone(any(), any())).thenAnswer((_) async {});
    await open(tester);

    expect(find.text('Supprimer cette zone ?'), findsOneWidget);
    expect(
      find.textContaining('La zone et ses 2 sous-zones seront supprimées.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();

    verify(() => remote.deleteZone('site-uv18', 'zone-1')).called(1);
    verify(() => zones.removeZoneTree('site-uv18', 'zone-1')).called(1);
    expect(deleted, isTrue);
    expect(find.text('Zone supprimée'), findsOneWidget);
  });

  testWidgets('annuler ne supprime rien', (tester) async {
    await open(tester);

    await tester.tap(find.text('Annuler'));
    await tester.pumpAndSettle();

    verifyNever(() => remote.deleteZone(any(), any()));
    expect(deleted, isFalse);
  });

  testWidgets('zone deja utilisee : message clair, rien n\'est retire', (
    tester,
  ) async {
    when(() => remote.deleteZone(any(), any())).thenThrow(
      const BusinessRuleApiException(status: 422, code: 'ZONE_UTILISEE'),
    );
    await open(tester);

    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();

    expect(find.textContaining('archivez-la'), findsOneWidget);
    verifyNever(() => zones.removeZoneTree(any(), any()));
    expect(deleted, isFalse);
  });
}
