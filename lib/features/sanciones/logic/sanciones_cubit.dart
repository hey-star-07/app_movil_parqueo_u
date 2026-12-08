import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/sanciones_repository.dart';
import 'sanciones_state.dart';

class SancionesCubit extends Cubit<SancionesState> {
  final SancionesRepository repository;
  SancionesCubit(this.repository) : super(SancionesInitial());

  Future<void> load({
    bool onlyMine = false,
    int? usuarioId,
    List<String> placas = const [],
  }) async {
    emit(SancionesLoading());
    try {
      final list = onlyMine
          ? await repository.getMine(usuarioId: usuarioId, placas: placas)
          : await repository.getAll();
      emit(SancionesLoaded(list));
    } catch (e) {
      emit(SancionesError(_mapError(e)));
    }
  }

  Future<bool> resolve({
    required int sancionId,
    required String resolucion,
    bool onlyMine = false,
    int? usuarioId,
  }) async {
    try {
      await repository.resolve(sancionId, resolucion);
      await load(onlyMine: onlyMine, usuarioId: usuarioId);
      return true;
    } catch (e) {
      emit(SancionesError(_mapError(e)));
      return false;
    }
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return msg.replaceFirst('Exception: ', '');
  }
}
