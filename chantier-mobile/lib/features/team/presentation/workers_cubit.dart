import 'package:chantier_mobile/core/api/generated/export.dart';
import 'package:chantier_mobile/core/network/api_exception.dart';
import 'package:chantier_mobile/features/team/data/team_remote.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class WorkersState extends Equatable {
  const WorkersState({
    this.siteWorkers = const [],
    this.directory = const [],
    this.trades = const [],
    this.loading = true,
    this.error,
  });

  /// Ouvriers deja affectes au chantier.
  final List<SiteTierResponse> siteWorkers;

  /// Ouvriers actifs de l'annuaire, **hors** ceux du chantier : ceux que l'on peut recruter.
  final List<TierResponse> directory;
  final List<TradeResponse> trades;
  final bool loading;
  final ApiException? error;

  @override
  List<Object?> get props => [siteWorkers, directory, trades, loading, error];
}

/// Ouvriers du chantier et ouvriers a recruter (annuaire), lus en ligne.
class WorkersCubit extends Cubit<WorkersState> {
  WorkersCubit({
    required TeamRemote remote,
    required this.siteId,
    required this.canBrowseDirectory,
  }) : _remote = remote,
       super(const WorkersState()) {
    load();
  }

  final TeamRemote _remote;
  final String siteId;

  /// Permission `Tiers.View` : sans elle, pas d'annuaire (seulement les ouvriers du chantier).
  final bool canBrowseDirectory;
  String _query = '';

  Future<void> load() async {
    emit(
      WorkersState(
        siteWorkers: state.siteWorkers,
        directory: state.directory,
        trades: state.trades,
      ),
    );
    var siteWorkers = state.siteWorkers;
    var directory = state.directory;
    var trades = state.trades;
    ApiException? error;
    try {
      siteWorkers = await _remote.siteWorkers(siteId);
      final onSite = {for (final worker in siteWorkers) worker.tierId};
      if (canBrowseDirectory) {
        directory = (await _remote.directory(
          query: _query,
        )).where((tier) => !onSite.contains(tier.id)).toList();
        trades = await _remote.trades();
      }
    } on ApiException catch (caught) {
      error = caught;
    }
    if (isClosed) return;
    emit(
      WorkersState(
        siteWorkers: siteWorkers,
        directory: directory,
        trades: trades,
        loading: false,
        error: error,
      ),
    );
  }

  /// Recherche dans l'annuaire (cote serveur : la liste peut etre longue).
  Future<void> search(String query) {
    _query = query;
    return load();
  }
}
