import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../constants/app_constants.dart';
import '../di/dependency_injection.dart';
import 'route_guards.dart';
import 'router_refresh.dart';

// Auth
import '../../features/auth/logic/auth_cubit.dart';
import '../../features/auth/logic/auth_state.dart';
import '../../features/auth/models/user.dart';
import '../../features/auth/ui/login_page.dart';
import '../../features/auth/ui/splash_page.dart';

// Dashboard
import '../../features/dashboard/ui/role_home_page.dart';

// Users
import '../../features/users/logic/users_cubit.dart';
import '../../features/users/ui/user_form_page.dart';
import '../../features/users/ui/users_list_page.dart';

// Whitelist
import '../../features/whitelist/logic/whitelist_cubit.dart';
import '../../features/whitelist/ui/whitelist_page.dart';

// Vehicles
import '../../features/vehicles/logic/vehicles_cubit.dart';
import '../../features/vehicles/ui/my_vehicles_page.dart';
import '../../features/vehicles/ui/vehicle_form_page.dart';
import '../../features/vehicles/ui/vehicle_search_page.dart';

// Rosetas
import '../../features/rosetas/logic/rosetas_cubit.dart';
import '../../features/rosetas/ui/my_roseta_page.dart';
import '../../features/rosetas/ui/roseta_validation_page.dart';

// Areas
import '../../features/areas/logic/areas_cubit.dart';
import '../../features/areas/ui/availability_page.dart';

// Entry / Exit
import '../../features/entry_exit/logic/entry_cubit.dart';
import '../../features/entry_exit/logic/exit_cubit.dart';
import '../../features/entry_exit/logic/inside_cubit.dart';
import '../../features/entry_exit/logic/visitor_cubit.dart';
import '../../features/entry_exit/ui/entry_page.dart';
import '../../features/entry_exit/ui/exit_page.dart';
import '../../features/entry_exit/ui/vehicles_inside_page.dart';
import '../../features/entry_exit/ui/visitor_form_page.dart';

// Denuncias
import '../../features/denuncias/logic/denuncias_cubit.dart';
import '../../features/denuncias/ui/denuncia_form_page.dart';
import '../../features/denuncias/ui/denuncias_list_page.dart';

// Sanciones
import '../../features/sanciones/logic/sanciones_cubit.dart';
import '../../features/sanciones/ui/sanciones_page.dart';

// Reports
import '../../features/reports/ui/reports_page.dart';

// History
import '../../features/history/logic/history_cubit.dart';
import '../../features/history/ui/history_page.dart';

// Notifications
import '../../features/notifications/logic/notifications_cubit.dart';
import '../../features/notifications/ui/notifications_page.dart';

// Shared
import '../../shared/layouts/main_layout.dart';

