import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ZoneTeamState extends Equatable {
  const ZoneTeamState({
    this.areas = const {},
    this.workersByZone = const {},
    this.loading = true,
    this.error,
  });

  /// Surface (m²) par zone, lue en ligne : absente hors ligne.
  final Map<String, double> areas;
  final Map<String, List<ZoneWorkerResponse>> workersByZone;
  final bool loading;

  /// Derniere erreur de lecture (reseau, droit) : l'ecran garde les zones locales.
  final ApiException? error;

  @override
  List<Object?> get props => [areas, workersByZone, loading, error];
}

/// Ce que la fiche des zones tient du serveur en plus de la base locale : la surface de chaque
/// zone et les ouvriers qui y travaillent (comme la page web des zones). Lu en ligne ; hors
/// ligne les zones restent affichees et un bandeau l'explique.
class ZoneTeamCubit extends Cubit<ZoneTeamState> {
  ZoneTeamCubit({
    required TeamRemote remote,
    required this.siteId,
    required this.withWorkers,
  }) : _remote = remote,
       super(const ZoneTeamState()) {
    load();
  }

  final TeamRemote _remote;
  final String siteId;

  /// Faux sans la permission `Tasks.View` : pas de lecture des ouvriers.
  final bool withWorkers;

  Future<void> load() async {
    emit(ZoneTeamState(areas: state.areas, workersByZone: state.workersByZone));
    var areas = state.areas;
    var workers = state.workersByZone;
    ApiException? error;
    try {
      areas = await _remote.zoneAreas(siteId);
      if (withWorkers) {
        final items = await _remote.zoneWorkers(siteId);
        workers = {};
        for (final worker in items) {
          workers.putIfAbsent(worker.zoneId, () => []).add(worker);
        }
      }
    } on ApiException catch (caught) {
      error = caught;
    }
    if (isClosed) return;
    emit(
      ZoneTeamState(
        areas: areas,
        workersByZone: workers,
        loading: false,
        error: error,
      ),
    );
  }
}
