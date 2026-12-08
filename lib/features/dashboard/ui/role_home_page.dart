import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/schedule_helper.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../areas/logic/areas_cubit.dart';
import '../../areas/logic/areas_state.dart';
import '../../areas/models/area.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../../rosetas/logic/rosetas_cubit.dart';
import '../../rosetas/logic/rosetas_state.dart';

class RoleHomePage extends StatefulWidget {
  const RoleHomePage({super.key});

  @override
  State<RoleHomePage> createState() => _RoleHomePageState();
}

class _RoleHomePageState extends State<RoleHomePage> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthCubit>().state;
    final rol = auth is AuthAuthenticated ? auth.user.rol : '';
    if (rol == AppConstants.roleUser || rol == AppConstants.roleAdminParqueo) {
      context.read<AreasCubit>().load();
    }
    if (rol == AppConstants.roleUser) {
      context.read<RosetasCubit>().loadMine();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    if (auth is! AuthAuthenticated) return const SizedBox.shrink();
    final user = auth.user;
    final isUser = user.rol == AppConstants.roleUser;
    final showDisponibilidad =
        isUser || user.rol == AppConstants.roleAdminParqueo;
    final schedule = ScheduleHelper.evaluate(tipoUsuario: user.tipoUsuario);

    return RefreshIndicator(
      onRefresh: () async {
        if (showDisponibilidad) await context.read<AreasCubit>().load();
        if (isUser && context.mounted) {
          await context.read<RosetasCubit>().loadMine();
        }
      },
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          // Hero Card Institucional
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primaryDark, AppColors.primaryLight],
              ),
              borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.22),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: Colors.white.withValues(alpha: 0.18),
                      child: Text(
                        user.nombre.isNotEmpty
                            ? user.nombre[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hola, ${user.nombreCompleto}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          // USER muestra su cargo/rol (Estudiante, Docente, Decano, Jefe, etc.)
                          Text(
                            isUser
                                ? (user.tipoUsuario?.isNotEmpty == true
                                    ? user.tipoUsuario!
                                    : 'Usuario autorizado')
                                : user.rol.replaceAll('_', ' '),
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.9),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                // El horario debajo del nombre SOLO se muestra para USER (quitado en Admin Parqueo, Admin Sistema y Seguridad)
                if (isUser) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          schedule.permitido
                              ? Icons.check_circle_outline
                              : Icons.schedule,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Horario: ${schedule.rangoLabel}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Tarjeta rápida de Roseta y días restantes en tiempo real para USER
          if (isUser) ...[
            const SizedBox(height: AppSpacing.md),
            BlocBuilder<RosetasCubit, RosetasState>(
              builder: (context, rState) {
                if (rState is RosetasLoaded && rState.rosetas.isNotEmpty) {
                  final r = rState.rosetas.first;
                  final ok = r.vigente;
                  final color = ok ? AppColors.success : AppColors.error;
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      border: Border.all(color: color.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.badge, color: color, size: 28),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Roseta ${r.placa} · Área ${r.areaCodigo}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                              Text(
                                r.diasRestantesTexto,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: color,
                                ),
                              ),
                            ],
                          ),
                        ),
                        StatusPill(label: r.estado, color: color),
                      ],
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],

          // Disponibilidad en tiempo real (SOLO USER y ADMIN_PARQUEO)
          if (showDisponibilidad) ...[
            const SizedBox(height: AppSpacing.lg),
            const SectionHeader(
              title: 'Disponibilidad en tiempo real',
              subtitle: 'Monoblock Central · Áreas A, B, C, D y Segundo Patio',
            ),
            const SizedBox(height: AppSpacing.sm),
            BlocBuilder<AreasCubit, AreasState>(
              builder: (context, state) {
                if (state is AreasLoaded) {
                  return SizedBox(
                    height: 90,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: state.areas.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (_, i) {
                        final a = state.areas[i];
                        final color = a.semaforo == AreaSemaforo.sinCupo
                            ? AppColors.sinCupo
                            : a.semaforo == AreaSemaforo.porLlenarse
                                ? AppColors.porLlenarse
                                : AppColors.disponible;
                        return Container(
                          width: 132,
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusMd),
                            border: Border.all(color: AppColors.borderLight),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              StatusPill(
                                label: 'Área ${a.codigo}',
                                color: color,
                              ),
                              Text(
                                '${a.espaciosDisponibles} libres',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: color,
                                ),
                              ),
                              Text(
                                '${a.ocupacionActual}/${a.aforoMaximo} ocupados',
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ],

          const SizedBox(height: AppSpacing.lg),
          const SectionHeader(
            title: 'Accesos rápidos',
            subtitle: 'Operaciones disponibles para tu cuenta',
          ),
          const SizedBox(height: AppSpacing.sm),
          _buildCompactQuickGrid(context, user.rol),
        ],
      ),
    );
  }

  Widget _buildCompactQuickGrid(BuildContext context, String rol) {
    final actions = _actionsForRole(context, rol);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.75,
      ),
      itemBuilder: (_, i) => actions[i],
    );
  }

  List<Widget> _actionsForRole(BuildContext context, String rol) {
    switch (rol) {
      case AppConstants.roleAdminSistema:
        return [
          _actionCard(
              context,
              'Usuarios Autorizados',
              'Lista de correos',
              Icons.mark_email_read,
              AppColors.primary,
              '/admin/whitelist'),
          _actionCard(context, 'Usuarios', 'Roles y cuentas', Icons.people,
              AppColors.secondary, '/admin/users'),
          _actionCard(context, 'Vehículos', 'Buscar y registrar',
              Icons.directions_car, AppColors.info, '/admin/vehicles'),
          _actionCard(context, 'Denuncias', 'Revisar y filtrar', Icons.report,
              AppColors.warning, '/admin/denuncias'),
          _actionCard(context, 'Sanciones', 'Resolver casos', Icons.gavel,
              AppColors.accent, '/admin/sanciones'),
          _actionCard(context, 'Reportes', 'Normas y resumen', Icons.bar_chart,
              AppColors.primaryDark, '/admin/reports'),
        ];
      case AppConstants.roleAdminParqueo:
        return [
          _actionCard(context, 'Registrar Ingreso', 'Validar por placa',
              Icons.login, AppColors.success, '/parqueo/entry'),
          _actionCard(context, 'Registrar Salida', 'Fecha, hora y -1 cupo',
              Icons.logout, AppColors.primary, '/parqueo/exit'),
          _actionCard(context, 'Visitante', 'Pase temporal Área D',
              Icons.person_add, AppColors.secondary, '/parqueo/visitor'),
          _actionCard(context, 'Vehículos Dentro', 'Salida rápida',
              Icons.local_parking, AppColors.info, '/parqueo/inside'),
          _actionCard(context, 'Disponibilidad', 'Semáforo de áreas',
              Icons.grid_view, AppColors.warning, '/parqueo/areas'),
          _actionCard(context, 'Validar Roseta', 'Consulta rápida',
              Icons.fact_check, AppColors.primaryDark, '/parqueo/validate'),
        ];
      case AppConstants.roleSeguridad:
        return [
          _actionCard(
            context,
            'Nueva Denuncia',
            'Placa, inciso y detalle',
            Icons.add_alert,
            AppColors.accent,
            '/seguridad/denuncia/nueva',
            push: true,
          ),
          _actionCard(context, 'Denuncias', 'Búsqueda rápida', Icons.report,
              AppColors.warning, '/seguridad/denuncias'),
          _actionCard(context, 'Vehículos Dentro', 'Inspección en predio',
              Icons.local_parking, AppColors.secondary, '/seguridad/inside'),
        ];
      case AppConstants.roleUser:
      default:
        return [
          _actionCard(context, 'Mi Roseta', 'Vigencia y área', Icons.badge,
              AppColors.primary, '/user/roseta'),
          _actionCard(context, 'Mi Vehículo', 'Foto con matrícula',
              Icons.directions_car, AppColors.secondary, '/user/vehicles'),
          _actionCard(context, 'Disponibilidad', 'Semáforo en vivo',
              Icons.grid_view, AppColors.success, '/user/areas'),
          _actionCard(context, 'Mi Historial', 'Ingresos y salidas',
              Icons.history, AppColors.info, '/user/history'),
          _actionCard(context, 'Mis Denuncias', 'Ver y hacer descargo',
              Icons.report_outlined, AppColors.warning, '/user/denuncias'),
          _actionCard(context, 'Mis Sanciones', 'Estado y resolución',
              Icons.gavel_outlined, AppColors.accent, '/user/sanciones'),
        ];
    }
  }

  Widget _actionCard(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    String route, {
    bool push = false,
  }) {
    return InkWell(
      onTap: () => push ? context.push(route) : context.go(route),
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          border: Border.all(color: AppColors.borderLight),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
