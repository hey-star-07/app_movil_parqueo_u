import 'dart:convert';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';
import '../../../core/storage/local_storage.dart';
import '../models/user_detail.dart';
import 'users_api.dart';

class UsersRepository {
  final UsersApi api;
  final ApiClient client;
  UsersRepository(this.api, this.client);

  static const _extraCachePrefix = 'user_extra_';

  Future<List<UserDetail>> getAll() async {
    final list = await api.getAll();
    final result = <UserDetail>[];
    for (final json in list) {
      final base = UserDetail.fromJson(json);
      final rawExtra =
          await LocalStorage.instance.getString('$_extraCachePrefix${base.ci}');
      if (rawExtra != null && rawExtra.isNotEmpty) {
        try {
          final extra = jsonDecode(rawExtra) as Map<String, dynamic>;
          result.add(UserDetail(
            usuarioId: base.usuarioId,
            nombre: base.nombre,
            apellido: base.apellido,
            correo: base.correo,
            ci: base.ci,
            rol: base.rol,
            estado: base.estado,
            tipoUsuario: base.tipoUsuario ?? extra['cargo']?.toString(),
            licencia: base.licencia ?? extra['licencia']?.toString(),
            areaCodigo: base.areaCodigo ?? extra['areaCodigo']?.toString(),
            estadoRoseta:
                base.estadoRoseta ?? extra['estadoRoseta']?.toString(),
            vigenciaInicio: base.vigenciaInicio ??
                DateTime.tryParse(extra['vigenciaInicio']?.toString() ?? ''),
            vigenciaFin: base.vigenciaFin ??
                DateTime.tryParse(extra['vigenciaFin']?.toString() ?? ''),
            placa: base.placa,
          ));
          continue;
        } catch (_) {}
      }
      result.add(base);
    }
    return result;
  }

  Future<int> create({
    required String nombre,
    required String apellido,
    required String ci,
    required String correo,
    String? password,
    required int rolId,
    required int listaBlancaId,
    required int estadoId,
    int? tipoUsuarioId,
    String? cargo,
    String? areaCodigo,
    String? estadoRoseta,
    DateTime? vigenciaInicio,
    DateTime? vigenciaFin,
    String? licencia,
  }) async {
    final cleanCi = ci.trim();
    final cleanCorreo = correo.trim().toLowerCase();

    // Asegurar primero que exista en Lista de Usuarios Autorizados si el backend exige ListaBlancaID válido
    int effectiveListaBlancaId = listaBlancaId;
    try {
      final wlRes = await client.post(ApiEndpoints.whitelist, data: {
        'correo': cleanCorreo,
        'rolId': rolId,
        if (tipoUsuarioId != null) 'tipoUsuarioId': tipoUsuarioId,
      });
      if (wlRes.data is Map && wlRes.data['ListaBlancaID'] != null) {
        effectiveListaBlancaId = wlRes.data['ListaBlancaID'] as int;
      }
    } catch (_) {}

    final vigIniStr = vigenciaInicio?.toIso8601String().split('T').first;
    final vigFinStr = vigenciaFin?.toIso8601String().split('T').first;

    final res = await api.create({
      'nombre': nombre.trim(),
      'apellido': apellido.trim(),
      'ci': cleanCi,
      'correo': cleanCorreo,
      if (password != null && password.isNotEmpty) 'password': password,
      'rolId': rolId,
      'listaBlancaId': effectiveListaBlancaId,
      'estadoId': estadoId,
      'tipoUsuarioId': tipoUsuarioId,
      if (cargo != null) 'cargo': cargo,
      if (areaCodigo != null) 'areaCodigo': areaCodigo,
      if (estadoRoseta != null) 'estadoRoseta': estadoRoseta,
      if (vigIniStr != null) 'vigenciaInicio': vigIniStr,
      if (vigFinStr != null) 'vigenciaFin': vigFinStr,
      if (licencia != null && licencia.isNotEmpty) 'licencia': licencia.trim(),
    });

    final usuarioId = res['UsuarioID'] ?? res['usuarioId'] ?? 0;

    // Guardar caché local de respaldo para mostrar siempre en el modal informativo
    await LocalStorage.instance.setString(
      '$_extraCachePrefix$cleanCi',
      jsonEncode({
        'cargo': cargo,
        'areaCodigo': areaCodigo,
        'estadoRoseta': estadoRoseta,
        'vigenciaInicio': vigIniStr,
        'vigenciaFin': vigFinStr,
        'licencia': licencia?.trim(),
      }),
    );

    return usuarioId is int ? usuarioId : int.tryParse('$usuarioId') ?? 0;
  }

  Future<void> toggleStatus(int id, bool activo) {
    return api.updateStatus(id, activo ? 1 : 2); // 1=ACTIVO, 2=INACTIVO
  }
}
