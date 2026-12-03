import 'dart:async';

import 'package:chantier_mobile/core/utils/stream_combine.dart';
import 'package:chantier_mobile/database/app_database.dart';
import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_expense_overlay.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CashBoxDetailState extends Equatable {
  const CashBoxDetailState({
    this.box,
    this.expenses = const [],
    this.transfers = const [],
    this.loaded = false,
  });

  /// `null` tant que non chargee, ou si la caisse a disparu du telephone.
  final CashBoxRow? box;
  final List<CashExpenseView> expenses;
  final List<CashTransferView> transfers;
  final bool loaded;

  @override
  List<Object?> get props => [box, expenses, transfers, loaded];
}

/// Detail d'une caisse : la caisse, ses depenses et ses remises, lus dans la base locale.
class CashBoxDetailCubit extends Cubit<CashBoxDetailState> {
  CashBoxDetailCubit({
    required CashRepository repository,
    required String cashBoxId,
    required String userId,
  }) : super(const CashBoxDetailState()) {
    _subscription =
        combineLatestAll<CashBoxDetailState>(
          [
            repository.watchBox(cashBoxId),
            repository.watchExpenses(cashBoxId, userId),
            repository.watchTransfers(cashBoxId, userId),
          ],
          (values) => CashBoxDetailState(
            box: values[0] as CashBoxRow?,
            expenses: values[1]! as List<CashExpenseView>,
            transfers: values[2]! as List<CashTransferView>,
            loaded: true,
          ),
        ).listen((state) {
          if (!isClosed) emit(state);
        });
  }

  late final StreamSubscription<CashBoxDetailState> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
