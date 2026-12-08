import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../logic/notifications_cubit.dart';
import '../logic/notifications_state.dart';
import 'widgets/notification_tile.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  @override
  void initState() {
    super.initState();
    context.read<NotificationsCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificaciones'),
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state is NotificationsLoaded &&
                  state.notifications.isNotEmpty) {
                return TextButton.icon(
                  onPressed: () =>
                      context.read<NotificationsCubit>().clearAll(),
                  icon: const Icon(Icons.delete_sweep, color: Colors.white),
                  label: const Text(
                    'Limpiar',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<NotificationsCubit>().load(),
          ),
        ],
      ),
      body: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, state) {
          if (state is NotificationsLoading) {
            return const LoadingIndicator(message: 'Cargando...');
          }
          if (state is NotificationsError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<NotificationsCubit>().load(),
            );
          }
          if (state is NotificationsLoaded) {
            if (state.notifications.isEmpty) {
              return const EmptyView(
                message: 'No tienes notificaciones pendientes',
                icon: Icons.notifications_none,
              );
            }
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<NotificationsCubit>().load(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: state.notifications.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) {
                  final n = state.notifications[i];
                  return NotificationTile(
                    notification: n,
                    onTap: () => context
                        .read<NotificationsCubit>()
                        .markAsRead(n.notificacionId),
                  );
                },
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
