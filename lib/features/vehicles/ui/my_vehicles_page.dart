import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/photo_capture_widget.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/vehicles_cubit.dart';
import '../logic/vehicles_state.dart';
import '../models/vehicle.dart';
import 'widgets/vehicle_card.dart';

class MyVehiclesPage extends StatefulWidget {
  const MyVehiclesPage({super.key});

  @override
  State<MyVehiclesPage> createState() => _MyVehiclesPageState();
}

class _MyVehiclesPageState extends State<MyVehiclesPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final auth = context.read<AuthCubit>().state;
    if (auth is AuthAuthenticated) {
      context.read<VehiclesCubit>().loadByUser(auth.user.usuarioId);
    }
  }

  Future<void> _openPhotoModal(Vehicle vehicle) async {
    String? newPhoto = vehicle.fotoUrl;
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
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Foto de mi vehículo (${vehicle.placa})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'Toma una foto con tu cámara o selecciona una imagen de tu celular mostrando claramente la matrícula.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
            const SizedBox(height: AppSpacing.lg),
            PhotoCaptureWidget(
              title: 'Fotografía mostrando matrícula',
              subtitle: 'Auto, moto o cuadratrax asignado a tu roseta',
              initialValue: newPhoto,
              placaReferencia: vehicle.placa,
              onChanged: (v) => newPhoto = v,
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Guardar fotografía',
              icon: Icons.save_outlined,
              onPressed: () {
                if (newPhoto == null || newPhoto!.isEmpty) return;
                Navigator.pop(ctx, true);
              },
            ),
          ],
        ),
      ),
    );

    if (saved == true && newPhoto != null && mounted) {
      final auth = context.read<AuthCubit>().state;
      if (auth is AuthAuthenticated) {
        await context.read<VehiclesCubit>().uploadPhoto(
              vehiculoId: vehicle.vehiculoId,
              usuarioId: auth.user.usuarioId,
              fotoUrl: newPhoto!,
              placa: vehicle.placa,
            );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Fotografía del vehículo actualizada'),
              backgroundColor: AppColors.success,
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VehiclesCubit, VehiclesState>(
      builder: (context, state) {
        if (state is VehiclesLoading) {
          return const LoadingIndicator(message: 'Cargando mi vehículo...');
        }
        if (state is VehiclesError) {
          return ErrorView(message: state.message, onRetry: _load);
        }
        if (state is VehiclesLoaded) {
          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SectionHeader(
                  title: 'Mi Vehículo',
                  subtitle: 'Asociación: 1 roseta = 1 vehículo autorizado',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _load,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.vehicles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: EmptyView(
                      message: 'No tienes vehículo registrado',
                      icon: Icons.directions_car_outlined,
                    ),
                  )
                else
                  ...state.vehicles.map(
                    (v) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: VehicleCard(
                        vehicle: v,
                        onUploadPhoto: () => _openPhotoModal(v),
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
