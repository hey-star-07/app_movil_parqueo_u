import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/role_guard.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/vehicles_cubit.dart';
import '../logic/vehicles_state.dart';
import 'widgets/vehicle_card.dart';

class VehicleSearchPage extends StatefulWidget {
  const VehicleSearchPage({super.key});

  @override
  State<VehicleSearchPage> createState() => _VehicleSearchPageState();
}

class _VehicleSearchPageState extends State<VehicleSearchPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();

  @override
  void dispose() {
    _placaCtrl.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<VehiclesCubit>().searchByPlate(_placaCtrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SectionHeader(
                title: 'Consulta de vehículos',
                subtitle: 'Busca por placa para ver propietario, tipo y foto',
              ),
              const SizedBox(height: AppSpacing.md),
              Form(
                key: _formKey,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        label: 'Placa',
                        hint: 'Ej: 1234ABC',
                        controller: _placaCtrl,
                        prefixIcon: Icons.pin_outlined,
                        validator: Validators.placa,
                        inputFormatters: [
                          AppInputFormatters.placa,
                          AppInputFormatters.maxLength(10),
                        ],
                        textInputAction: TextInputAction.search,
                        onFieldSubmitted: (_) => _search(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    SizedBox(
                      height: 52,
                      child: ElevatedButton(
                        onPressed: _search,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(56, 52),
                        ),
                        child: const Icon(Icons.search),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Expanded(
                child: BlocBuilder<VehiclesCubit, VehiclesState>(
                  builder: (context, state) {
                    if (state is VehiclesLoading) {
                      return const LoadingIndicator(message: 'Buscando...');
                    }
                    if (state is VehicleFound) {
                      return SingleChildScrollView(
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
                    if (state is VehiclesError) {
                      return ErrorView(message: state.message);
                    }
                    return const EmptyView(
                      message: 'Ingresa una placa para consultar su ficha',
                      icon: Icons.directions_car_outlined,
                    );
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
              onPressed: () => context.push('/admin/vehicles/new'),
              icon: const Icon(Icons.add),
              label: const Text('Registrar vehículo'),
            ),
          ),
        ),
      ],
    );
  }
}
