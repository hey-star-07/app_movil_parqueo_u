import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class RosetasApi {
  final ApiClient client;
  RosetasApi(this.client);

  Future<List<Map<String, dynamic>>> getMine() async {
    final res = await client.get(ApiEndpoints.myRoseta);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<Map<String, dynamic>> validateByPlate(String placa) async {
    final res = await client.get(ApiEndpoints.validateRosetaByPlate(placa));
    return res.data as Map<String, dynamic>;
  }
}