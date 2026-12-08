import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class UsersApi {
  final ApiClient client;
  UsersApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.users);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> create(Map<String, dynamic> body) async {
    final res = await client.post(ApiEndpoints.users, data: body);
    return res.data as Map<String, dynamic>;
  }

  Future<void> updateStatus(int id, int estadoId) async {
    await client.put(
      '${ApiEndpoints.users}/$id/estado',
      data: {'estadoId': estadoId},
    );
  }
}