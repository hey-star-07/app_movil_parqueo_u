import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/users_repository.dart';
import 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final UsersRepository repository;
  UsersCubit(this.repository) : super(UsersInitial());

  Future<void> load() async {
    emit(UsersLoading());
    try {
      final users = await repository.getAll();
      emit(UsersLoaded(users));
    } catch (e) {
      emit(UsersError(_mapError(e)));
    }
  }

  Future<bool> create({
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
    try {
      final id = await repository.create(
        nombre: nombre,
        apellido: apellido,
        ci: ci,
        correo: correo,
        password: password,
        rolId: rolId,
        listaBlancaId: listaBlancaId,
        estadoId: estadoId,
        tipoUsuarioId: tipoUsuarioId,
        cargo: cargo,
        areaCodigo: areaCodigo,
        estadoRoseta: estadoRoseta,
        vigenciaInicio: vigenciaInicio,
        vigenciaFin: vigenciaFin,
        licencia: licencia,
      );
      emit(UserCreated(id));
      return true;
    } catch (e) {
      emit(UsersError(_mapError(e)));
      return false;
    }
  }

  Future<void> toggleStatus(int id, bool activo) async {
    try {
      await repository.toggleStatus(id, activo);
      await load();
    } catch (e) {
      emit(UsersError(_mapError(e)));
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
