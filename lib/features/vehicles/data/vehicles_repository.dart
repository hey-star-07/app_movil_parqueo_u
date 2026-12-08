import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/local_storage.dart';
import '../models/vehicle.dart';
import 'vehicles_api.dart';

class VehiclesRepository {
  final VehiclesApi api;
  final ApiClient client;
  VehiclesRepository(this.api, this.client);

  Future<List<Vehicle>> getAll() async {
    try {
      final list = await api.getAll();
      return list.map(Vehicle.fromJson).toList();
    } catch (_) {
      // Fallback si GET /vehicles aún no existe en backend: agregar vehículos por usuario
      final usersRes = await client.get(ApiEndpoints.users);
      if (usersRes.data is! List) return [];
      final users = (usersRes.data as List).cast<Map<String, dynamic>>();
      final futures = users.map((u) async {
        final id = u['UsuarioID'];
        if (id is! int) return <Vehicle>[];
        try {
          return await byUser(id);
        } catch (_) {
          return <Vehicle>[];
        }
      });
      final nested = await Future.wait(futures);
      return nested.expand((e) => e).toList();
    }
  }

  Future<List<Vehicle>> byUser(int usuarioId) async {
    final list = await api.byUser(usuarioId);
    final vehicles = list.map(Vehicle.fromJson).toList();
    final result = <Vehicle>[];
    for (final v in vehicles) {
      if (v.fotoUrl == null || v.fotoUrl!.isEmpty) {
        final localPhoto = await LocalStorage.instance
                .getString('${StorageKeys.localVehiclePhotos}_${v.vehiculoId}') ??
            await LocalStorage.instance
                .getString('local_vehicle_plate_${v.placa.toUpperCase()}');
        if (localPhoto != null && localPhoto.isNotEmpty) {
          result.add(Vehicle(
            vehiculoId: v.vehiculoId,
            usuarioId: v.usuarioId,
            tipoVehiculoId: v.tipoVehiculoId,
            tipoVehiculoNombre: v.tipoVehiculoNombre,
            placa: v.placa,
            marca: v.marca,
            modelo: v.modelo,
            color: v.color,
            activo: v.activo,
            propietario: v.propietario,
            fotoUrl: localPhoto,
            areaCodigo: v.areaCodigo,
            rosetaCodigo: v.rosetaCodigo,
            rosetaEstado: v.rosetaEstado,
          ));
          continue;
        }
      }
      result.add(v);
    }
    return result;
  }

  Future<Vehicle?> byPlate(String placa) async {
    try {
      final json = await api.byPlate(placa);
      return Vehicle.fromJson(json);
    } catch (_) {
      return null;
    }
  }

  Future<int> create({
    required String ci,
    required int tipoVehiculoId,
    required String placa,
    required String marca,
    required String modelo,
    required String color,
    String? fotoUrl,
  }) async {
    final cleanCi = ci.trim();
    int? usuarioId;
    final usersRes = await client.get(ApiEndpoints.users);
    if (usersRes.data is List) {
      for (final item in (usersRes.data as List)) {
        if (item is Map &&
            (item['CI'] ?? item['ci'] ?? '').toString().trim() == cleanCi) {
          usuarioId = item['UsuarioID'] as int?;
          break;
        }
      }
    }

    if (usuarioId == null) {
      throw Exception('No existe ningún usuario registrado con el CI $cleanCi');
    }

    final res = await api.create({
      'ci': cleanCi,
      'usuarioId': usuarioId,
      'tipoVehiculoId': tipoVehiculoId,
      'placa': placa.trim().toUpperCase(),
      'marca': marca.trim(),
      'modelo': modelo.trim(),
      'color': color.trim(),
      if (fotoUrl != null) 'fotoUrl': fotoUrl,
    });
    return res['VehiculoID'] ?? 0;
  }

  Future<void> uploadPhoto(
    int vehiculoId,
    String fotoUrl, {
    String? placa,
  }) async {
    await LocalStorage.instance
        .setString('${StorageKeys.localVehiclePhotos}_$vehiculoId', fotoUrl);
    if (placa != null && placa.isNotEmpty) {
      await LocalStorage.instance
          .setString('local_vehicle_plate_${placa.toUpperCase()}', fotoUrl);
    }
    try {
      await api.updatePhoto(vehiculoId, fotoUrl);
    } catch (_) {
      // Mantiene respaldo local en dispositivo si el backend aún no expone el endpoint
    }
  }

  Future<void> toggleStatus(int vehiculoId, bool activo) =>
      api.toggleStatus(vehiculoId, activo);
}
