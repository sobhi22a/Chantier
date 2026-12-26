import 'package:chantier_mobile/core/api/api_clients.dart';
import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/dio_client.dart';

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

  /// Chefs actifs a qui une caisse peut etre ouverte, avec leurs chantiers sans caisse ouverte
  /// (`CashBoxes.Manage`).
  Future<CashEligibleHoldersResponse> eligibleHolders();

  /// L'ouverture est-elle permise sur ce serveur (`openingEnabled` des reglages de caisse) ?
  Future<bool> openingEnabled();

  /// Ouvre une caisse avec sa premiere remise (a confirmer par le chef). [clientId] est cree a
  /// l'ouverture du formulaire : un renvoi ne cree rien de plus. La date de remise est celle du
  /// jour (le serveur la prend en heure d'Algerie quand elle est absente).
  Future<CashBoxDetailResponse> openBox({
    required String clientId,
    required String holderUserId,
    required String siteId,
    required double amount,
    required String paymentMode,
    double? lowBalanceThreshold,
    String? reference,
    String? note,
  });

  /// Alimente une caisse (`CashBoxes.Manage`) : le solde ne change qu'a la confirmation du chef.
  /// [clientId] est cree a l'ouverture du formulaire. [date] : jour de la remise, jamais futur.
  Future<CashTransferResult> fund(
    String boxId, {
    required String clientId,
    required double amount,
    required DateTime date,
    required String paymentMode,
    String? reference,
    String? note,
  });

  /// Constate une restitution quand le chef est absent (`CashBoxes.Manage`) ; [reasonNote] obligatoire.
  Future<CashTransferResult> observedReturn(
    String boxId, {
    required String clientId,
    required double amount,
    required DateTime date,
    required String paymentMode,
    required String reasonNote,
    String? reference,
  });

  /// Annule une alimentation non confirmee, avec une remarque.
  Future<void> cancelFunding(
    String boxId,
    String fundingId, {
    required String note,
  });

  /// Restitution du chef : la direction la confirme, la conteste ou (contestee) l'annule.
  Future<void> confirmReturn(String boxId, String returnId);

  Future<void> disputeReturn(
    String boxId,
    String returnId, {
    required String note,
  });

  Future<void> cancelReturn(
    String boxId,
    String returnId, {
    required String note,
  });

  /// Regle le seuil « solde bas » ; `null` le retire. 409 si la caisse a change (`version`).
  Future<CashBoxResponse> setThreshold(CashBoxResponse box, double? threshold);

  /// Cloture la caisse (solde nul, rien a confirmer ni a controler).
  Future<void> closeBox(String boxId);

  /// Avances donnees aux personnes avec l'argent des caisses, pour un mois `AAAA-MM`.
  Future<CashAdvancesResponse> advances({required String month, String? query});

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
  CashFollowRemoteSource(this._clients, this._http);

  final ApiClients _clients;
  final DioClient _http;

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
  Future<CashAdvancesResponse> advances({
    required String month,
    String? query,
  }) => ApiClients.guard(
    () => _clients.cashAdvances.cashAdvancesForCash(
      month: month,
      q: _blankToNull(query),
    ),
  );

  @override
  Future<CashBoxDetailResponse> box(String boxId) =>
      ApiClients.guard(() => _clients.cashBoxes.cashBoxesGet(boxId: boxId));

  @override
  Future<CashEligibleHoldersResponse> eligibleHolders() =>
      ApiClients.guard(() => _clients.cashBoxes.cashBoxesEligibleHolders());

  @override
  Future<bool> openingEnabled() async => (await ApiClients.guard(
    () => _clients.cashSettings.cashSettingsGet(),
  )).openingEnabled;

  @override
  Future<CashBoxDetailResponse> openBox({
    required String clientId,
    required String holderUserId,
    required String siteId,
    required double amount,
    required String paymentMode,
    double? lowBalanceThreshold,
    String? reference,
    String? note,
  }) => ApiClients.guard(
    () => _clients.cashBoxes.cashBoxesOpen(
      body: OpenCashBoxRequest(
        holderUserId: holderUserId,
        siteId: siteId,
        clientId: clientId,
        amount: amount,
        paymentMode: PaymentMode.fromJson(paymentMode),
        lowBalanceThreshold: lowBalanceThreshold,
        reference: _blankToNull(reference),
        note: _blankToNull(note),
      ),
    ),
  );

  /// `yyyy-MM-dd` : le serveur refuse une date avec heure (le client genere envoie un ISO complet).
  static String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<CashTransferResult> _postTransfer(
    String path,
    Map<String, Object?> body,
  ) async {
    final response = await _http.post<Map<String, dynamic>>(path, data: body);
    return CashTransferResult.fromJson(response.data!);
  }

  @override
  Future<CashTransferResult> fund(
    String boxId, {
    required String clientId,
    required double amount,
    required DateTime date,
    required String paymentMode,
    String? reference,
    String? note,
  }) => _postTransfer('/cash-boxes/$boxId/fundings', {
    'clientId': clientId,
    'amount': amount,
    'date': _dateOnly(date),
    'paymentMode': paymentMode,
    'reference': _blankToNull(reference),
    'note': _blankToNull(note),
  });

  @override
  Future<CashTransferResult> observedReturn(
    String boxId, {
    required String clientId,
    required double amount,
    required DateTime date,
    required String paymentMode,
    required String reasonNote,
    String? reference,
  }) => _postTransfer('/cash-boxes/$boxId/returns/observed', {
    'clientId': clientId,
    'amount': amount,
    'date': _dateOnly(date),
    'paymentMode': paymentMode,
    'reference': _blankToNull(reference),
    'reasonNote': reasonNote.trim(),
  });

  @override
  Future<void> cancelFunding(
    String boxId,
    String fundingId, {
    required String note,
  }) => ApiClients.guard(
    () => _clients.cashFundings.cashFundingsCancel(
      boxId: boxId,
      fundingId: fundingId,
      body: CancelCashFundingBody(reasonNote: note.trim()),
    ),
  );

  @override
  Future<void> confirmReturn(String boxId, String returnId) => ApiClients.guard(
    () => _clients.cashReturns.cashReturnsConfirm(
      boxId: boxId,
      returnId: returnId,
    ),
  );

  @override
  Future<void> disputeReturn(
    String boxId,
    String returnId, {
    required String note,
  }) => ApiClients.guard(
    () => _clients.cashReturns.cashReturnsDispute(
      boxId: boxId,
      returnId: returnId,
      body: CashReturnReasonBody(reasonNote: note.trim()),
    ),
  );

  @override
  Future<void> cancelReturn(
    String boxId,
    String returnId, {
    required String note,
  }) => ApiClients.guard(
    () => _clients.cashReturns.cashReturnsCancel(
      boxId: boxId,
      returnId: returnId,
      body: CashReturnReasonBody(reasonNote: note.trim()),
    ),
  );

  @override
  Future<CashBoxResponse> setThreshold(
    CashBoxResponse box,
    double? threshold,
  ) => ApiClients.guard(
    () => _clients.cashBoxes.cashBoxesSetThreshold(
      boxId: box.id,
      body: UpdateCashThresholdRequest(
        version: box.version,
        lowBalanceThreshold: threshold,
      ),
    ),
  );

  @override
  Future<void> closeBox(String boxId) =>
      ApiClients.guard(() => _clients.cashBoxes.cashBoxesClose(boxId: boxId));

  static String? _blankToNull(String? text) {
    final trimmed = text?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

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
