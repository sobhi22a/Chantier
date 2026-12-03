// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cash_box_detail_response.dart';
import '../models/cash_box_response.dart';
import '../models/cash_eligible_holders_response.dart';
import '../models/cash_filters_response.dart';
import '../models/cash_ledger_kind.dart';
import '../models/cash_mine_response.dart';
import '../models/open_cash_box_request.dart';
import '../models/paged_result_of_cash_ledger_line.dart';
import '../models/update_cash_threshold_request.dart';

part 'cash_boxes_client.g.dart';

@RestApi()
abstract class CashBoxesClient {
  factory CashBoxesClient(Dio dio, {String? baseUrl}) = _CashBoxesClient;

  /// Ouvrir une caisse avec sa première alimentation (à confirmer, solde 0,00). Numéros `CAI-nnn` et `ALM-nnn` du chantier. 403 `INTERDIT`.
  /// si l'ouverture est fermée sur ce serveur (`openingEnabled` de `GET /settings/cash`). 422 `CAISSE_DEJA_OUVERTE`,.
  /// `CHEF_NON_AFFECTE`, `CHANTIER_ARCHIVE`. Un même `clientId` renvoyé donne 200 et la même caisse.
  @POST('/api/v1/cash-boxes')
  Future<CashBoxDetailResponse> cashBoxesOpen({
    @Body() required OpenCashBoxRequest body,
  });

  /// Chefs de chantier actifs à qui une caisse peut être ouverte, avec leurs chantiers sans caisse ouverte.
  @GET('/api/v1/cash-boxes/eligible-holders')
  Future<CashEligibleHoldersResponse> cashBoxesEligibleHolders();

  /// Chefs et chantiers des caisses visibles, pour les filtres. Demande `CashBoxes.ViewAll` ou `CashExpenses.Control`.
  @GET('/api/v1/cash-boxes/filters')
  Future<CashFiltersResponse> cashBoxesFilters();

  /// Mes caisses (celles dont je suis titulaire sur un chantier affecté) et le total des caisses ouvertes.
  ///
  /// [includeClosed] - Ajouter les caisses clôturées.
  @GET('/api/v1/cash-boxes/mine')
  Future<CashMineResponse> cashBoxesMine({
    @Query('includeClosed') bool? includeClosed = false,
  });

  /// Fiche d'une caisse : soldes, marques, remises à confirmer ou contestées, dépenses à compléter et rejetées.
  @GET('/api/v1/cash-boxes/{boxId}')
  Future<CashBoxDetailResponse> cashBoxesGet({
    @Path('boxId') required String boxId,
  });

  /// Clôturer une caisse (direction) : solde nul, aucune remise à confirmer ou contestée, aucune dépense à contrôler ; elle passe en lecture seule.
  /// 422 `CLOTURE_IMPOSSIBLE` avec `errors` (`balance`, `pendingTransfers`, `expensesToControl`). Déjà clôturée : 200 sans effet.
  @POST('/api/v1/cash-boxes/{boxId}/close')
  Future<CashBoxResponse> cashBoxesClose({
    @Path('boxId') required String boxId,
  });

  /// Journal d'une caisse, les lignes les plus récentes d'abord (date d'opération puis ordre d'arrivée). Le solde après chaque ligne est calculé sur le.
  /// journal complet, avant les filtres.
  ///
  /// [boxId] - Caisse.
  ///
  /// [month] - Mois (`AAAA-MM`).
  ///
  /// [from] - Date d'opération à partir de (incluse).
  ///
  /// [to] - Date d'opération jusqu'à (incluse).
  ///
  /// [kind] - `Funding`, `Return` ou `Expense`.
  ///
  /// [categoryId] - Dépenses d'une catégorie.
  ///
  /// [status] - Statut d'un transfert ou d'une dépense (`Submitted`, `Confirmed`, `Cancelled`...).
  ///
  /// [noProof] - `true` : seulement les dépenses sans reçu (motif et aucune photo reçue).
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/cash-boxes/{boxId}/ledger')
  Future<PagedResultOfCashLedgerLine> cashBoxesLedger({
    @Path('boxId') required String boxId,
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('month') String? month,
    @Query('from') DateTime? from,
    @Query('to') DateTime? to,
    @Query('kind') CashLedgerKind? kind,
    @Query('categoryId') String? categoryId,
    @Query('status') String? status,
    @Query('noProof') bool? noProof,
  });

  /// Régler ou retirer le seuil « solde bas ». 409 `CONFLIT_VERSION` si la caisse a changé ; 422 `CAISSE_CLOTUREE`.
  @PUT('/api/v1/cash-boxes/{boxId}/threshold')
  Future<CashBoxResponse> cashBoxesSetThreshold({
    @Path('boxId') required String boxId,
    @Body() required UpdateCashThresholdRequest body,
  });
}
