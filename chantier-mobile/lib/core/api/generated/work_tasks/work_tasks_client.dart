// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/cancel_task_body.dart';
import '../models/complete_task_body.dart';
import '../models/create_work_tasks_request.dart';
import '../models/items_response_of_work_task_response.dart';
import '../models/items_response_of_zone_worker_response.dart';
import '../models/paged_result_of_work_task_response.dart';
import '../models/task_progress_body.dart';
import '../models/update_work_task_request.dart';
import '../models/work_report_response.dart';
import '../models/work_task_response.dart';
import '../models/work_task_status.dart';

part 'work_tasks_client.g.dart';

@RestApi()
abstract class WorkTasksClient {
  factory WorkTasksClient(Dio dio, {String? baseUrl}) = _WorkTasksClient;

  /// Tâches, les plus récentes d'abord.
  ///
  /// [siteId] - Chantier.
  ///
  /// [zoneId] - Limiter à une zone.
  ///
  /// [tierId] - Limiter à une personne.
  ///
  /// [taskStatus] - Limiter à un statut.
  ///
  /// [month] - Limiter aux tâches terminées dans un mois (`AAAA-MM`).
  ///
  /// [page] - Numéro de page, à partir de 1.
  ///
  /// [pageSize] - Taille de page (1 à 200).
  @GET('/api/v1/sites/{siteId}/tasks')
  Future<PagedResultOfWorkTaskResponse> workTasksList({
    @Path('siteId') required String siteId,
    @Query('page') int? page = 1,
    @Query('pageSize') int? pageSize = 50,
    @Query('zoneId') String? zoneId,
    @Query('tierId') String? tierId,
    @Query('taskStatus') WorkTaskStatus? taskStatus,
    @Query('month') String? month,
  });

  /// Créer une tâche par zone. Renvoyer les mêmes `clientId` rend les mêmes tâches. Une personne pas encore affectée au chantier.
  /// l'est d'office (droit `SiteTiers.Update`), sinon 422 `OUVRIER_NON_AFFECTE`.
  @POST('/api/v1/sites/{siteId}/tasks')
  Future<ItemsResponseOfWorkTaskResponse> workTasksCreate({
    @Path('siteId') required String siteId,
    @Body() required CreateWorkTasksRequest body,
  });

  /// Modifier une tâche. 422 `TACHE_VERROUILLEE`.
  @PUT('/api/v1/sites/{siteId}/tasks/{taskId}')
  Future<WorkTaskResponse> workTasksUpdate({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
    @Body() required UpdateWorkTaskRequest body,
  });

  /// Réceptionner une tâche terminée (conducteur de travaux).
  @POST('/api/v1/sites/{siteId}/tasks/{taskId}/accept')
  Future<WorkTaskResponse> workTasksAccept({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
  });

  /// Annuler une tâche (motif obligatoire) : elle reste visible et ne compte plus.
  @POST('/api/v1/sites/{siteId}/tasks/{taskId}/cancel')
  Future<WorkTaskResponse> workTasksCancel({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
    @Body() required CancelTaskBody body,
  });

  /// Terminer une tâche : elle compte alors dans le travail réalisé.
  @POST('/api/v1/sites/{siteId}/tasks/{taskId}/complete')
  Future<WorkTaskResponse> workTasksComplete({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
    @Body() required CompleteTaskBody body,
  });

  /// Saisir l'avancement en %. Au-dessus de 0 la tâche est en cours ; 100 la termine à la date du jour.
  @POST('/api/v1/sites/{siteId}/tasks/{taskId}/progress')
  Future<WorkTaskResponse> workTasksProgress({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
    @Body() required TaskProgressBody body,
  });

  /// Démarrer une tâche à venir.
  @POST('/api/v1/sites/{siteId}/tasks/{taskId}/start')
  Future<WorkTaskResponse> workTasksStart({
    @Path('siteId') required String siteId,
    @Path('taskId') required String taskId,
  });

  /// Travail réalisé par personne, pour un mois ou pour tout le chantier.
  ///
  /// [siteId] - Chantier.
  ///
  /// [month] - Mois (`AAAA-MM`) ; absent : tout le chantier.
  @GET('/api/v1/sites/{siteId}/work-report')
  Future<WorkReportResponse> workTasksReport({
    @Path('siteId') required String siteId,
    @Query('month') String? month,
  });

  /// Qui travaille sur chaque zone (tâches non annulées).
  @GET('/api/v1/sites/{siteId}/zone-workers')
  Future<ItemsResponseOfZoneWorkerResponse> workTasksZoneWorkers({
    @Path('siteId') required String siteId,
  });
}
