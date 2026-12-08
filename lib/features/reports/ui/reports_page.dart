import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_pill.dart';
import '../../areas/logic/areas_cubit.dart';
import '../../areas/logic/areas_state.dart';
import '../../denuncias/logic/denuncias_cubit.dart';
import '../../denuncias/logic/denuncias_state.dart';
import '../../entry_exit/logic/inside_cubit.dart';
import '../../entry_exit/logic/inside_state.dart';
import '../../sanciones/logic/sanciones_cubit.dart';
import '../../sanciones/logic/sanciones_state.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  void _loadAll() {
    context.read<AreasCubit>().load();
    context.read<InsideCubit>().load();
    context.read<DenunciasCubit>().load();
    context.read<SancionesCubit>().load();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          Container(
            color: Colors.white,
            child: const TabBar(
              labelColor: AppColors.primary,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(icon: Icon(Icons.bar_chart, size: 18), text: 'Ocupación'),
                Tab(icon: Icon(Icons.report_outlined, size: 18), text: 'Denuncias'),
                Tab(icon: Icon(Icons.menu_book_outlined, size: 18), text: 'Reglamento'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              children: [
                _buildOcupacionTab(),
                _buildDenunciasTab(),
                _buildReglamentoTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOcupacionTab() {
    return RefreshIndicator(
      onRefresh: () async => _loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          SectionHeader(
            title: 'Ocupación por Área y Segundo Patio',
            subtitle: 'Datos en tiempo real de uso de parqueos',
            trailing: IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _loadAll,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          BlocBuilder<AreasCubit, AreasState>(
            builder: (context, state) {
              if (state is AreasLoading) {
                return const LoadingIndicator(message: 'Calculando métricas...');
              }
              if (state is AreasLoaded) {
                final totalCap =
                    state.areas.fold<int>(0, (s, a) => s + a.aforoMaximo);
                final totalOcc =
                    state.areas.fold<int>(0, (s, a) => s + a.ocupacionActual);
                final pct = totalCap == 0 ? 0.0 : (totalOcc / totalCap);

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _kpiTile(
                              'Ocupación total',
                              '$totalOcc / $totalCap',
                              '${(pct * 100).round()}% ocupado',
                              AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: BlocBuilder<InsideCubit, InsideState>(
                              builder: (context, inState) {
                                final count = inState is InsideLoaded
                                    ? inState.entries.length
                                    : totalOcc;
                                return _kpiTile(
                                  'Vehículos dentro',
                                  '$count',
                                  'Activos ahora',
                                  AppColors.secondary,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: AppColors.borderLight),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Distribución por área',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          ...state.areas.map((a) {
                            return Padding(
                              padding:
                                  const EdgeInsets.only(bottom: AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Área ${a.codigo} · ${a.nombre}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${a.ocupacionActual}/${a.aforoMaximo}',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(6),
                                    child: LinearProgressIndicator(
                                      value: a.porcentajeOcupacion,
                                      minHeight: 10,
                                      backgroundColor: AppColors.surfaceMuted,
                                      valueColor: AlwaysStoppedAnimation(
                                        a.porcentajeOcupacion >= 0.9
                                            ? AppColors.error
                                            : a.porcentajeOcupacion >= 0.7
                                                ? AppColors.warning
                                                : AppColors.success,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDenunciasTab() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const SectionHeader(
          title: 'Resumen de Denuncias y Sanciones',
          subtitle: 'Clasificación por estado y tipo de infracción (a–i)',
        ),
        const SizedBox(height: AppSpacing.md),
        BlocBuilder<DenunciasCubit, DenunciasState>(
          builder: (context, dState) {
            if (dState is DenunciasLoading) {
              return const LoadingIndicator(message: 'Cargando denuncias...');
            }
            if (dState is DenunciasLoaded) {
              final total = dState.denuncias.length;
              final pendientes =
                  dState.denuncias.where((d) => d.pendiente).length;
              final conDescargo =
                  dState.denuncias.where((d) => d.conDescargo).length;
              final resueltas =
                  dState.denuncias.where((d) => d.resuelta).length;

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _kpiTile('Total', '$total', 'Denuncias',
                            AppColors.primary),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _kpiTile('Pendientes', '$pendientes',
                            'Sin resolver', AppColors.warning),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: _kpiTile('Con descargo', '$conDescargo',
                            'En revisión', AppColors.info),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _kpiTile('Resueltas', '$resueltas',
                            'Cerradas', AppColors.success),
                      ),
                    ],
                  ),
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
        const SizedBox(height: AppSpacing.lg),
        BlocBuilder<SancionesCubit, SancionesState>(
          builder: (context, sState) {
            if (sState is SancionesLoaded) {
              final activas = sState.sanciones.where((s) => s.activa).length;
              final reincidentes =
                  sState.sanciones.where((s) => s.esReincidencia).length;
              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.borderLight),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _kpiTile('Sanciones activas', '$activas',
                          'En vigencia', AppColors.error),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _kpiTile('Reincidentes', '$reincidentes',
                          'Alerta seguridad', AppColors.accent),
                    ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildReglamentoTab() {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        const SectionHeader(
          title: 'Reglamento Oficial UMSA',
          subtitle: 'Monoblock Central · Normativa vigente',
        ),
        const SizedBox(height: AppSpacing.md),
        _reglaCard(
          'Horarios de Uso del Parqueo',
          Icons.schedule,
          [
            'Lunes a Viernes (Docentes y Estudiantes): 06:30 a 22:30',
            'Lunes a Viernes (Administrativos): 06:30 a 20:30',
            'Sábados (Todos): 06:30 a 18:30',
            'Domingos, noches y feriados: Cerrado salvo autorización escrita.',
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _reglaCard(
          'Puertas, Animales y Vehículos',
          Icons.door_sliding_outlined,
          [
            'Puertas habilitadas: Calle Juan José Pérez y Calle Federico Suazo.',
            'Perros guía permitidos; mascotas u otros animales prohibidos.',
            'Prohibido el parqueo de autobuses facultativos en el Monoblock.',
            'Espera dentro del vehículo estacionado: máximo 15 minutos.',
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _reglaCard(
          'Vigencia de Rosetas',
          Icons.badge_outlined,
          [
            '1er Semestre: 1 de enero al 30 de junio (improrrogable).',
            '2do Semestre: 1 de julio al 31 de diciembre (improrrogable).',
            'Asociación estricta: 1 roseta = 1 vehículo con foto de matrícula.',
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        const Text(
          'Infracciones Tipificadas (a–i)',
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: AppSpacing.sm),
        ...AppConstants.catalogoInfracciones.map(
          (inf) => Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              border: Border.all(color: AppColors.borderLight),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    StatusPill(
                      label: 'Inciso ${inf['codigo']})',
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        inf['titulo']!,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  inf['detalle']!,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _kpiTile(String title, String value, String sub, Color color) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
          Text(
            sub,
            style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _reglaCard(String title, IconData icon, List<String> lines) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.primary),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ...lines.map(
            (l) => Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('• ',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  Expanded(
                    child: Text(
                      l,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
