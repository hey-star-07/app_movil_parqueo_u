import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/api_client.dart';

class NotificationsApi {
  final ApiClient client;
  NotificationsApi(this.client);

  Future<List<Map<String, dynamic>>> getAll() async {
    final res = await client.get(ApiEndpoints.notifications);
    final data = res.data as List<dynamic>;
    return data.cast<Map<String, dynamic>>();
  }

  Future<void> markAsRead(int id) async {
    await client.put(ApiEndpoints.markNotificationRead(id));
  }

  Future<void> deleteNotification(int id) async {
    try {
      await client.delete('${ApiEndpoints.notifications}/$id');
    } catch (_) {
      // Si el backend solo usa /leer, con marcar como leída basta
    }
  }
}
