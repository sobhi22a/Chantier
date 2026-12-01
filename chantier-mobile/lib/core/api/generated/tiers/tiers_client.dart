// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/create_tier_request.dart';
import '../models/paged_result_of_tier_response.dart';
import '../models/tier_response.dart';
import '../models/update_tier_request.dart';

part 'tiers_client.g.dart';

@RestApi()
abstract class TiersClient {
  factory TiersClient(Dio dio, {String? baseUrl}) = _TiersClient;

  /// Personnes, avec recherche, filtre par métier et pagination avec total.
  ///
  /// [q] - Recherche dans le nom.
  ///
  /// [tradeId] - Limiter aux personnes ayant ce métier.
  ///
  /// [isActive] - Limiter aux personnes actives (`true`) ou désactivées (`false`).
  ///
  /// [sort] - `name` (défaut), `-name`, `createdAt`, `-createdAt`.
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/tiers')
  Future<PagedResultOfTierResponse> tiersList({
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('q') String? q,
    @Query('tradeId') String? tradeId,
    @Query('isActive') bool? isActive,
    @Query('sort') String? sort,
  });

  /// Créer une personne avec ses métiers. 422 `METIER_INACTIF`.
  @POST('/api/v1/tiers')
  Future<TierResponse> tiersCreate({@Body() required CreateTierRequest body});

  /// Une personne.
  @GET('/api/v1/tiers/{tierId}')
  Future<TierResponse> tiersGet({@Path('tierId') required String tierId});

  /// Modifier une personne et ses métiers (liste complète).
  @PUT('/api/v1/tiers/{tierId}')
  Future<TierResponse> tiersUpdate({
    @Path('tierId') required String tierId,
    @Body() required UpdateTierRequest body,
  });

  /// Réactiver une personne. Idempotent.
  @POST('/api/v1/tiers/{tierId}/activate')
  Future<TierResponse> tiersActivate({@Path('tierId') required String tierId});

  /// Désactiver une personne : elle reste dans l'historique mais n'est plus affectable. Idempotent.
  @POST('/api/v1/tiers/{tierId}/deactivate')
  Future<TierResponse> tiersDeactivate({
    @Path('tierId') required String tierId,
  });
}
