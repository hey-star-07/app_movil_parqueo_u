import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../data/entry_exit_repository.dart';
import '../logic/inside_cubit.dart';
import '../logic/inside_state.dart';
import 'widgets/inside_vehicle_tile.dart';

class VehiclesInsidePage extends StatefulWidget {
  const VehiclesInsidePage({super.key});

  @override
  State<VehiclesInsidePage> createState() => _VehiclesInsidePageState();
}

class _VehiclesInsidePageState extends State<VehiclesInsidePage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<InsideCubit>().startAutoRefresh();
  }

  @override
  void dispose() {
    context.read<InsideCubit>().stopAutoRefresh();
    super.dispose();
  }

  Future<void> _quickExit(String placa) async {
    final ahora = DateTime.now();
    final ok = await ConfirmDialog.show(
      context,
      title: 'Confirmar salida',
      message:
          '¿Registrar la salida del vehículo con placa $placa a las ${DateFormatter.dateTime(ahora)}?',
      confirmLabel: 'Registrar salida',
    );
    if (!ok || !mounted) return;
    try {
      await getIt<EntryExitRepository>()
          .registerExit(placa, fechaHoraSalida: ahora);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Salida registrada para $placa (${DateFormatter.dateTime(ahora)})',
          ),
          backgroundColor: AppColors.success,
        ),
      );
      context.read<InsideCubit>().load();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final canRegisterExit = auth is AuthAuthenticated &&
        (auth.user.rol == AppConstants.roleAdminParqueo ||
            auth.user.rol == AppConstants.roleAdminSistema);

    return BlocBuilder<InsideCubit, InsideState>(
      builder: (context, state) {
        if (state is InsideLoading) {
          return const LoadingIndicator(message: 'Cargando vehículos...');
        }
        if (state is InsideError) {
          return ErrorView(
            message: state.message,
            onRetry: () => context.read<InsideCubit>().load(),
          );
        }
        if (state is InsideLoaded) {
          final filtered = state.entries.where((e) {
            final q = _query.trim().toLowerCase();
            return q.isEmpty ||
                (e.placa?.toLowerCase().contains(q) ?? false) ||
                e.conductor.toLowerCase().contains(q) ||
                (e.area?.toLowerCase().contains(q) ?? false);
          }).toList();

          return RefreshIndicator(
            onRefresh: () => context.read<InsideCubit>().load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SectionHeader(
                  title: 'Vehículos actualmente dentro',
                  subtitle:
                      '${state.entries.length} vehículos dentro del Monoblock Central',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () => context.read<InsideCubit>().load(),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Filtrar por placa, conductor o área...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: EmptyView(
                      message: 'No hay vehículos dentro del parqueo',
                      icon: Icons.local_parking,
                    ),
                  )
                else
                  ...filtered.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: InsideVehicleTile(
                        entry: e,
                        onRegisterExit: canRegisterExit && e.placa != null
                            ? () => _quickExit(e.placa!)
                            : null,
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
}
