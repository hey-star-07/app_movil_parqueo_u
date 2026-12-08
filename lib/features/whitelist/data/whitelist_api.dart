import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class WhitelistApi {
  final ApiClient client;
  WhitelistApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.whitelist);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> add(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.whitelist, data: body);
    return res.data is Map<String, dynamic>
        ? res.data as Map<String, dynamic>
        : {'ok': true};
  }

  Future<void> remove(int id) async {
    try {
      await client.delete(ApiEndpoints.whitelistById(id));
    } catch (e) {
      // Si el backend solo deshabilita por PUT /whitelist/:id o /estado
      try {
        await client.put(
          ApiEndpoints.whitelistById(id),
          data: {'activo': 0},
        );
      } catch (_) {
        rethrow;
      }
    }
  }

  Future<void> toggle(int id, bool activo) async {
    await client.put(
      ApiEndpoints.whitelistById(id),
      data: {'activo': activo ? 1 : 0},
    );
  }
}
