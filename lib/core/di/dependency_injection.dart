import 'package:get_it/get_it.dart';

import '../network/api_client.dart';
import '../network/network_info.dart';
import '../network/offline_queue_service.dart';
import '../storage/local_storage.dart';

import '../../features/auth/data/auth_api.dart';
import '../../features/auth/data/auth_repository.dart';
import '../../features/auth/logic/auth_cubit.dart';

import '../../features/users/data/users_api.dart';
import '../../features/users/data/users_repository.dart';
import '../../features/users/logic/users_cubit.dart';

import '../../features/whitelist/data/whitelist_api.dart';
import '../../features/whitelist/data/whitelist_repository.dart';
import '../../features/whitelist/logic/whitelist_cubit.dart';

import '../../features/vehicles/data/vehicles_api.dart';
import '../../features/vehicles/data/vehicles_repository.dart';
import '../../features/vehicles/logic/vehicles_cubit.dart';

import '../../features/rosetas/data/rosetas_api.dart';
import '../../features/rosetas/data/rosetas_repository.dart';
import '../../features/rosetas/logic/rosetas_cubit.dart';

import '../../features/areas/data/areas_api.dart';
import '../../features/areas/data/areas_repository.dart';
import '../../features/areas/logic/areas_cubit.dart';

import '../../features/entry_exit/data/entry_exit_api.dart';
import '../../features/entry_exit/data/entry_exit_repository.dart';
import '../../features/entry_exit/logic/entry_cubit.dart';
import '../../features/entry_exit/logic/exit_cubit.dart';
import '../../features/entry_exit/logic/visitor_cubit.dart';
import '../../features/entry_exit/logic/inside_cubit.dart';

import '../../features/denuncias/data/denuncias_api.dart';
import '../../features/denuncias/data/denuncias_repository.dart';
import '../../features/denuncias/logic/denuncias_cubit.dart';

import '../../features/sanciones/data/sanciones_api.dart';
import '../../features/sanciones/data/sanciones_repository.dart';
import '../../features/sanciones/logic/sanciones_cubit.dart';

import '../../features/history/data/history_api.dart';
import '../../features/history/data/history_repository.dart';
import '../../features/history/logic/history_cubit.dart';

import '../../features/notifications/data/notifications_api.dart';
import '../../features/notifications/data/notifications_repository.dart';
import '../../features/notifications/logic/notifications_cubit.dart';

import '../../features/denuncias/data/denuncias_api.dart';
import '../../features/denuncias/data/denuncias_repository.dart';
import '../../features/denuncias/logic/denuncias_cubit.dart';

import '../../features/sanciones/data/sanciones_api.dart';
import '../../features/sanciones/data/sanciones_repository.dart';
import '../../features/sanciones/logic/sanciones_cubit.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupDependencies() async {
  // Core
  getIt.registerLazySingleton<ApiClient>(() => ApiClient());
  getIt.registerLazySingleton<NetworkInfo>(() => NetworkInfo());
  getIt.registerLazySingleton<OfflineQueueService>(
    () => OfflineQueueService(LocalStorage.instance, getIt()),
  );

  // Auth
  getIt.registerLazySingleton<AuthApi>(() => AuthApi(getIt()));
  getIt.registerLazySingleton<AuthRepository>(() => AuthRepository(getIt()));
  getIt.registerLazySingleton<AuthCubit>(() => AuthCubit(getIt()));

  // Users
  getIt.registerLazySingleton<UsersApi>(() => UsersApi(getIt()));
  getIt.registerLazySingleton<UsersRepository>(
    () => UsersRepository(getIt(), getIt()),
  );
  getIt.registerFactory<UsersCubit>(() => UsersCubit(getIt()));

  // Whitelist
  getIt.registerLazySingleton<WhitelistApi>(() => WhitelistApi(getIt()));
  getIt.registerLazySingleton<WhitelistRepository>(
    () => WhitelistRepository(getIt()),
  );
  getIt.registerFactory<WhitelistCubit>(() => WhitelistCubit(getIt()));

  // Vehicles
  getIt.registerLazySingleton<VehiclesApi>(() => VehiclesApi(getIt()));
  getIt.registerLazySingleton<VehiclesRepository>(
    () => VehiclesRepository(getIt(), getIt()),
  );
  getIt.registerFactory<VehiclesCubit>(() => VehiclesCubit(getIt()));

  // Rosetas
  getIt.registerLazySingleton<RosetasApi>(() => RosetasApi(getIt()));
  getIt.registerLazySingleton<RosetasRepository>(
    () => RosetasRepository(getIt()),
  );
  getIt.registerFactory<RosetasCubit>(() => RosetasCubit(getIt()));

  // Areas
  getIt.registerLazySingleton<AreasApi>(() => AreasApi(getIt()));
  getIt.registerLazySingleton<AreasRepository>(() => AreasRepository(getIt()));
  getIt.registerFactory<AreasCubit>(() => AreasCubit(getIt()));

  // Entry/Exit
  getIt.registerLazySingleton<EntryExitApi>(() => EntryExitApi(getIt()));
  getIt.registerLazySingleton<EntryExitRepository>(
    () => EntryExitRepository(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<EntryCubit>(() => EntryCubit(getIt()));
  getIt.registerFactory<ExitCubit>(() => ExitCubit(getIt()));
  getIt.registerFactory<VisitorCubit>(() => VisitorCubit(getIt()));
  getIt.registerFactory<InsideCubit>(() => InsideCubit(getIt()));

  // Denuncias
  getIt.registerLazySingleton<DenunciasApi>(() => DenunciasApi(getIt()));

  getIt.registerFactory<DenunciasCubit>(() => DenunciasCubit(getIt()));

  // Sanciones
  getIt.registerLazySingleton<SancionesApi>(() => SancionesApi(getIt()));

  getIt.registerFactory<SancionesCubit>(() => SancionesCubit(getIt()));

  // History
  getIt.registerLazySingleton<HistoryApi>(() => HistoryApi(getIt()));
  getIt.registerLazySingleton<HistoryRepository>(
    () => HistoryRepository(getIt()),
  );
  getIt.registerFactory<HistoryCubit>(() => HistoryCubit(getIt()));

  // Notifications
  getIt.registerLazySingleton<NotificationsApi>(
    () => NotificationsApi(getIt()),
  );
  getIt.registerLazySingleton<NotificationsRepository>(
    () => NotificationsRepository(getIt()),
  );
  getIt.registerLazySingleton<NotificationsCubit>(
    () => NotificationsCubit(getIt()),
  );

    // Denuncias
  getIt.registerLazySingleton<DenunciasApi>(() => DenunciasApi(getIt()));
  getIt.registerLazySingleton<DenunciasRepository>(
      () => DenunciasRepository(getIt()));
  getIt.registerFactory<DenunciasCubit>(() => DenunciasCubit(getIt()));

  // Sanciones
  getIt.registerLazySingleton<SancionesApi>(() => SancionesApi(getIt()));
  getIt.registerLazySingleton<SancionesRepository>(
      () => SancionesRepository(getIt()));
  getIt.registerFactory<SancionesCubit>(() => SancionesCubit(getIt()));
}
