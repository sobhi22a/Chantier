import 'dart:async';

import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/settings/data/units_remote.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Taches par page : le telephone n'en charge pas davantage a la fois.
const int tasksPageSize = 30;

/// Filtres de la liste des taches (comme le web : zone, ouvrier, statut).
class TaskFilters extends Equatable {
  const TaskFilters({this.zoneId, this.tierId, this.status});

  final String? zoneId;
  final String? tierId;
  final WorkTaskStatus? status;

  bool get isEmpty => zoneId == null && tierId == null && status == null;

  TaskFilters withZone(String? value) =>
      TaskFilters(zoneId: value, tierId: tierId, status: status);

  TaskFilters withWorker(String? value) =>
      TaskFilters(zoneId: zoneId, tierId: value, status: status);

  TaskFilters withStatus(WorkTaskStatus? value) =>
      TaskFilters(zoneId: zoneId, tierId: tierId, status: value);

  @override
  List<Object?> get props => [zoneId, tierId, status];
}

class TasksState extends Equatable {
  const TasksState({
    this.items = const [],
    this.totalCount = 0,
    this.filters = const TaskFilters(),
    this.workers = const [],
    this.loading = true,
    this.loadingMore = false,
    this.error,
  });

  final List<WorkTaskResponse> items;
  final int totalCount;
  final TaskFilters filters;

  /// Ouvriers du chantier : filtre par ouvrier et numero a appeler.
  final List<SiteTierResponse> workers;
  final bool loading;
  final bool loadingMore;

  /// Derniere erreur de lecture (reseau, droit) : la liste deja lue reste affichee.
  final ApiException? error;

  bool get hasMore => items.length < totalCount;

  @override
  List<Object?> get props => [
    items,
    totalCount,
    filters,
    workers,
    loading,
    loadingMore,
    error,
  ];
}

/// Taches du chantier, lues **en ligne** (comme la page web) : filtres, pages, actions.
class TasksCubit extends Cubit<TasksState> {
  TasksCubit({
    required TeamRemote remote,
    required this.siteId,
    required this.withWorkers,
    UnitsRemote? units,
  }) : _remote = remote,
       _units = units,
       super(const TasksState()) {
    load();
    unawaited(_refreshUnits());
  }

  final TeamRemote _remote;
  final UnitsRemote? _units;

  /// Noms et symboles des unites : un plus, jamais bloquant (hors ligne : liste memorisee).
  Future<void> _refreshUnits() async {
    try {
      await _units?.refreshNames();
    } on ApiException {
      // Les libelles deja memorises suffisent.
    }
  }

  final String siteId;

  /// Faux sans `SiteTiers.View` : pas de liste d'ouvriers (filtre par ouvrier masque).
  final bool withWorkers;

  var _generation = 0;

  Future<void> load({TaskFilters? filters}) async {
    final next = filters ?? state.filters;
    final generation = ++_generation;
    emit(
      TasksState(
        items: state.items,
        totalCount: state.totalCount,
        filters: next,
        workers: state.workers,
      ),
    );
    var workers = state.workers;
    try {
      if (withWorkers && workers.isEmpty) {
        try {
          workers = await _remote.siteWorkers(siteId);
        } on ApiException {
          // Le filtre par ouvrier est un plus : les taches s'affichent sans lui.
        }
      }
      final page = await _remote.tasks(
        siteId,
        pageSize: tasksPageSize,
        zoneId: next.zoneId,
        tierId: next.tierId,
        status: next.status,
      );
      if (isClosed || generation != _generation) return;
      emit(
        TasksState(
          items: page.items,
          totalCount: page.totalCount,
          filters: next,
          workers: workers,
          loading: false,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed || generation != _generation) return;
      emit(
        TasksState(
          items: state.items,
          totalCount: state.totalCount,
          filters: next,
          workers: workers,
          loading: false,
          error: error,
        ),
      );
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.loadingMore || !state.hasMore) return;
    final generation = _generation;
    final current = state;
    emit(
      TasksState(
        items: current.items,
        totalCount: current.totalCount,
        filters: current.filters,
        workers: current.workers,
        loading: false,
        loadingMore: true,
      ),
    );
    try {
      final next = current.items.length ~/ tasksPageSize + 1;
      final page = await _remote.tasks(
        siteId,
        page: next,
        pageSize: tasksPageSize,
        zoneId: current.filters.zoneId,
        tierId: current.filters.tierId,
        status: current.filters.status,
      );
      if (isClosed || generation != _generation) return;
      final known = {for (final task in current.items) task.id};
      emit(
        TasksState(
          items: [
            ...current.items,
            for (final task in page.items)
              if (!known.contains(task.id)) task,
          ],
          totalCount: page.totalCount,
          filters: current.filters,
          workers: current.workers,
          loading: false,
        ),
      );
    } on ApiException catch (error) {
      if (isClosed || generation != _generation) return;
      emit(
        TasksState(
          items: current.items,
          totalCount: current.totalCount,
          filters: current.filters,
          workers: current.workers,
          loading: false,
          error: error,
        ),
      );
    }
  }
}

class WorkReportState extends Equatable {
  const WorkReportState({
    this.month,
    this.report,
    this.loading = true,
    this.error,
  });

  /// `AAAA-MM` ; `null` : tout le chantier.
  final String? month;
  final WorkReportResponse? report;
  final bool loading;
  final ApiException? error;

  @override
  List<Object?> get props => [month, report, loading, error];
}

/// Travail realise par ouvrier (taches terminees ou receptionnees), pour un mois ou tout le
/// chantier. Les totaux viennent du serveur : le telephone n'additionne rien.
class WorkReportCubit extends Cubit<WorkReportState> {
  WorkReportCubit({required TeamRemote remote, required this.siteId})
    : _remote = remote,
      super(const WorkReportState()) {
    load();
  }

  final TeamRemote _remote;
  final String siteId;
  var _generation = 0;

  Future<void> load({String? month, bool keepMonth = true}) async {
    final target = keepMonth && month == null ? state.month : month;
    final generation = ++_generation;
    emit(WorkReportState(month: target, report: state.report));
    try {
      final report = await _remote.workReport(siteId, month: target);
      if (isClosed || generation != _generation) return;
      emit(WorkReportState(month: target, report: report, loading: false));
    } on ApiException catch (error) {
      if (isClosed || generation != _generation) return;
      emit(
        WorkReportState(
          month: target,
          report: state.report,
          loading: false,
          error: error,
        ),
      );
    }
  }

  /// Change de periode : un mois (`AAAA-MM`) ou `null` pour tout le chantier.
  Future<void> setMonth(String? month) => load(month: month, keepMonth: false);
}
