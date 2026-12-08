import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/whitelist_repository.dart';
import 'whitelist_state.dart';

class WhitelistCubit extends Cubit<WhitelistState> {
  final WhitelistRepository repository;
  WhitelistCubit(this.repository) : super(WhitelistInitial());

  Future<void> load() async {
    emit(WhitelistLoading());
    try {
      final list = await repository.getAll();
      emit(WhitelistLoaded(list));
    } catch (e) {
      emit(WhitelistError(_mapError(e)));
    }
  }

  Future<bool> add({
    required String correo,
    int? rolId,
    int? tipoUsuarioId,
  }) async {
    try {
      await repository.add(
        correo: correo,
        rolId: rolId,
        tipoUsuarioId: tipoUsuarioId,
      );
      await load();
      return true;
    } catch (e) {
      emit(WhitelistError(_mapError(e)));
      return false;
    }
  }

  Future<void> remove(int id) async {
    try {
      await repository.remove(id);
      await load();
    } catch (e) {
      emit(WhitelistError(_mapError(e)));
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
