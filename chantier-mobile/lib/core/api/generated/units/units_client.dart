// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/items_response_of_unit_response.dart';
import '../models/unit_response.dart';
import '../models/update_unit_request.dart';

part 'units_client.g.dart';

@RestApi()
abstract class UnitsClient {
  factory UnitsClient(Dio dio, {String? baseUrl}) = _UnitsClient;

  /// Unités, dans l'ordre du contrat.
  ///
  /// [includeInactive] - Inclure les unités désactivées.
  @GET('/api/v1/units')
  Future<ItemsResponseOfUnitResponse> unitsList({
    @Query('includeInactive') bool? includeInactive = false,
  });

  /// Modifier les noms et symboles d'une unité. 422 `UNITE_EXISTANTE` si le nom est pris.
  @PUT('/api/v1/units/{unitId}')
  Future<UnitResponse> unitsUpdate({
    @Path('unitId') required String unitId,
    @Body() required UpdateUnitRequest body,
  });

  /// Réactiver une unité. Idempotent.
  @POST('/api/v1/units/{unitId}/activate')
  Future<UnitResponse> unitsActivate({@Path('unitId') required String unitId});

  /// Désactiver une unité : elle n'est plus proposée à la saisie, les quantités existantes la gardent. Idempotent.
  @POST('/api/v1/units/{unitId}/deactivate')
  Future<UnitResponse> unitsDeactivate({
    @Path('unitId') required String unitId,
  });
}
