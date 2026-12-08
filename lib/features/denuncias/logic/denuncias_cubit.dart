import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/denuncias_repository.dart';
import 'denuncias_state.dart';

class DenunciasCubit extends Cubit<DenunciasState> {
  final DenunciasRepository repository;
  DenunciasCubit(this.repository) : super(DenunciasInitial());

  /// USER: carga solo sus denuncias.
  Future<void> loadMine() async {
    emit(DenunciasLoading());
    try {
      final list = await repository.getMine();
      emit(DenunciasLoaded(list));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
    }
  }

  /// ADMIN/Seguridad: carga todas.
  Future<void> loadAll() async {
    emit(DenunciasLoading());
    try {
      final list = await repository.getAll();
      emit(DenunciasLoaded(list));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
    }
  }

  Future<void> loadTipos() async {
    try {
      final list = await repository.getTipos();
      emit(TiposInfraccionLoaded(list));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
    }
  }

  Future<void> create({
    required int tipoInfraccionId,
    required String descripcion,
    int? vehiculoId,
    double? latitud,
    double? longitud,
    bool esTransferencia = false,
  }) async {
    emit(DenunciasLoading());
    try {
      final id = await repository.create(
        tipoInfraccionId: tipoInfraccionId,
        descripcion: descripcion,
        vehiculoId: vehiculoId,
        latitud: latitud,
        longitud: longitud,
        esTransferencia: esTransferencia,
      );
      emit(DenunciaCreated(id));
    } catch (e) {
      emit(DenunciasError(_mapError(e)));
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