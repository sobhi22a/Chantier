import 'dart:io';

import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/database/tables/sync_state.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../generated_migrations/schema.dart';
import '../support/test_database.dart';

void main() {
  setUpAll(ensureSqliteForTests);

  late SchemaVerifier verifier;

  setUp(() => verifier = SchemaVerifier(GeneratedHelper()));

  test(
    'le schema Dart correspond au schema exporte de la version courante',
    () async {
      const version = AppDatabase.currentSchemaVersion;
      final connection = await verifier.startAt(version);
      final db = AppDatabase(connection);
      addTearDown(db.close);

      // Echoue si une table ou une colonne a change sans `dart run drift_dev schema dump`.
      await verifier.migrateAndValidate(db, version);
    },
  );

  test(
    'chaque version du schema a son export JSON (aucune migration oubliee)',
    () {
      final dumps =
          Directory('drift_schemas')
              .listSync()
              .whereType<File>()
              .map(
                (f) => RegExp(r'drift_schema_v(\d+)\.json$').firstMatch(f.path),
              )
              .whereType<RegExpMatch>()
              .map((m) => int.parse(m.group(1)!))
              .toList()
            ..sort();

      expect(dumps, isNotEmpty);
      expect(
        dumps.last,
        AppDatabase.currentSchemaVersion,
        reason:
            'schemaVersion change : relancer `dart run drift_dev schema dump '
            'lib/database/app_database.dart drift_schemas/` puis `schema generate`',
      );
      expect(dumps, [
        for (var v = 1; v <= dumps.last; v++) v,
      ], reason: 'pas de trou');
    },
  );

  test(
    'v1 -> v4 : la file d envoi et les chantiers sont conserves, les tables sont creees',
    () async {
      final schema = await verifier.schemaAt(1);
      // Donnees d'un telephone en service sous le schema 1 : une saisie en attente.
      schema.rawDatabase.execute("""
        INSERT INTO outbox_operations
          (client_id, owner_user_id, entity, operation, site_id, label, payload_json,
           base_version, status, attempts, last_error_code, created_at)
        VALUES
          ('c-1', 'user-a', 'zone', 'create', 'site-uv18', 'Zone Bloc 01', '{}',
           NULL, 'rejected', 2, 'CHANTIER_ARCHIVE', 1795600000)
      """);

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      final kept = (await db.outboxDao.getByClientId('c-1'))!;
      expect(kept.ownerUserId, 'user-a');
      expect(kept.lastErrorCode, 'CHANTIER_ARCHIVE');
      expect(kept.attempts, 2);
      expect(kept.conflictJson, isNull);
      expect(kept.conflictFields, isNull);

      for (final table in [
        'products',
        'suppliers',
        'material_requests',
        'deliveries',
        'delivery_photos',
        'pending_photo_files',
        'app_settings',
      ]) {
        final rows = await db
            .customSelect('SELECT COUNT(*) AS n FROM $table')
            .getSingle();
        expect(rows.read<int>('n'), 0, reason: table);
      }
      // Les index du lot existent aussi (migrateAndValidate compare au schema attendu).
      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
          )
          .get();
      expect(
        indexes.map((r) => r.read<String>('name')),
        containsAll([
          'idx_material_requests_site_status',
          'idx_material_requests_site_product',
          'idx_deliveries_site_request',
          'idx_delivery_photos_delivery',
          'idx_pending_photo_files_owner',
          'idx_products_active',
        ]),
      );
    },
  );
  test(
    'v2 -> v4 : les demandes du telephone sont conservees, sans en-tete ni sous-statut avant la synchronisation',
    () async {
      final schema = await verifier.schemaAt(2);
      schema.rawDatabase.execute("""
        INSERT INTO material_requests
          (id, site_id, number, quantity_value, quantity_unit, needed_by, status, version, created_at)
        VALUES
          ('srv-1', 'site-uv18', 'DEM-014', '300', 'sac', '2026-11-28', 'Requested', 12, 1795600000)
      """);

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      final kept = await db
          .customSelect('SELECT * FROM material_requests')
          .getSingle();
      expect(kept.read<String>('number'), 'DEM-014');
      expect(kept.readNullable<String>('group_id'), isNull);
      expect(kept.readNullable<String>('group_client_id'), isNull);
      expect(kept.readNullable<int>('line_number'), isNull);
      expect(kept.readNullable<String>('group_note'), isNull);
      expect(kept.readNullable<String>('sub_status_name'), isNull);
    },
  );

  test(
    'v3 -> v4 : colonnes du sous-statut, puis tout se relit au serveur',
    () async {
      final schema = await verifier.schemaAt(3);
      schema.rawDatabase.execute(
        "INSERT INTO sync_state (key, value) VALUES ('cursor', 'abc'), ('initial_sync_done', 'true')",
      );
      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);

      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      final state = await db.customSelect('SELECT * FROM sync_state').get();
      final values = {
        for (final row in state)
          row.read<String>('key'): row.read<String>('value'),
      };
      expect(values.containsKey('cursor'), isFalse);
      expect(values['full_reload'], 'true');
      // Le chantier deja la reste consultable sans reseau.
      expect(values['initial_sync_done'], 'true');
    },
  );

  test(
    'v4 -> v5 : les tables de la caisse sont creees, rien d existant n est touche',
    () async {
      final schema = await verifier.schemaAt(4);
      schema.rawDatabase.execute("""
        INSERT INTO sites
          (id, code, name, type, wilaya, commune, owner, version, created_at, created_by_name)
        VALUES
          ('site-uv18', 'UV18', 'Ecole UV18', 'School', 'Alger', 'Alger Centre', 'Wilaya', 3,
           1795600000, 'Admin')
      """);

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      final kept = await db.customSelect('SELECT * FROM sites').getSingle();
      expect(kept.read<String>('code'), 'UV18');

      for (final table in [
        'cash_categories',
        'site_people',
        'cash_boxes',
        'cash_transfers',
        'cash_expenses',
        'cash_photos',
        'pending_cash_photo_files',
      ]) {
        final rows = await db
            .customSelect('SELECT COUNT(*) AS n FROM $table')
            .getSingle();
        expect(rows.read<int>('n'), 0, reason: table);
      }
      // Les index de la caisse existent aussi (migrateAndValidate compare au schema attendu).
      final indexes = await db
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name LIKE 'idx_%'",
          )
          .get();
      expect(
        indexes.map((r) => r.read<String>('name')),
        containsAll([
          'idx_site_people_site',
          'idx_cash_transfers_box',
          'idx_cash_expenses_box',
          'idx_cash_photos_expense',
          'idx_pending_cash_photo_files_owner',
        ]),
      );
    },
  );

  test(
    'v5 -> v6 : les zones gardent leurs donnees, gagnent parent et surface, et tout se relit',
    () async {
      final schema = await verifier.schemaAt(5);
      schema.rawDatabase.execute("""
        INSERT INTO sites
          (id, code, name, type, wilaya, commune, owner, version, created_at, created_by_name)
        VALUES
          ('site-uv18', 'UV18', 'Ecole UV18', 'School', 'Alger', 'Alger Centre', 'Wilaya', 3,
           1795600000, 'Admin')
      """);
      schema.rawDatabase.execute("""
        INSERT INTO zones
          (id, site_id, block, room_type, room_number, version, is_pending, created_at)
        VALUES
          ('zone-1', 'site-uv18', 'Bloc 01', 'Classroom', 2, 200, 0, 1795600000)
      """);

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      final kept = await db.customSelect('SELECT * FROM zones').getSingle();
      expect(kept.read<String>('block'), 'Bloc 01');
      expect(kept.readNullable<String>('parent_id'), isNull);
      expect(kept.readNullable<String>('area'), isNull);
      final state = await db.customSelect('SELECT * FROM sync_state').get();
      expect(
        {for (final r in state) r.read<String>('key')},
        contains('full_reload'),
        reason: 'les zones sont relues pour recevoir parent et surface',
      );
    },
  );

  test(
    'v6 -> v7 : table du pointage creee, saisies gardees, tout se relit',
    () async {
      final schema = await verifier.schemaAt(6);
      schema.rawDatabase.execute("""
      INSERT INTO outbox_operations
        (client_id, owner_user_id, entity, operation, label, payload_json, created_at)
      VALUES ('c-1', 'user-a', 'zone', 'create', 'Zone', '{}', 1795600000)
    """);

      final db = AppDatabase(schema.newConnection());
      addTearDown(db.close);
      await verifier.migrateAndValidate(db, AppDatabase.currentSchemaVersion);

      expect(await db.select(db.attendances).get(), isEmpty);
      expect(await db.select(db.outboxOperations).get(), hasLength(1));
      expect(await db.syncStateDao.get(SyncStateKeys.fullReload), 'true');
    },
  );
}
