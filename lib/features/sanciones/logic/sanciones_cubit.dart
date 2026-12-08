import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/sanciones_repository.dart';
import 'sanciones_state.dart';

class SancionesCubit extends Cubit<SancionesState> {
  final SancionesRepository repository;
  SancionesCubit(this.repository) : super(SancionesInitial());

  Future<void> loadMine() async {
    emit(SancionesLoading());
    try {
      final list = await repository.getMine();
      emit(SancionesLoaded(list));
    } catch (e) {
      emit(SancionesError(_mapError(e)));
    }
  }

  Future<void> loadAll() async {
    emit(SancionesLoading());
    try {
      final list = await repository.getAll();
      emit(SancionesLoaded(list));
    } catch (e) {
      emit(SancionesError(_mapError(e)));
    }
  }

  Future<void> resolve(int id, {String? observacion}) async {
    try {
      await repository.resolve(id, observacion: observacion);
      emit(SancionResolved(id));
    } catch (e) {
      emit(SancionesError(_mapError(e)));
    }
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    if (msg.contains('403')) return 'No autorizado para este recurso';
    return 'Error: $msg';
  }
}