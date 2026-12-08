import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/entry_exit_repository.dart';
import 'exit_state.dart';

class ExitCubit extends Cubit<ExitState> {
  final EntryExitRepository repository;
  ExitCubit(this.repository) : super(ExitInitial());

  Future<void> registerExit(String placa, {DateTime? fechaHoraSalida}) async {
    emit(ExitLoading());
    try {
      await repository.registerExit(placa, fechaHoraSalida: fechaHoraSalida);
      emit(ExitRegistered(placa.trim().toUpperCase()));
    } catch (e) {
      emit(ExitError(_mapError(e)));
    }
  }

  void reset() => emit(ExitInitial());

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return msg.replaceFirst('Exception: ', '');
  }
}
