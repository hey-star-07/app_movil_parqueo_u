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
    final list = await api.getAll();
    return list.map(Vehicle.fromJson).toList();
  }

  Future<List<Vehicle>> byUser(int usuarioId) async {
    final list = await api.byUser(usuarioId);
    final vehicles = list.map(Vehicle.fromJson).toList();
    final result = <Vehicle>[];
    for (final v in vehicles) {
      if (v.fotoUrl == null || v.fotoUrl!.isEmpty) {
        final localPhoto = await LocalStorage.instance
            .getString('${StorageKeys.localVehiclePhotos}_${v.vehiculoId}');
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
    int? usuarioId;
    try {
      final usersRes = await client.get(ApiEndpoints.users);
      if (usersRes.data is List) {
        for (final item in (usersRes.data as List)) {
          if (item is Map && (item['CI']?.toString().trim() ?? '') == ci.trim()) {
            usuarioId = item['UsuarioID'] as int?;
            break;
          }
        }
      }
    } catch (_) {}

    final res = await api.create({
      'ci': ci.trim(),
      if (usuarioId != null) 'usuarioId': usuarioId,
      'tipoVehiculoId': tipoVehiculoId,
      'placa': placa.trim().toUpperCase(),
      'marca': marca.trim(),
      'modelo': modelo.trim(),
      'color': color.trim(),
      if (fotoUrl != null) 'fotoUrl': fotoUrl,
    });
    return res['VehiculoID'] ?? 0;
  }

  Future<void> uploadPhoto(int vehiculoId, String fotoUrl) async {
    await LocalStorage.instance
        .setString('${StorageKeys.localVehiclePhotos}_$vehiculoId', fotoUrl);
    try {
      await api.updatePhoto(vehiculoId, fotoUrl);
    } catch (_) {}
  }

  Future<void> toggleStatus(int vehiculoId, bool activo) =>
      api.toggleStatus(vehiculoId, activo);
}
