import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/rosetas_cubit.dart';
import '../logic/rosetas_state.dart';
import 'widgets/roseta_card.dart';

class MyRosetaPage extends StatefulWidget {
  const MyRosetaPage({super.key});

  @override
  State<MyRosetaPage> createState() => _MyRosetaPageState();
}

class _MyRosetaPageState extends State<MyRosetaPage> {
  @override
  void initState() {
    super.initState();
    context.read<RosetasCubit>().loadMine();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RosetasCubit, RosetasState>(
      builder: (context, state) {
        if (state is RosetasLoading) {
          return const LoadingIndicator(message: 'Cargando roseta...');
        }
        if (state is RosetasError) {
          return ErrorView(
            message: state.message,
            onRetry: () => context.read<RosetasCubit>().loadMine(),
          );
        }
        if (state is RosetasLoaded) {
          return RefreshIndicator(
            onRefresh: () => context.read<RosetasCubit>().loadMine(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SectionHeader(
                  title: 'Mi Roseta Autorizada',
                  subtitle:
                      'Solo consulta · Vigencia semestral (1 ene–30 jun / 1 jul–31 dic)',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => context.read<RosetasCubit>().loadMine(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    border:
                        Border.all(color: AppColors.info.withValues(alpha: 0.25)),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.info_outline, size: 18, color: AppColors.info),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Tu roseta es registrada por Administración del Sistema junto a tu correo y vehículo en lista blanca (no requiere trámites ni cobros en la app).',
                          style: TextStyle(fontSize: 11.5),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (state.rosetas.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: EmptyView(
                      message: 'No tienes roseta registrada actualmente',
                      icon: Icons.badge_outlined,
                    ),
                  )
                else
                  ...state.rosetas.map(
                    (r) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                      child: RosetaCard(roseta: r),
                    ),
                  ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
