import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/areas_cubit.dart';
import '../logic/areas_state.dart';
import '../models/area.dart';
import 'widgets/area_card.dart';

class AvailabilityPage extends StatefulWidget {
  const AvailabilityPage({super.key});

  @override
  State<AvailabilityPage> createState() => _AvailabilityPageState();
}

class _AvailabilityPageState extends State<AvailabilityPage> {
  @override
  void initState() {
    super.initState();
    context.read<AreasCubit>().startAutoRefresh();
  }

  @override
  void dispose() {
    context.read<AreasCubit>().stopAutoRefresh();
    super.dispose();
  }

  Future<void> _editAforo(Area area) async {
    final ctrl = TextEditingController(text: '${area.aforoMaximo}');
    final formKey = GlobalKey<FormState>();

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.lg,
          right: AppSpacing.lg,
          top: AppSpacing.lg,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
        ),
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Configurar aforo · Área ${area.codigo}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                area.nombre,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppTextField(
                label: 'Aforo máximo de espacios',
                controller: ctrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.local_parking,
                inputFormatters: [
                  AppInputFormatters.soloNumeros,
                  AppInputFormatters.maxLength(3),
                ],
                validator: (v) {
                  final n = int.tryParse(v?.trim() ?? '');
                  if (n == null || n < 1) return 'Ingresa un número mayor a 0';
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Guardar aforo',
                icon: Icons.save_outlined,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final ok = await context.read<AreasCubit>().updateAforo(
                        area.areaId,
                        int.parse(ctrl.text.trim()),
                      );
                  if (ctx.mounted) Navigator.pop(ctx, ok);
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Aforo de Área ${area.codigo} actualizado'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final isAdminSistema = auth is AuthAuthenticated &&
        auth.user.rol == AppConstants.roleAdminSistema;

    return BlocBuilder<AreasCubit, AreasState>(
      builder: (context, state) {
        if (state is AreasLoading) {
          return const LoadingIndicator(message: 'Cargando áreas...');
        }
        if (state is AreasError) {
          return ErrorView(
            message: state.message,
            onRetry: () => context.read<AreasCubit>().load(),
          );
        }
        if (state is AreasLoaded) {
          final totalDisponibles = state.areas
              .fold<int>(0, (sum, a) => sum + a.espaciosDisponibles);
          final totalAforo =
              state.areas.fold<int>(0, (sum, a) => sum + a.aforoMaximo);

          return RefreshIndicator(
            onRefresh: () => context.read<AreasCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _headerTotal(totalDisponibles, totalAforo),
                const SizedBox(height: AppSpacing.md),
                _priorityBanner(),
                const SizedBox(height: AppSpacing.lg),
                SectionHeader(
                  title: 'Áreas de Parqueo (A, B, C, D y Segundo Patio)',
                  subtitle: 'Actualización automática cada 15 segundos',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => context.read<AreasCubit>().load(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                ...state.areas.map(
                  (a) => Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: AreaCard(
                      area: a,
                      onEditAforo:
                          isAdminSistema ? () => _editAforo(a) : null,
                    ),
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

  Widget _headerTotal(int disponibles, int total) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primaryDark, AppColors.primary],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.local_parking,
                size: 32, color: Colors.white),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Espacios disponibles en tiempo real',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '$disponibles de $total lugares',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _priorityBanner() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.info.withValues(alpha: 0.25)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, size: 18, color: AppColors.info),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Prioridad: Áreas A/B/D para oficiales y autoridades · B y C para particulares solo si hay cupo · D parqueo temporal · Segundo Patio para motos y cuadratrax.',
              style: TextStyle(fontSize: 11.5, color: AppColors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
