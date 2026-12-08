import '../models/user_detail.dart';
import 'users_api.dart';

class UsersRepository {
  final UsersApi api;
  UsersRepository(this.api);

  Future<List<UserDetail>> getAll() async {
    final list = await api.getAll();
    return list.map(UserDetail.fromJson).toList();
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
    final res = await api.create({
      'nombre': nombre,
      'apellido': apellido,
      'ci': ci,
      'correo': correo,
      if (password != null && password.isNotEmpty) 'password': password,
      'rolId': rolId,
      'listaBlancaId': listaBlancaId,
      'estadoId': estadoId,
      'tipoUsuarioId': tipoUsuarioId,
      if (cargo != null) 'cargo': cargo,
      if (areaCodigo != null) 'areaCodigo': areaCodigo,
      if (estadoRoseta != null) 'estadoRoseta': estadoRoseta,
      if (vigenciaInicio != null)
        'vigenciaInicio': vigenciaInicio.toIso8601String().split('T').first,
      if (vigenciaFin != null)
        'vigenciaFin': vigenciaFin.toIso8601String().split('T').first,
      if (licencia != null && licencia.isNotEmpty) 'licencia': licencia,
    });
    return res['UsuarioID'] ?? 0;
  }

  Future<void> toggleStatus(int id, bool activo) {
    return api.updateStatus(id, activo ? 1 : 2); // 1=ACTIVO, 2=INACTIVO
  }
}
