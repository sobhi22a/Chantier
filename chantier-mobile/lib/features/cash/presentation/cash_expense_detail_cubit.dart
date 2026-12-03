import 'dart:async';

import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CashExpenseDetailState extends Equatable {
  const CashExpenseDetailState({
    this.view,
    this.photos = const [],
    this.loaded = false,
  });

  /// `null` apres lecture : depense absente du telephone.
  final CashExpenseView? view;
  final List<CashPhotoRow> photos;
  final bool loaded;

  @override
  List<Object?> get props => [view, photos, loaded];
}

class CashExpenseDetailCubit extends Cubit<CashExpenseDetailState> {
  CashExpenseDetailCubit({
    required CashRepository repository,
    required String expenseId,
    required String userId,
  }) : super(const CashExpenseDetailState()) {
    _view = repository.watchExpense(expenseId, userId).listen((view) {
      if (!isClosed) {
        emit(
          CashExpenseDetailState(
            view: view,
            photos: state.photos,
            loaded: true,
          ),
        );
      }
    });
    _photos = repository.watchPhotos(expenseId).listen((photos) {
      if (!isClosed) {
        emit(
          CashExpenseDetailState(
            view: state.view,
            photos: photos,
            loaded: state.loaded,
          ),
        );
      }
    });
  }

  late final StreamSubscription<CashExpenseView?> _view;
  late final StreamSubscription<List<CashPhotoRow>> _photos;

  @override
  Future<void> close() async {
    await _view.cancel();
    await _photos.cancel();
    return super.close();
  }
}
