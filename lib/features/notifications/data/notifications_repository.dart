import '../models/notification.dart';
import 'notifications_api.dart';

class NotificationsRepository {
  final NotificationsApi api;
  NotificationsRepository(this.api);

  Future<List<Notification>> getAll() async {
    final list = await api.getAll();
    // Mostrar solo las no leídas o pendientes de borrar
    return list
        .map(Notification.fromJson)
        .where((n) => !n.leida)
        .toList();
  }

  Future<void> markAsReadAndRemove(int id) async {
    await api.markAsRead(id);
    await api.deleteNotification(id);
  }
}
