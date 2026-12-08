import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/rosetas_repository.dart';
import 'rosetas_state.dart';

class RosetasCubit extends Cubit<RosetasState> {
  final RosetasRepository repository;
  RosetasCubit(this.repository) : super(RosetasInitial());

  Future<void> loadMine() async {
    emit(RosetasLoading());
    try {
      final list = await repository.getMine();
      emit(RosetasLoaded(list));
    } catch (e) {
      emit(RosetasError(_mapError(e)));
    }
  }

  Future<void> validateByPlate(String placa) async {
    emit(RosetasLoading());
    try {
      final v = await repository.validateByPlate(placa);
      emit(RosetaValidated(v));
    } catch (e) {
      emit(RosetasError(_mapError(e)));
    }
  }

  void reset() => emit(RosetasInitial());

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}