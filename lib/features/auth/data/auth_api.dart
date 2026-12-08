import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class AuthApi {
  final ApiClient client;
  AuthApi(this.client);

  Future<Map<String, dynamic>> login({
    required String correo,
    String? password,
    String? ci,
  }) async {
    final body = <String, dynamic>{'correo': correo};
    if (password != null) body['password'] = password;
    if (ci != null) body['ci'] = ci;

    final res = await client.post(ApiEndpoints.login, data: body);
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw Exception('Respuesta inválida del servidor');
    }
    return data;
  }

  Future<void> logout() async {
    await client.post(ApiEndpoints.logout);
  }

  Future<Map<String, dynamic>> me() async {
    final res = await client.get(ApiEndpoints.me);
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw Exception('Respuesta inválida del servidor');
    }
    return data;
  }
}