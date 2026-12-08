import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/vehicles_repository.dart';
import 'vehicles_state.dart';

class VehiclesCubit extends Cubit<VehiclesState> {
  final VehiclesRepository repository;
  VehiclesCubit(this.repository) : super(VehiclesInitial());

  Future<void> loadAll() async {
    emit(VehiclesLoading());
    try {
      final list = await repository.getAll();
      emit(VehiclesLoaded(list));
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
    }
  }

  Future<void> loadByUser(int usuarioId) async {
    emit(VehiclesLoading());
    try {
      final list = await repository.byUser(usuarioId);
      emit(VehiclesLoaded(list));
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
    }
  }

  Future<void> searchByPlate(String placa) async {
    emit(VehiclesLoading());
    try {
      final v = await repository.byPlate(placa.trim().toUpperCase());
      if (v == null) {
        emit(VehicleNotFound(placa));
      } else {
        emit(VehicleFound(v));
      }
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
    }
  }

  Future<void> create({
    required String ci,
    required int tipoVehiculoId,
    required String placa,
    required String marca,
    required String modelo,
    required String color,
    String? fotoUrl,
  }) async {
    emit(VehiclesLoading());
    try {
      final id = await repository.create(
        ci: ci,
        tipoVehiculoId: tipoVehiculoId,
        placa: placa,
        marca: marca,
        modelo: modelo,
        color: color,
        fotoUrl: fotoUrl,
      );
      emit(VehicleCreated(id));
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
    }
  }

  Future<void> uploadPhoto({
    required int vehiculoId,
    required int usuarioId,
    required String fotoUrl,
    String? placa,
  }) async {
    try {
      await repository.uploadPhoto(vehiculoId, fotoUrl, placa: placa);
      await loadByUser(usuarioId);
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
    }
  }

  Future<void> toggleStatus(int vehiculoId, bool activo) async {
    try {
      await repository.toggleStatus(vehiculoId, activo);
      await loadAll();
    } catch (e) {
      emit(VehiclesError(_mapError(e)));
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
