import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/auth_repository.dart';
import '../models/user.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository repository;
  bool _sessionChecked = false;

  AuthCubit(this.repository) : super(AuthInitial());

  Future<void> checkSession({bool force = false}) async {
    if (_sessionChecked && !force) return;
    _sessionChecked = true;
    emit(AuthLoading());
    try {
      final session = await repository.getStoredSession();
      if (session == null) {
        emit(AuthUnauthenticated());
        return;
      }

      // Sincronizar validez de la cuenta con el servidor si hay conexión
      try {
        final freshUser = await repository.refreshMe();
        if (freshUser.estado.toUpperCase() != 'ACTIVO') {
          await repository.logout();
          emit(AuthUnauthenticated());
          return;
        }
        emit(AuthAuthenticated(freshUser, session.$2));
      } catch (e) {
        final msg = e.toString();
        if (msg.contains('401') || msg.contains('403')) {
          await repository.logout();
          emit(AuthUnauthenticated());
        } else {
          emit(AuthAuthenticated(session.$1, session.$2));
        }
      }
    } catch (_) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> login({
    required String correo,
    String? password,
    String? ci,
  }) async {
    emit(AuthLoading());
    try {
      final (user, token) = await repository.login(
        correo: correo,
        password: password,
        ci: ci,
      );
      if (user.estado.toUpperCase() != 'ACTIVO') {
        await repository.logout();
        emit(const AuthError('Tu cuenta se encuentra deshabilitada'));
        return;
      }
      emit(AuthAuthenticated(user, token));
    } catch (e) {
      emit(AuthError(_mapError(e)));
    }
  }

  Future<void> logout() async {
    await repository.logout();
    _sessionChecked = false;
    emit(AuthUnauthenticated());
  }

  User? get currentUser {
    final s = state;
    return s is AuthAuthenticated ? s.user : null;
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') ||
        msg.contains('Connection refused') ||
        msg.contains('Failed host lookup')) {
      return 'No se pudo conectar al servidor. Verifica que el backend esté corriendo.';
    }
    if (msg.contains('Timeout') || msg.contains('timeout')) {
      return 'El servidor tardó demasiado en responder.';
    }
    if (msg.contains('401')) return 'Credenciales inválidas';
    if (msg.contains('403')) return 'Usuario inactivo o bloqueado';
    return 'Error al iniciar sesión';
  }
}
