import '../../../core/constants/api_endpoints.dart';
import '../../../core/constants/storage_keys.dart';
import '../../../core/errors/exceptions.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/offline_queue_service.dart';
import '../../../core/storage/local_storage.dart';
import '../models/entry.dart';
import '../models/validation_result.dart';
import 'entry_exit_api.dart';

class EntryExitRepository {
  final EntryExitApi api;
  final OfflineQueueService offlineQueue;
  final ApiClient client;

  EntryExitRepository(this.api, this.offlineQueue, this.client);

  Future<ValidationResult> validatePlate(String placa) async {
    final cleanPlaca = placa.trim().toUpperCase();

    Future<dynamic> safeGet(String url) async {
      try {
        return await client.get(url).timeout(const Duration(seconds: 4));
      } catch (_) {
        return null;
      }
    }

    // 1 sola ronda paralela para máxima velocidad
    final responses = await Future.wait<dynamic>([
      api.validatePlate(cleanPlaca),
      safeGet(ApiEndpoints.vehicleByPlate(cleanPlaca)),
      safeGet(ApiEndpoints.denuncias),
      safeGet(ApiEndpoints.sanciones),
    ]);

    final json = responses[0] as Map<String, dynamic>;
    var result = ValidationResult.fromJson(json);

    final vehRes = responses[1];
    if (vehRes != null && vehRes.data is Map<String, dynamic>) {
      final v = vehRes.data as Map<String, dynamic>;
      result = result.copyWith(
        fotoUrl: result.fotoUrl ?? v['FotoUrl'] ?? v['Foto'],
        marca: result.marca ?? v['Marca'],
        color: result.color ?? v['Color'],
        tipoVehiculo: result.tipoVehiculo ?? v['TipoVehiculo'],
        nombreUsuario: result.nombreUsuario ?? v['Propietario'],
      );
    }

    // Fallback de foto en almacenamiento local si el backend aún no retorna FotoUrl
    if (result.fotoUrl == null || result.fotoUrl!.isEmpty) {
      final byPlate = await LocalStorage.instance
          .getString('local_vehicle_plate_$cleanPlaca');
      final byId = result.vehiculoId != null
          ? await LocalStorage.instance.getString(
              '${StorageKeys.localVehiclePhotos}_${result.vehiculoId}')
          : null;
      final localFoto = byPlate ?? byId;
      if (localFoto != null && localFoto.isNotEmpty) {
        result = result.copyWith(fotoUrl: localFoto);
      }
    }

    final denRes = responses[2];
    if (denRes != null && denRes.data is List) {
      final list = (denRes.data as List).cast<Map<String, dynamic>>();
      final activas = list.where((d) {
        final p = (d['Placa'] ?? '').toString().trim().toUpperCase();
        final est = (d['Estado'] ?? '').toString().trim().toUpperCase();
        return p == cleanPlaca && est != 'RESUELTA';
      }).toList();
      if (activas.isNotEmpty) {
        result = result.copyWith(
          denunciaActiva: true,
          denunciasCount: activas.length,
        );
      }
    }

    final sanRes = responses[3];
    if (sanRes != null && sanRes.data is List) {
      final list = (sanRes.data as List).cast<Map<String, dynamic>>();
      final activas = list.where((s) {
        final p = (s['Placa'] ?? '').toString().trim().toUpperCase();
        final uId = s['UsuarioID'];
        final est = (s['Estado'] ?? '').toString().trim().toUpperCase();
        final match = p == cleanPlaca ||
            (result.usuarioId != null && uId == result.usuarioId);
        return match && est == 'ACTIVA';
      }).toList();
      if (activas.isNotEmpty) {
        result = result.copyWith(sancionActiva: true);
      }
    }

    return result;
  }

