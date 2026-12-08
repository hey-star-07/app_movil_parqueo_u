import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/role_guard.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/vehicles_cubit.dart';
import '../logic/vehicles_state.dart';
import 'widgets/vehicle_card.dart';

class VehicleSearchPage extends StatefulWidget {
  const VehicleSearchPage({super.key});

  @override
  State<VehicleSearchPage> createState() => _VehicleSearchPageState();
}

class _VehicleSearchPageState extends State<VehicleSearchPage> {
  final _placaCtrl = TextEditingController();
  String _query = '';

  @override
  void initState() {
    super.initState();
    // Cargar de entrada la lista de vehículos registrados
    context.read<VehiclesCubit>().loadAll();
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    super.dispose();
  }

  void _searchExact() {
    FocusScope.of(context).unfocus();
    final p = _placaCtrl.text.trim();
    if (p.isEmpty) {
      context.read<VehiclesCubit>().loadAll();
    } else {
      context.read<VehiclesCubit>().searchByPlate(p);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final isAdmin = auth is AuthAuthenticated &&
        auth.user.rol == AppConstants.roleAdminSistema;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader(
                title: 'Vehículos Registrados',
                subtitle: 'Búsqueda instantánea por placa, marca o propietario',
                trailing: IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: () {
                    _placaCtrl.clear();
                    setState(() => _query = '');
                    context.read<VehiclesCubit>().loadAll();
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _placaCtrl,
                      inputFormatters: [AppInputFormatters.maxLength(30)],
                      decoration: const InputDecoration(
                        hintText:
                            'Buscar al instante por placa, propietario o marca...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) {
                        setState(() => _query = v);
                      },
                      onSubmitted: (_) => _searchExact(),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Expanded(
                child: BlocBuilder<VehiclesCubit, VehiclesState>(
                  builder: (context, state) {
                    if (state is VehiclesLoading) {
                      return const LoadingIndicator(
                          message: 'Cargando vehículos...');
                    }
                    if (state is VehicleFound) {
                      return SingleChildScrollView(
                        padding: const EdgeInsets.only(bottom: 88),
                        child: VehicleCard(vehicle: state.vehicle),
                      );
                    }
                    if (state is VehicleNotFound) {
                      return EmptyView(
                        message:
                            'No se encontró vehículo con placa ${state.placa}',
                        icon: Icons.search_off,
                      );
                    }
                    if (state is VehiclesLoaded) {
                      final q = _query.trim().toLowerCase();
                      final filtered = state.vehicles.where((v) {
                        return q.isEmpty ||
                            v.placa.toLowerCase().contains(q) ||
                            (v.propietario?.toLowerCase().contains(q) ??
                                false) ||
                            (v.marca?.toLowerCase().contains(q) ?? false) ||
                            (v.modelo?.toLowerCase().contains(q) ?? false) ||
                            (v.color?.toLowerCase().contains(q) ?? false);
                      }).toList();

                      if (filtered.isEmpty) {
                        return const EmptyView(
                          message: 'No hay vehículos que coincidan',
                          icon: Icons.directions_car_outlined,
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () =>
                            context.read<VehiclesCubit>().loadAll(),
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 88),
                          itemCount: filtered.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: AppSpacing.md),
                          itemBuilder: (_, i) {
                            final v = filtered[i];
                            return VehicleCard(
                              vehicle: v,
                              onToggleStatus: isAdmin
                                  ? () => context
                                      .read<VehiclesCubit>()
                                      .toggleStatus(v.vehiculoId, !v.activo)
                                  : null,
                            );
                          },
                        ),
                      );
                    }
                    if (state is VehiclesError) {
                      return ErrorView(
                        message: state.message,
                        onRetry: () => context.read<VehiclesCubit>().loadAll(),
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
        RoleGuard(
          roles: const [AppConstants.roleAdminSistema],
          child: Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: FloatingActionButton.extended(
              onPressed: () async {
                await context.push('/admin/vehicles/new');
                if (context.mounted) {
                  context.read<VehiclesCubit>().loadAll();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Registrar vehículo'),
            ),
          ),
        ),
      ],
    );
  }
}
