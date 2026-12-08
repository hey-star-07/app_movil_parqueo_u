import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/notifications_repository.dart';
import 'notifications_state.dart';

class NotificationsCubit extends Cubit<NotificationsState> {
  final NotificationsRepository repository;
  Timer? _timer;

  NotificationsCubit(this.repository) : super(NotificationsInitial());

  Future<void> load() async {
    try {
      if (state is! NotificationsLoaded) emit(NotificationsLoading());
      final list = await repository.getAll();
      emit(NotificationsLoaded(list));
    } catch (e) {
      emit(NotificationsError(_mapError(e)));
    }
  }

  void startPolling({Duration interval = const Duration(seconds: 20)}) {
    _timer?.cancel();
    load();
    _timer = Timer.periodic(interval, (_) => load());
  }

  void stopPolling() {
    _timer?.cancel();
    _timer = null;
  }

  /// Marca la notificación como leída y la borra de la vista al instante.
  Future<void> markAsRead(int id) async {
    final current = state;
    if (current is NotificationsLoaded) {
      final remaining =
          current.notifications.where((n) => n.notificacionId != id).toList();
      emit(NotificationsLoaded(remaining));
    }
    try {
      await repository.markAsReadAndRemove(id);
    } catch (_) {
      await load();
    }
  }

  Future<void> clearAll() async {
    final current = state;
    if (current is! NotificationsLoaded || current.notifications.isEmpty) return;
    final ids = current.notifications.map((e) => e.notificacionId).toList();
    emit(const NotificationsLoaded([]));
    await Future.wait(
      ids.map((id) => repository.markAsReadAndRemove(id).catchError((_) {})),
    );
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }

  String _mapError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') || msg.contains('Connection')) {
      return 'No se pudo conectar al servidor';
    }
    return 'Error: $msg';
  }
}
