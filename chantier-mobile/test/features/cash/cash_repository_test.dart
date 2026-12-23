import 'package:chantier_mobile/core/sync/outbox_repository.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_operations.dart';
import 'package:chantier_mobile/features/materials/data/materials_repository.dart'
    show QueueResult;
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_json.dart';
import '../../support/fixtures.dart';
import '../../support/test_database.dart';

CashExpenseDraft draft({
  String amount = '3500.00',
  DateTime? date,
  String categoryId = 'cat-materiaux',
  String? tierId,
  String? beneficiaryName,
  String? note,
  String? noProofReasonCode,
  bool withPhoto = false,
}) => CashExpenseDraft(
  amount: Decimal.parse(amount),
  date: date ?? DateTime.utc(2026, 11, 10),
  categoryId: categoryId,
  tierId: tierId,
  beneficiaryName: beneficiaryName,
  note: note,
  noProofReasonCode: noProofReasonCode,
  withPhoto: withPhoto,
);

void main() {
  late AppDatabase db;
  late CashRepository repository;
  late OutboxRepository outbox;
  late DateTime clock;
  late int localWrites;

  setUp(() async {
    db = createTestDatabase();
    clock = DateTime.utc(2026, 12, 1, 9, 0);
    localWrites = 0;
    outbox = OutboxRepository(db);
    repository = CashRepository(
      database: db,
      outbox: outbox,
      now: () => clock,
      onLocalWrite: () => localWrites++,
    );
  });
  tearDown(() => db.close());

  group('createExpense', () {
    test('ligne locale en attente + operation cashExpense/create', () async {
      final result = await repository.createExpense(
        clientId: 'c-1',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: 'user-chef',
        holderName: 'Mourad B.',
        draft: draft(),
        label: '3 500 DZD · Materiaux',
        photoLabel: 'Justificatif',
        maxPhotos: 5,
      );

      expect(result, isA<CashSaved>());
      final row = await db.cashExpensesDao.getById('c-1');
      expect(row!.isPending, isTrue);
      expect(row.version, 0);
      expect(row.amount, Decimal.parse('3500.00'));
      final op = (await db.outboxDao.getByClientId('c-1'))!;
      expect(op.entity, CashExpenseEntity.name);
      expect(op.operation, CashExpenseEntity.create);
      expect(op.siteId, 'site-uv18');
      expect(localWrites, 1);
    });

    test(
      'double appui (meme clientId) : rien ecrit une seconde fois',
      () async {
        await repository.createExpense(
          clientId: 'c-1',
          cashBoxId: 'box-1',
          siteId: 'site-uv18',
          userId: 'user-chef',
          holderName: 'Mourad B.',
          draft: draft(),
          label: 'x',
          photoLabel: 'Justificatif',
          maxPhotos: 5,
        );
        final second = await repository.createExpense(
          clientId: 'c-1',
          cashBoxId: 'box-1',
          siteId: 'site-uv18',
          userId: 'user-chef',
          holderName: 'Mourad B.',
          draft: draft(),
          label: 'x',
          photoLabel: 'Justificatif',
          maxPhotos: 5,
        );

        expect(second, isA<CashAlreadySaved>());
        expect(localWrites, 1);
      },
    );
  });

  group('editExpense', () {
    test('depense jamais envoyee : la saisie en attente est modifiee', () async {
      await repository.createExpense(
        clientId: 'c-1',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: 'user-chef',
        holderName: 'Mourad B.',
        draft: draft(amount: '3500.00'),
        label: 'x',
        photoLabel: 'Justificatif',
        maxPhotos: 5,
      );
      final view = (await repository.watchExpense('c-1', 'user-chef').first)!;

      final result = await repository.editExpense(
        view: view,
        draft: draft(amount: '4000.00'),
        userId: 'user-chef',
        clientId: 'c-1-edit',
        label: 'x',
      );

      expect(result, isA<CashSaved>());
      final row = await db.cashExpensesDao.getById('c-1');
      expect(row!.amount, Decimal.parse('4000.00'));
      // Aucune nouvelle operation : la correction remplace celle de la creation.
      expect(await db.outboxDao.getByClientId('c-1-edit'), isNull);
    });

    test(
      'depense connue du serveur : operation cashExpense/update avec diff',
      () async {
        final stored = cashExpenseRow(
          id: 'srv-1',
          status: 'Submitted',
          amount: '3500.00',
          categoryId: 'cat-materiaux',
          isPending: false,
          version: 5,
        );
        await db.cashExpensesDao.upsertIfNewer(stored);
        final view = (await repository
            .watchExpense('srv-1', 'user-chef')
            .first)!;

        final result = await repository.editExpense(
          view: view,
          draft: draft(amount: '4200.00', categoryId: 'cat-autre'),
          userId: 'user-chef',
          clientId: 'c-edit-1',
          label: 'x',
        );

        expect(result, isA<CashSaved>());
        final op = (await db.outboxDao.getByClientId('c-edit-1'))!;
        expect(op.operation, CashExpenseEntity.update);
        expect(op.baseVersion, 5);
        final payload = op.cashPayload;
        expect(payload['changes'], {'amount': 4200, 'categoryId': 'cat-autre'});
        expect(payload['base'], {
          'amount': 3500,
          'categoryId': 'cat-materiaux',
        });
      },
    );

    test('aucun changement : CashUnchanged, rien ajoute', () async {
      final stored = cashExpenseRow(id: 'srv-1', isPending: false);
      await db.cashExpensesDao.upsertIfNewer(stored);
      final view = (await repository.watchExpense('srv-1', 'user-chef').first)!;

      final result = await repository.editExpense(
        view: view,
        draft: draft(
          amount: stored.amount.toString(),
          categoryId: stored.categoryId,
        ),
        userId: 'user-chef',
        clientId: 'c-edit-2',
        label: 'x',
      );

      expect(result, isA<CashUnchanged>());
      expect(await db.outboxDao.getByClientId('c-edit-2'), isNull);
    });
  });

  group('cancelExpense / resubmitExpense', () {
    test('annulation : une operation transition avec le motif', () async {
      final stored = cashExpenseRow(id: 'srv-2', status: 'Submitted');
      await db.cashExpensesDao.upsertIfNewer(stored);
      final view = (await repository.watchExpense('srv-2', 'user-chef').first)!;

      final result = await repository.cancelExpense(
        view: view,
        userId: 'user-chef',
        clientId: 'c-cancel-1',
        label: 'x',
        reasonCode: 'EntryError',
      );

      expect(result, QueueResult.queued);
      final op = (await db.outboxDao.getByClientId('c-cancel-1'))!;
      expect(op.cashTransitionAction, CashExpenseEntity.cancel);
      expect(op.cashPayload['reasonCode'], 'EntryError');
    });

    test(
      'double appui : la deuxieme annulation en attente n\'est pas ajoutee',
      () async {
        final stored = cashExpenseRow(id: 'srv-2', status: 'Submitted');
        await db.cashExpensesDao.upsertIfNewer(stored);
        final view = (await repository
            .watchExpense('srv-2', 'user-chef')
            .first)!;

        await repository.cancelExpense(
          view: view,
          userId: 'user-chef',
          clientId: 'c-cancel-a',
          label: 'x',
          reasonCode: 'EntryError',
        );
        final second = await repository.cancelExpense(
          view: view,
          userId: 'user-chef',
          clientId: 'c-cancel-b',
          label: 'x',
          reasonCode: 'EntryError',
        );

        expect(second, QueueResult.alreadyQueued);
        expect(await db.outboxDao.getByClientId('c-cancel-b'), isNull);
      },
    );

    test('renvoi (resubmit) : operation transition avec la reponse', () async {
      final stored = cashExpenseRow(id: 'srv-3', status: 'NeedsInfo');
      await db.cashExpensesDao.upsertIfNewer(stored);
      final view = (await repository.watchExpense('srv-3', 'user-chef').first)!;

      await repository.resubmitExpense(
        view: view,
        userId: 'user-chef',
        clientId: 'c-resubmit-1',
        label: 'x',
        reply: 'Facture jointe',
      );

      final op = (await db.outboxDao.getByClientId('c-resubmit-1'))!;
      expect(op.cashTransitionAction, CashExpenseEntity.resubmit);
      expect(op.cashPayload['reply'], 'Facture jointe');
    });
  });

  group('createReturn (restitution)', () {
    test('ligne locale en attente + operation cashTransfer/create', () async {
      final result = await repository.createReturn(
        clientId: 't-1',
        cashBoxId: 'box-1',
        siteId: 'site-uv18',
        userId: 'user-chef',
        amount: Decimal.parse('5000.00'),
        date: DateTime.utc(2026, 12, 1),
        paymentMode: 'Cash',
        label: 'x',
      );

      expect(result, isA<CashSaved>());
      final row = await db.cashTransfersDao.getById('t-1');
      expect(row!.kind, 'Return');
      expect(row.status, 'AwaitingConfirmation');
      final op = (await db.outboxDao.getByClientId('t-1'))!;
      expect(op.entity, CashTransferEntity.name);
      expect(op.operation, CashTransferEntity.create);
      expect(op.cashPayload['kind'], 'Return');
    });
  });

  group('confirmFunding / disputeFunding / cancelReturn', () {
    test(
      'confirm depuis AwaitingConfirmation : operation transition',
      () async {
        final stored = cashTransferRow(
          id: 'tr-1',
          kind: 'Funding',
          status: 'AwaitingConfirmation',
        );
        await db.cashTransfersDao.upsertIfNewer(stored);
        final view =
            (await repository.watchTransfers('box-1', 'user-chef').first).first;

        await repository.confirmFunding(
          view: view,
          userId: 'user-chef',
          clientId: 'c-confirm-1',
          label: 'x',
        );

        final op = (await db.outboxDao.getByClientId('c-confirm-1'))!;
        expect(op.cashTransitionAction, CashTransferEntity.confirm);
      },
    );

    test('dispute : motif et montant recu dans le payload', () async {
      final stored = cashTransferRow(
        id: 'tr-2',
        kind: 'Funding',
        status: 'AwaitingConfirmation',
      );
      await db.cashTransfersDao.upsertIfNewer(stored);
      final view =
          (await repository.watchTransfers('box-1', 'user-chef').first).first;

      await repository.disputeFunding(
        view: view,
        userId: 'user-chef',
        clientId: 'c-dispute-1',
        label: 'x',
        reasonCode: 'AmountMismatch',
        receivedAmount: Decimal.parse('18000'),
      );

      final op = (await db.outboxDao.getByClientId('c-dispute-1'))!;
      expect(op.cashPayload['reasonCode'], 'AmountMismatch');
      expect(op.cashPayload['receivedAmount'], 18000);
    });
  });

  group('applyPushedCashResource', () {
    test(
      'depense confirmee et caisses impactees remplacent les lignes locales',
      () async {
        final resource = {
          'expense': cashExpenseJson(id: 'srv-exp-1', status: 'Submitted'),
          'cashBoxes': [cashBoxJson(id: 'box-1', balance: 6500.00)],
        };

        await repository.applyPushedCashResource(resource);

        final expense = await db.cashExpensesDao.getById('srv-exp-1');
        expect(expense, isNotNull);
        final box = await db.cashBoxesDao.getById('box-1');
        expect(box!.balance, Decimal.parse('6500.00'));
      },
    );
  });
}
