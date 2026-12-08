import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../logic/vehicles_cubit.dart';
import '../logic/vehicles_state.dart';

class VehicleFormPage extends StatefulWidget {
  const VehicleFormPage({super.key});

  @override
  State<VehicleFormPage> createState() => _VehicleFormPageState();
}

class _VehicleFormPageState extends State<VehicleFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _ciCtrl = TextEditingController();
  final _placaCtrl = TextEditingController();
  final _marcaCtrl = TextEditingController();
  final _modeloCtrl = TextEditingController();
  final _colorCtrl = TextEditingController();
  int _tipoVehiculoId = 1;

  @override
  void dispose() {
    _ciCtrl.dispose();
    _placaCtrl.dispose();
    _marcaCtrl.dispose();
    _modeloCtrl.dispose();
    _colorCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<VehiclesCubit>().create(
          ci: _ciCtrl.text.trim(),
          tipoVehiculoId: _tipoVehiculoId,
          placa: _placaCtrl.text.trim(),
          marca: _marcaCtrl.text.trim(),
          modelo: _modeloCtrl.text.trim(),
          color: _colorCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Vehículo')),
      body: BlocConsumer<VehiclesCubit, VehiclesState>(
        listener: (context, state) {
          if (state is VehicleCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Vehículo #${state.vehiculoId} registrado'),
                backgroundColor: AppColors.success,
              ),
            );
            context.pop();
          } else if (state is VehiclesError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is VehiclesLoading;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                AppTextField(
                  label: 'CI del propietario *',
                  hint: 'Ej: 9876543',
                  controller: _ciCtrl,
                  keyboardType: TextInputType.number,
                  prefixIcon: Icons.badge_outlined,
                  inputFormatters: [
                    AppInputFormatters.soloNumeros,
                    AppInputFormatters.maxLength(10),
                  ],
                  validator: Validators.ci,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  initialValue: _tipoVehiculoId,
                  decoration: const InputDecoration(
                    labelText: 'Tipo de automóvil *',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: AppConstants.tiposVehiculo.entries
                      .map((e) => DropdownMenuItem(
                            value: e.key,
                            child: Text(e.value),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _tipoVehiculoId = v ?? 1),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Placa *',
                  hint: 'Ej: 1234ABC',
                  controller: _placaCtrl,
                  prefixIcon: Icons.pin_outlined,
                  validator: Validators.placa,
                  inputFormatters: [
                    AppInputFormatters.placa,
                    AppInputFormatters.maxLength(10),
                  ],
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Marca *',
                  hint: 'Ej: Toyota',
                  controller: _marcaCtrl,
                  prefixIcon: Icons.directions_car_outlined,
                  validator: (v) => Validators.required(v, field: 'Marca'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Modelo *',
                  hint: 'Ej: Corolla',
                  controller: _modeloCtrl,
                  prefixIcon: Icons.build_outlined,
                  validator: (v) => Validators.required(v, field: 'Modelo'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Color *',
                  hint: 'Ej: Blanco',
                  controller: _colorCtrl,
                  prefixIcon: Icons.palette_outlined,
                  validator: (v) => Validators.required(v, field: 'Color'),
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Registrar vehículo',
                  icon: Icons.save,
                  loading: loading,
                  onPressed: loading ? null : _submit,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
