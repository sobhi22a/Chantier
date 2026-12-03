import 'dart:async';

import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CashBoxesState extends Equatable {
  const CashBoxesState({this.boxes = const [], this.loaded = false});

  final List<CashBoxRow> boxes;
  final bool loaded;

  @override
  List<Object?> get props => [boxes, loaded];
}

/// « Mes caisses » (titulaire) : lue dans la base locale, jamais le reseau.
class CashBoxesCubit extends Cubit<CashBoxesState> {
  CashBoxesCubit({required CashRepository repository, required String userId})
    : super(const CashBoxesState()) {
    _subscription = repository.watchBoxes(userId).listen((boxes) {
      if (!isClosed) emit(CashBoxesState(boxes: boxes, loaded: true));
    });
  }

  late final StreamSubscription<List<CashBoxRow>> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
