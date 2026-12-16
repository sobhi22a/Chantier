import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';

/// Suivi des caisses par la direction, **en ligne seulement** : vue par chef, fiche d'une caisse,
/// journal, depenses a controler. Les soldes ne sont jamais memorises sur le telephone (ADR 0026) ;
/// tout est calcule par le serveur. Toute methode leve une `ApiException` typee.
abstract interface class CashFollowRemote {
  /// Une ligne par chef avec ses caisses et les totaux generaux (`CashBoxes.View`).
  Future<CashHoldersResponse> holders({
    required bool includeClosed,
    required int page,
  });

  Future<CashBoxDetailResponse> box(String boxId);

  /// Journal de la caisse, les operations les plus recentes d'abord.
  Future<PagedResultOfCashLedgerLine> ledger(String boxId, {required int page});

  /// Depenses des autres au statut [status] (`Submitted`, `NeedsInfo`), les plus anciennes d'abord.
  Future<PagedResultOfCashExpenseResponse> toControl({
    required String status,
    required int page,
  });

  Future<CashExpenseDetailResponse> expense(String boxId, String expenseId);

  /// Motifs de rejet acceptes par le serveur (codes).
  Future<List<String>> rejectionReasons();

  Future<void> approve(CashExpenseDetailResponse expense);

  Future<void> reject(
    CashExpenseDetailResponse expense, {
    required String reasonCode,
    String? note,
  });

  Future<void> requestInfo(
    CashExpenseDetailResponse expense, {
    required String note,
  });

  Future<void> undoReview(
    CashExpenseDetailResponse expense, {
    required String note,
  });
}

class CashFollowRemoteSource implements CashFollowRemote {
  CashFollowRemoteSource(this._clients);

  final ApiClients _clients;

  static const int pageSize = 50;

  @override
  Future<CashHoldersResponse> holders({
    required bool includeClosed,
    required int page,
  }) => ApiClients.guard(
    () => _clients.cashHolders.cashHoldersList(
      includeClosed: includeClosed,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<CashBoxDetailResponse> box(String boxId) =>
      ApiClients.guard(() => _clients.cashBoxes.cashBoxesGet(boxId: boxId));

  @override
  Future<PagedResultOfCashLedgerLine> ledger(
    String boxId, {
    required int page,
  }) => ApiClients.guard(
    () => _clients.cashBoxes.cashBoxesLedger(
      boxId: boxId,
      page: page,
      pageSize: pageSize,
    ),
  );

  @override
  Future<PagedResultOfCashExpenseResponse> toControl({
    required String status,
    required int page,
  }) => ApiClients.guard(
    () => _clients.cashControl.cashControlList(
      status: status,
      page: page,
      pageSize: pageSize,
      sort: 'date',
    ),
  );

  @override
  Future<CashExpenseDetailResponse> expense(String boxId, String expenseId) =>
      ApiClients.guard(
        () => _clients.cashExpenses.cashExpensesGet(
          boxId: boxId,
          expenseId: expenseId,
        ),
      );

  @override
  Future<List<String>> rejectionReasons() async => (await ApiClients.guard(
    () => _clients.cashSettings.cashSettingsGet(),
  )).reasons.expenseRejection;

  @override
  Future<void> approve(CashExpenseDetailResponse expense) => ApiClients.guard(
    () => _clients.cashControl.cashControlApprove(
      boxId: expense.cashBoxId,
      expenseId: expense.id,
      body: ApproveCashExpenseBody(version: expense.version),
    ),
  );

  @override
  Future<void> reject(
    CashExpenseDetailResponse expense, {
    required String reasonCode,
    String? note,
  }) => ApiClients.guard(
    () => _clients.cashControl.cashControlReject(
      boxId: expense.cashBoxId,
      expenseId: expense.id,
      body: ReviewCashExpenseBody(
        version: expense.version,
        reasonCode: reasonCode,
        reasonNote: note,
      ),
    ),
  );

  @override
  Future<void> requestInfo(
    CashExpenseDetailResponse expense, {
    required String note,
  }) => ApiClients.guard(
    () => _clients.cashControl.cashControlRequestInfo(
      boxId: expense.cashBoxId,
      expenseId: expense.id,
      body: ReviewCashExpenseBody(version: expense.version, reasonNote: note),
    ),
  );

  @override
  Future<void> undoReview(
    CashExpenseDetailResponse expense, {
    required String note,
  }) => ApiClients.guard(
    () => _clients.cashControl.cashControlUndoReview(
      boxId: expense.cashBoxId,
      expenseId: expense.id,
      body: ReviewCashExpenseBody(version: expense.version, reasonNote: note),
    ),
  );
}
