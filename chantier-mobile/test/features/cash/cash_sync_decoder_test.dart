import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/features/cash/data/cash_sync_decoder.dart';
import 'package:chantier_mobile/features/sites/data/sync_decoder.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/api_json.dart';

SyncChange _change(String entity, Map<String, Object?> data, String version) =>
    SyncChange.fromJson(syncChangeJson(entity, data, version: version));

void main() {
  group('decodeChange : entites de la caisse (ADR 0023, 0025, 0026)', () {
    test('cashCategory : entite globale', () {
      final decoded = decodeChange(
        _change('cashCategory', cashCategoryJson(), '52000'),
      );

      expect(decoded, isA<CashCategoryChange>());
      final row = (decoded as CashCategoryChange).row;
      expect(row.nameFr, 'Matériaux');
      expect(row.nameAr, 'مواد');
      expect(row.version, 52000);
      expect(row.isActive, isTrue);
    });

    test('sitePerson : metiers francais et arabes reunis en texte affiche', () {
      final decoded = decodeChange(
        _change(
          'sitePerson',
          sitePersonJson(
            trades: [
              {'nameFr': 'Maçon', 'nameAr': 'بنّاء'},
              {'nameFr': 'Coffreur', 'nameAr': null},
            ],
          ),
          '52010',
        ),
      );

      expect(decoded, isA<SitePersonChange>());
      final row = (decoded as SitePersonChange).row;
      expect(row.fullName, 'Yacine T.');
      expect(row.tradeNamesFr, 'Maçon, Coffreur');
      expect(row.tradeNamesAr, 'بنّاء');
      expect(row.version, 52010);
    });

    test('sitePerson : aucun metier -> texte vide, arabe absent', () {
      final row =
          (decodeChange(
                    _change('sitePerson', sitePersonJson(trades: []), '1'),
                  )
                  as SitePersonChange)
              .row;

      expect(row.tradeNamesFr, '');
      expect(row.tradeNamesAr, isNull);
    });

    test('cashBox : forme complete (titulaire), tous les montants presents', () {
      final decoded = decodeChange(
        _change('cashBox', cashBoxJson(balance: 15000), '52100'),
      );

      expect(decoded, isA<CashBoxChange>());
      final row = (decoded as CashBoxChange).row;
      expect(row.status, 'Open');
      expect(row.balance, Decimal.parse('15000.00'));
      expect(row.available, Decimal.parse('15000.00'));
      expect(row.openedOn, '2026-11-01');
      expect(row.version, 52100);
    });

    test(
      'cashBox : forme reduite (direction), aucun montant (contrat §7)',
      () {
        final row =
            (decodeChange(_change('cashBox', cashBoxOverviewJson(), '52100'))
                    as CashBoxChange)
                .row;

        expect(row.status, 'Open');
        expect(row.balance, isNull);
        expect(row.available, isNull);
        expect(row.pendingFundingAmount, isNull);
        expect(row.openedOn, isNull);
        expect(row.marks, isEmpty);
        expect(row.clientId, isNull);
      },
    );

    test('cashTransfer : alimentation confirmee', () {
      final decoded = decodeChange(
        _change('cashTransfer', cashTransferJson(), '52050'),
      );

      expect(decoded, isA<CashTransferChange>());
      final row = (decoded as CashTransferChange).row;
      expect(row.kind, 'Funding');
      expect(row.amount, Decimal.parse('20000.00'));
      expect(row.date, DateTime.utc(2026, 11, 1));
      expect(row.status, 'Confirmed');
      expect(row.confirmedByName, 'Mourad B.');
      expect(row.isPending, isFalse);
    });

    test('cashTransfer : contestation (dispute) decodee', () {
      final row =
          (decodeChange(
                    _change(
                      'cashTransfer',
                      cashTransferJson(
                        status: 'Disputed',
                        confirmedAt: null,
                        confirmedByName: null,
                        dispute: {
                          'reasonCode': 'AmountMismatch',
                          'note': 'Reçu 18 000 et non 20 000',
                          'receivedAmount': 18000,
                          'byName': 'Mourad B.',
                          'at': '2026-11-02T08:00:00Z',
                        },
                      ),
                      '52051',
                    ),
                  )
                  as CashTransferChange)
              .row;

      expect(row.status, 'Disputed');
      expect(row.disputeReasonCode, 'AmountMismatch');
      expect(row.disputeReceivedAmount, Decimal.parse('18000.00'));
      expect(row.disputedByName, 'Mourad B.');
      expect(row.disputedAt, DateTime.utc(2026, 11, 2, 8));
    });

    test('cashExpense : approuvee, avec categorie et photos', () {
      final decoded = decodeChange(
        _change('cashExpense', cashExpenseJson(), '52200'),
      );

      expect(decoded, isA<CashExpenseChange>());
      final row = (decoded as CashExpenseChange).row;
      expect(row.number, 'DEC-001');
      expect(row.amount, Decimal.parse('3500.00'));
      expect(row.date, DateTime.utc(2026, 11, 10));
      expect(row.categoryNameFr, 'Matériaux');
      expect(row.status, 'Approved');
      expect(row.photoCount, 1);
      expect(row.isPending, isFalse);
    });

    test(
      'cashExpense : « mettre sur une autre caisse », reference decodee',
      () {
        final row =
            (decodeChange(
                      _change(
                        'cashExpense',
                        cashExpenseJson(
                          status: 'Cancelled',
                          movedTo: {
                            'expenseId': '0192a000-0000-7000-8000-000000000999',
                            'cashBoxId': '0192a000-0000-7000-8000-000000000888',
                            'siteCode': 'CH-ECO-UV19',
                            'number': 'DEC-002',
                          },
                        ),
                        '52201',
                      ),
                    )
                    as CashExpenseChange)
                .row;

        expect(row.movedToExpenseId, '0192a000-0000-7000-8000-000000000999');
        expect(row.movedToSiteCode, 'CH-ECO-UV19');
        expect(row.movedToNumber, 'DEC-002');
      },
    );

    test('cashExpense : rejetee, motif du controle decode', () {
      final row =
          (decodeChange(
                    _change(
                      'cashExpense',
                      cashExpenseJson(
                        status: 'Rejected',
                        review: {
                          'reasonCode': 'NoProof',
                          'note': 'Aucun justificatif joint',
                          'byName': 'Admin',
                          'at': '2026-11-11T08:00:00Z',
                        },
                      ),
                      '52202',
                    ),
                  )
                  as CashExpenseChange)
              .row;

      expect(row.status, 'Rejected');
      expect(row.reviewReasonCode, 'NoProof');
      expect(row.reviewedByName, 'Admin');
    });

    test('cashPhoto : justificatif recu', () {
      final decoded = decodeChange(
        _change('cashPhoto', cashPhotoJson(), '52210'),
      );

      expect(decoded, isA<CashPhotoChange>());
      final row = (decoded as CashPhotoChange).row;
      expect(row.expenseId, '0192a000-0000-7000-8000-000000000806');
      expect(row.contentStatus, 'Uploaded');
      expect(row.isPending, isFalse);
    });

    test('montant absent : SyncDecodeException (jamais 0 par defaut)', () {
      final broken = cashExpenseJson()..remove('amount');

      expect(
        () => decodeChange(_change('cashExpense', broken, '1')),
        throwsA(isA<SyncDecodeException>()),
      );
    });
  });

  test(
    'decodeCashExpenseResource / decodeCashTransferResource / decodeCashPhotoResource : '
    'meme forme que la ligne du pull',
    () {
      final expense = decodeCashExpenseResource(
        cashExpenseJson(clientId: 'c-1', version: '600'),
      );
      final transfer = decodeCashTransferResource(
        cashTransferJson(clientId: 'c-2', version: '601'),
      );
      final photo = decodeCashPhotoResource(
        cashPhotoJson(clientId: 'c-3', version: '602'),
      );
      final box = decodeCashBoxResource(
        cashBoxJson(clientId: 'c-4', version: '603'),
      );

      expect(expense.clientId, 'c-1');
      expect(expense.version, 600);
      expect(transfer.clientId, 'c-2');
      expect(transfer.version, 601);
      expect(photo.clientId, 'c-3');
      expect(photo.version, 602);
      expect(box.clientId, 'c-4');
      expect(box.version, 603);
    },
  );
}
