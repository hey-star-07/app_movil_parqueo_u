import '../models/whitelist_entry.dart';
import 'whitelist_api.dart';

class WhitelistRepository {
  final WhitelistApi api;
  WhitelistRepository(this.api);

  Future<List<WhitelistEntry>> getAll() async {
    final list = await api.getAll();
    return list.map(WhitelistEntry.fromJson).toList();
  }

  Future<void> add({
    required String correo,
    int? rolId,
    int? tipoUsuarioId,
  }) async {
    await api.add({
      'correo': correo.trim().toLowerCase(),
      if (rolId != null) 'rolId': rolId,
      if (tipoUsuarioId != null) 'tipoUsuarioId': tipoUsuarioId,
    });
  }

  Future<void> remove(int id) => api.remove(id);

  Future<void> toggle(int id, bool activo) => api.toggle(id, activo);
}