GoRouter buildRouter() {
  final authCubit = getIt<AuthCubit>();
  final refreshNotifier = RouterRefreshNotifier(authCubit);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final authState = authCubit.state;
      final isLoggedIn = authState is AuthAuthenticated;
      final isSplash = state.matchedLocation == '/splash';
      final isLogin = state.matchedLocation == '/login';

      if (isSplash) return null;
      if (!isLoggedIn && !isLogin) return '/login';
      if (isLoggedIn && isLogin) {
        return RouteGuards.homeForRole(authState.user);
      }
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),

      // ===== ADMIN SISTEMA =====
      ShellRoute(
        builder: (_, __, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/admin/home',
            builder: (_, __) => const RoleHomePage(),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/whitelist',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<WhitelistCubit>(),
              child: const WhitelistPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/users',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<UsersCubit>(),
              child: const UsersListPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/vehicles',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<VehiclesCubit>(),
              child: const VehicleSearchPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/denuncias',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<DenunciasCubit>(),
              child: const DenunciasListPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/sanciones',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<SancionesCubit>(),
              child: const SancionesPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
          GoRoute(
            path: '/admin/reports',
            builder: (_, __) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => getIt<AreasCubit>()),
                BlocProvider(create: (_) => getIt<InsideCubit>()),
                BlocProvider(create: (_) => getIt<DenunciasCubit>()),
                BlocProvider(create: (_) => getIt<SancionesCubit>()),
              ],
              child: const ReportsPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
          ),
        ],
      ),

      // Sub-rutas pushed de ADMIN SISTEMA
      GoRoute(
        path: '/admin/users/new',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<UsersCubit>(),
          child: const UserFormPage(),
        ),
        redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
      ),
      GoRoute(
        path: '/admin/vehicles/new',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<VehiclesCubit>(),
          child: const VehicleFormPage(),
        ),
        redirect: (_, __) => _guard([AppConstants.roleAdminSistema]),
      ),

      // ===== ADMIN PARQUEO =====
      ShellRoute(
        builder: (_, __, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/parqueo/home',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<AreasCubit>(),
              child: const RoleHomePage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/entry',
            builder: (_, __) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => getIt<EntryCubit>()),
                BlocProvider(create: (_) => getIt<AreasCubit>()),
              ],
              child: const EntryPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/exit',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<ExitCubit>(),
              child: const ExitPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/visitor',
            builder: (_, __) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => getIt<VisitorCubit>()),
                BlocProvider(create: (_) => getIt<AreasCubit>()),
              ],
              child: const VisitorFormPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/inside',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<InsideCubit>(),
              child: const VehiclesInsidePage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/areas',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<AreasCubit>(),
              child: const AvailabilityPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/vehicles',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<VehiclesCubit>(),
              child: const VehicleSearchPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
          GoRoute(
            path: '/parqueo/validate',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<RosetasCubit>(),
              child: const RosetaValidationPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleAdminParqueo]),
          ),
        ],
      ),

      // ===== SEGURIDAD =====
      ShellRoute(
        builder: (_, __, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/seguridad/home',
            builder: (_, __) => const RoleHomePage(),
            redirect: (_, __) => _guard([AppConstants.roleSeguridad]),
          ),
          GoRoute(
            path: '/seguridad/denuncias',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<DenunciasCubit>(),
              child: const DenunciasListPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleSeguridad]),
          ),
          GoRoute(
            path: '/seguridad/inside',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<InsideCubit>(),
              child: const VehiclesInsidePage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleSeguridad]),
          ),
        ],
      ),

      // Sub-ruta pushed de SEGURIDAD
      GoRoute(
        path: '/seguridad/denuncia/nueva',
        builder: (_, __) => BlocProvider(
          create: (_) => getIt<DenunciasCubit>(),
          child: const DenunciaFormPage(),
        ),
        redirect: (_, __) => _guard([AppConstants.roleSeguridad]),
      ),

      // ===== USER =====
      ShellRoute(
        builder: (_, __, child) => MainLayout(child: child),
        routes: [
          GoRoute(
            path: '/user/home',
            builder: (_, __) => MultiBlocProvider(
              providers: [
                BlocProvider(create: (_) => getIt<AreasCubit>()),
                BlocProvider(create: (_) => getIt<RosetasCubit>()),
              ],
              child: const RoleHomePage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/roseta',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<RosetasCubit>(),
              child: const MyRosetaPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/vehicles',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<VehiclesCubit>(),
              child: const MyVehiclesPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/history',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<HistoryCubit>(),
              child: const HistoryPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/areas',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<AreasCubit>(),
              child: const AvailabilityPage(),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/denuncias',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<DenunciasCubit>(),
              child: const DenunciasListPage(onlyMine: true),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
          GoRoute(
            path: '/user/sanciones',
            builder: (_, __) => BlocProvider(
              create: (_) => getIt<SancionesCubit>(),
              child: const SancionesPage(onlyMine: true),
            ),
            redirect: (_, __) => _guard([AppConstants.roleUser]),
          ),
        ],
      ),

      // ===== Notificaciones (solo USER) =====
      GoRoute(
        path: '/notifications',
        builder: (_, __) => BlocProvider.value(
          value: getIt<NotificationsCubit>()..load(),
          child: const NotificationsPage(),
        ),
        redirect: (_, __) => _guard([AppConstants.roleUser]),
      ),
    ],
  );
}

String? _guard(List<String> roles) {
  final authState = getIt<AuthCubit>().state;
  if (authState is! AuthAuthenticated) return '/login';
  final User user = authState.user;
  if (!roles.contains(user.rol)) {
    return RouteGuards.homeForRole(user);
  }
  return null;
}
