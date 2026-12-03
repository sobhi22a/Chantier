import 'dart:async';

import 'package:chantier_mobile/features/cash/data/cash_repository.dart';
import 'package:chantier_mobile/features/cash/domain/cash_transfer_overlay.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class CashTransferDetailState extends Equatable {
  const CashTransferDetailState({this.view, this.loaded = false});

  /// `null` apres lecture : remise absente du telephone.
  final CashTransferView? view;
  final bool loaded;

  @override
  List<Object?> get props => [view, loaded];
}

class CashTransferDetailCubit extends Cubit<CashTransferDetailState> {
  CashTransferDetailCubit({
    required CashRepository repository,
    required String transferId,
    required String userId,
  }) : super(const CashTransferDetailState()) {
    _subscription = repository.watchTransfer(transferId, userId).listen((
      view,
    ) {
      if (!isClosed) emit(CashTransferDetailState(view: view, loaded: true));
    });
  }

  late final StreamSubscription<CashTransferView?> _subscription;

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