  Future<Map<String, dynamic>> registerEntry({
    required String placa,
    required int areaId,
    required String conductor,
    required String licencia,
    required int numPersonas,
    required DateTime fechaHoraEntrada,
    required int registradoPor,
    int? visitanteId,
  }) async {
    final body = <String, dynamic>{
      'placa': placa,
      'areaId': areaId,
      'conductor': conductor,
      'licencia': licencia,
      'numPersonas': numPersonas,
      'horaEntrada': fechaHoraEntrada.toIso8601String(),
      'registradoPor': registradoPor,
      'visitanteId': visitanteId,
    };

    try {
      return await api.registerEntry(body);
    } on NetworkException {
      await offlineQueue.enqueue(
        type: 'ENTRY',
        puerta: 'Principal',
        payload: body,
      );
      return {
        'Resultado': 'AUTORIZADO',
        'IngresoID': 0,
        'offline': true,
        'Motivo': 'Guardado en modo offline para sincronizar',
      };
    }
  }

  Future<Map<String, dynamic>> registerExit(
    String placa, {
    DateTime? fechaHoraSalida,
  }) async {
    final cleanPlaca = placa.trim().toUpperCase();
    final exitTime = (fechaHoraSalida ?? DateTime.now()).toIso8601String();
    try {
      return await api.registerExit(cleanPlaca, puerta: exitTime);
    } on NetworkException {
      await offlineQueue.enqueue(
        type: 'EXIT',
        puerta: 'Principal',
        payload: {'placa': cleanPlaca, 'horaSalida': exitTime},
      );
      return {
        'ok': true,
        'offline': true,
        'Motivo': 'Salida guardada en modo offline',
      };
    }
  }

  Future<Map<String, dynamic>> registerVisitor({
    required String nombre,
    required String ci,
    required String licencia,
    required int numPersonas,
    required String motivo,
    required String oficinaVisita,
    required String placa,
    required int areaId,
    required DateTime fechaHoraEntrada,
    required int registradoPor,
    int? duracionHoras,
  }) async {
    final body = <String, dynamic>{
      'nombre': nombre,
      'ci': ci,
      'licencia': licencia,
      'numPersonas': numPersonas,
      'motivo': motivo,
      'oficinaVisita': oficinaVisita,
      'placa': placa,
      'areaId': areaId,
      'horaEntrada': fechaHoraEntrada.toIso8601String(),
      'registradoPor': registradoPor,
      if (duracionHoras != null) 'duracionHoras': duracionHoras,
    };
    try {
      return await api.registerVisitor(body);
    } on NetworkException {
      await offlineQueue.enqueue(
        type: 'VISITOR',
        puerta: 'Principal',
        payload: body,
      );
      return {
        'Resultado': 'AUTORIZADO',
        'VisitanteID': 0,
        'IngresoID': 0,
        'offline': true,
      };
    }
  }

  Future<List<Entry>> vehiclesInside() async {
    final list = await api.vehiclesInside();
    return list.map(Entry.fromJson).toList();
  }

  Future<void> reportIncident({
    required String placa,
    required String tipoIrregularidad,
    required String detalle,
    required int reportadoPor,
  }) async {
    final body = {
      'placa': placa.trim().toUpperCase(),
      'tipo': tipoIrregularidad,
      'detalle': detalle,
      'reportadoPor': reportadoPor,
    };
    try {
      await api.registerIncident(body);
    } catch (_) {
      await offlineQueue.enqueue(
        type: 'INCIDENT',
        puerta: 'Principal',
        payload: body,
      );
    }
  }

  Future<int> syncOfflineQueue() async {
    final pending = await offlineQueue.getPending();
    if (pending.isEmpty) return 0;
    int synced = 0;
    for (final op in pending) {
      try {
        switch (op.type) {
          case 'ENTRY':
            await api.registerEntry(op.payload);
            break;
          case 'EXIT':
            await api.registerExit(op.payload['placa']?.toString() ?? '');
            break;
          case 'VISITOR':
            await api.registerVisitor(op.payload);
            break;
          case 'INCIDENT':
            await api.registerIncident(op.payload);
            break;
        }
        await offlineQueue.removeById(op.id);
        synced++;
      } catch (_) {}
    }
    return synced;
  }
}
