import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_constants.dart';
import '../../core/di/dependency_injection.dart';
import '../../core/theme/app_colors.dart';
import '../../features/auth/logic/auth_cubit.dart';
import '../../features/auth/logic/auth_state.dart';
import '../../features/notifications/logic/notifications_cubit.dart';
import '../../features/notifications/logic/notifications_state.dart';
import '../widgets/confirm_dialog.dart';

class MainLayout extends StatefulWidget {
  final Widget child;
  const MainLayout({super.key, required this.child});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  bool _notificationsStarted = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthCubit>().state;
    final isUser = authState is AuthAuthenticated &&
        authState.user.rol == AppConstants.roleUser;
    if (isUser && !_notificationsStarted) {
      _notificationsStarted = true;
      getIt<NotificationsCubit>().startPolling();
    } else if (!isUser && _notificationsStarted) {
      _notificationsStarted = false;
      getIt<NotificationsCubit>().stopPolling();
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final user = authState is AuthAuthenticated ? authState.user : null;
    final isUser = user?.rol == AppConstants.roleUser;
    final currentLocation = GoRouterState.of(context).matchedLocation;

    final items = _menuForRole(user?.rol);
    final bottomItems = items.where((e) => !e.pushOnly).take(4).toList();
    final selectedBottomIndex =
        bottomItems.indexWhere((e) => e.route == currentLocation);

    final activeItem = items.cast<_MenuItem?>().firstWhere(
          (e) => e?.route == currentLocation,
          orElse: () => null,
        );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(activeItem?.label ?? 'Parqueo UMSA'),
            if (user != null)
              Text(
                isUser && user.tipoUsuario != null
                    ? 'UMSA · ${user.tipoUsuario}'
                    : 'UMSA · ${user.rol.replaceAll('_', ' ')}',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.8),
                ),
              ),
          ],
        ),
        actions: [
          // Campanita de notificaciones SOLO visible para el rol USER
          if (isUser)
            BlocBuilder<NotificationsCubit, NotificationsState>(
              bloc: getIt<NotificationsCubit>(),
              builder: (context, state) {
                final count =
                    state is NotificationsLoaded ? state.noLeidas : 0;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.notifications_outlined),
                      tooltip: 'Notificaciones',
                      onPressed: () => context.push('/notifications'),
                    ),
                    if (count > 0)
                      Positioned(
                        right: 6,
                        top: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppColors.accent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 18,
                            minHeight: 18,
                          ),
                          child: Text(
                            count > 9 ? '9+' : '$count',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout_outlined),
            tooltip: 'Cerrar sesión',
            onPressed: () async {
              final ok = await ConfirmDialog.show(
                context,
                title: 'Cerrar sesión',
                message: '¿Deseas cerrar tu sesión actual en Parqueo UMSA?',
                confirmLabel: 'Salir',
              );
              if (ok && context.mounted) {
                getIt<NotificationsCubit>().stopPolling();
                context.read<AuthCubit>().logout();
              }
            },
          ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 52, 20, 20),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryDark, AppColors.primaryLight],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.white.withValues(alpha: 0.2),
                    child: Text(
                      (user?.nombre.isNotEmpty == true)
                          ? user!.nombre[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    user?.nombreCompleto ?? 'Usuario UMSA',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user?.correo ?? '',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isUser && user?.tipoUsuario != null
                          ? '${user!.tipoUsuario}'
                          : '${user?.rol ?? ''}${user?.tipoUsuario != null ? ' · ${user!.tipoUsuario}' : ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: items.map((item) {
                  final selected = item.route == currentLocation;
                  return ListTile(
                    selected: selected,
                    selectedTileColor:
                        AppColors.primary.withValues(alpha: 0.08),
                    leading: Icon(
                      item.icon,
                      color: selected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    title: Text(
                      item.label,
                      style: TextStyle(
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        color: selected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (item.pushOnly) {
                        context.push(item.route);
                      } else {
                        context.go(item.route);
                      }
                    },
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
      body: widget.child,
      bottomNavigationBar: bottomItems.length >= 2
          ? NavigationBar(
              selectedIndex:
                  selectedBottomIndex >= 0 ? selectedBottomIndex : 0,
              onDestinationSelected: (idx) =>
                  context.go(bottomItems[idx].route),
              destinations: bottomItems
                  .map(
                    (e) => NavigationDestination(
                      icon: Icon(e.icon),
                      label: e.shortLabel ?? e.label,
                    ),
                  )
                  .toList(),
            )
          : null,
    );
  }

  List<_MenuItem> _menuForRole(String? rol) {
    switch (rol) {
      case AppConstants.roleAdminSistema:
        return const [
          _MenuItem('Inicio', Icons.dashboard_outlined, '/admin/home',
              shortLabel: 'Inicio'),
          _MenuItem('Lista de Usuarios Autorizados',
              Icons.mark_email_read_outlined, '/admin/whitelist',
              shortLabel: 'Autorizados'),
          _MenuItem('Usuarios', Icons.people_outline, '/admin/users',
              shortLabel: 'Usuarios'),
          _MenuItem('Vehículos', Icons.directions_car_outlined,
              '/admin/vehicles',
              shortLabel: 'Vehículos'),
          _MenuItem('Denuncias', Icons.report_outlined, '/admin/denuncias'),
          _MenuItem('Sanciones', Icons.gavel_outlined, '/admin/sanciones'),
          _MenuItem(
              'Reportes y Normas', Icons.bar_chart_outlined, '/admin/reports'),
        ];
      case AppConstants.roleAdminParqueo:
        return const [
          _MenuItem('Inicio', Icons.dashboard_outlined, '/parqueo/home',
              shortLabel: 'Inicio'),
          _MenuItem('Ingreso', Icons.login, '/parqueo/entry',
              shortLabel: 'Ingreso'),
          _MenuItem('Salida', Icons.logout, '/parqueo/exit',
              shortLabel: 'Salida'),
          _MenuItem('Dentro', Icons.local_parking, '/parqueo/inside',
              shortLabel: 'Dentro'),
          _MenuItem(
              'Visitante', Icons.person_add_outlined, '/parqueo/visitor'),
          _MenuItem(
              'Disponibilidad', Icons.grid_view_outlined, '/parqueo/areas'),
          _MenuItem('Buscar Vehículo', Icons.search, '/parqueo/vehicles'),
          _MenuItem(
              'Validar Roseta', Icons.fact_check_outlined, '/parqueo/validate'),
        ];
      case AppConstants.roleSeguridad:
        return const [
          _MenuItem('Inicio', Icons.dashboard_outlined, '/seguridad/home',
              shortLabel: 'Inicio'),
          _MenuItem('Denuncias', Icons.report_outlined, '/seguridad/denuncias',
              shortLabel: 'Denuncias'),
          _MenuItem(
              'Vehículos Dentro', Icons.local_parking, '/seguridad/inside',
              shortLabel: 'Dentro'),
          _MenuItem('Nueva Denuncia', Icons.add_alert_outlined,
              '/seguridad/denuncia/nueva',
              pushOnly: true),
        ];
      case AppConstants.roleUser:
      default:
        return const [
          _MenuItem('Inicio', Icons.dashboard_outlined, '/user/home',
              shortLabel: 'Inicio'),
          _MenuItem('Mi Roseta', Icons.badge_outlined, '/user/roseta',
              shortLabel: 'Roseta'),
          _MenuItem('Mi Vehículo', Icons.directions_car_outlined,
              '/user/vehicles',
              shortLabel: 'Vehículo'),
          _MenuItem('Disponibilidad', Icons.grid_view_outlined, '/user/areas',
              shortLabel: 'Áreas'),
          _MenuItem('Mi Historial', Icons.history, '/user/history'),
          _MenuItem('Mis Denuncias', Icons.report_outlined, '/user/denuncias'),
          _MenuItem('Mis Sanciones', Icons.gavel_outlined, '/user/sanciones'),
        ];
    }
  }
}

class _MenuItem {
  final String label;
  final String? shortLabel;
  final IconData icon;
  final String route;
  final bool pushOnly;

  const _MenuItem(
    this.label,
    this.icon,
    this.route, {
    this.shortLabel,
    this.pushOnly = false,
  });
}
