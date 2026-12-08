import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/loading_indicator.dart';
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
    context.read<DenunciasCubit>().loadAll();
    context.read<SancionesCubit>().loadAll();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Reportes'),
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: [
              Tab(icon: Icon(Icons.bar_chart, size: 18), text: 'Ocupación'),
              Tab(icon: Icon(Icons.report_outlined, size: 18), text: 'Denuncias'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildOcupacionTab(),
            _buildDenunciasTab(),
          ],
        ),
      ),
    );
  }

  Widget _buildOcupacionTab() {
    return RefreshIndicator(
      onRefresh: () async => _loadAll(),
      child: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          BlocBuilder<AreasCubit, AreasState>(
            builder: (context, state) {
              if (state is AreasLoading) {
                return const LoadingIndicator(message: 'Calculando...');
              }
              if (state is AreasLoaded) {
                final totalCap = state.areas
                    .fold<int>(0, (s, a) => s + a.aforoMaximo);
                final totalOcc = state.areas
                    .fold<int>(0, (s, a) => s + a.ocupacionActual);
                final pct = totalCap == 0 ? 0.0 : (totalOcc / totalCap);

                return Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.cardBg,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border:
                            Border.all(color: AppColors.border, width: 1),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _kpiTile(
                              'Ocupación total',
                              '$totalOcc / $totalCap',
                              '${(pct * 100).round()}%',
                              AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child:
                                BlocBuilder<InsideCubit, InsideState>(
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
                        color: AppColors.cardBg,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border:
                            Border.all(color: AppColors.border, width: 1),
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
                              padding: const EdgeInsets.only(
                                  bottom: AppSpacing.md),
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
                                      backgroundColor: AppColors.divider,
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
        BlocBuilder<DenunciasCubit, DenunciasState>(
          builder: (context, dState) {
            if (dState is DenunciasLoading) {
              return const LoadingIndicator(message: 'Cargando...');
            }
            if (dState is DenunciasLoaded) {
              final total = dState.denuncias.length;
              final pendientes = dState.denuncias
                  .where((d) => d.estado == 'REGISTRADA')
                  .length;
              final enRevision = dState.denuncias
                  .where((d) => d.estado == 'EN_REVISION')
                  .length;
              final resueltas = dState.denuncias
                  .where((d) => d.estado == 'RESUELTA')
                  .length;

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
                        child: _kpiTile('En revisión', '$enRevision',
                            'En proceso', AppColors.info),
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
              final activas =
                  sState.sanciones.where((s) => s.activa).length;
              final total = sState.sanciones.length;
              return Container(
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.cardBg,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: AppColors.border, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _kpiTile('Sanciones activas', '$activas',
                          'En vigencia', AppColors.error),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _kpiTile(
                          'Total sanciones', '$total', 'Histórico',
                          AppColors.accent),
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
            style: const TextStyle(
                fontSize: 11, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}