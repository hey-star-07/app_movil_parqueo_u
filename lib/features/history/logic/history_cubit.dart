import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/history_repository.dart';
import 'history_state.dart';

class HistoryCubit extends Cubit<HistoryState> {
  final HistoryRepository repository;
  HistoryCubit(this.repository) : super(HistoryInitial());

  Future<void> loadMine() async {
    emit(HistoryLoading());
    try {
      final list = await repository.myHistory();
      emit(HistoryLoaded(list));
    } catch (e) {
      emit(HistoryError(_mapError(e)));
    }
  }

  Future<void> loadByUser(int usuarioId) async {
    emit(HistoryLoading());
    try {
      final list = await repository.userHistory(usuarioId);
      emit(HistoryLoaded(list));
    } catch (e) {
      emit(HistoryError(_mapError(e)));
    }
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}