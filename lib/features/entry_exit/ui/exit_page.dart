import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/schedule_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/exit_cubit.dart';
import '../logic/exit_state.dart';

class ExitPage extends StatefulWidget {
  const ExitPage({super.key});

  @override
  State<ExitPage> createState() => _ExitPageState();
}

class _ExitPageState extends State<ExitPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();
  DateTime _fechaHoraSalida = DateTime.now();

  @override
  void dispose() {
    _placaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _fechaHoraSalida,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaHoraSalida),
    );
    if (time == null || !mounted) return;
    setState(() {
      _fechaHoraSalida =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<ExitCubit>().registerExit(
          _placaCtrl.text.trim(),
          fechaHoraSalida: _fechaHoraSalida,
        );
  }

  @override
  Widget build(BuildContext context) {
    final schedule = ScheduleHelper.evaluate(at: _fechaHoraSalida);

    return BlocConsumer<ExitCubit, ExitState>(
      listener: (context, state) {
        if (state is ExitRegistered) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Salida registrada para ${state.placa} · ${DateFormatter.dateTime(_fechaHoraSalida)}',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          _placaCtrl.clear();
          setState(() => _fechaHoraSalida = DateTime.now());
        }
        if (state is ExitError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const SectionHeader(
              title: 'Registrar Salida',
              subtitle: 'Registra fecha y hora de salida y libera espacio (-1)',
            ),
            const SizedBox(height: AppSpacing.md),
            if (schedule.esNocturnoOFeriado)
              Container(
                margin: const EdgeInsets.only(bottom: AppSpacing.md),
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.warning),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.nights_stay_outlined, color: AppColors.warning),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Alerta de horario nocturno/feriado: si el vehículo permaneció sin autorización escrita, corresponde amonestación (Art. 4d).',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            Form(
              key: _formKey,
              child: Column(
                children: [
                  AppTextField(
                    label: 'Placa del vehículo *',
                    hint: 'Ej: 1234ABC',
                    controller: _placaCtrl,
                    prefixIcon: Icons.pin_outlined,
                    validator: Validators.placa,
                    inputFormatters: [
                      AppInputFormatters.placa,
                      AppInputFormatters.maxLength(10),
                    ],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  InkWell(
                    onTap: _pickDateTime,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Fecha y hora de salida *',
                        prefixIcon: Icon(Icons.access_time),
                        suffixIcon: Icon(Icons.edit_calendar_outlined),
                      ),
                      child: Text(
                        DateFormatter.dateTime(_fechaHoraSalida),
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppButton(
              label: 'Registrar salida (-1 ocupación)',
              icon: Icons.logout,
              loading: state is ExitLoading,
              onPressed: state is ExitLoading ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (state is ExitLoading)
              const LoadingIndicator(message: 'Registrando salida...')
            else if (state is ExitRegistered)
              _successCard(state.placa, schedule.esNocturnoOFeriado)
            else if (state is ExitError)
              ErrorView(message: state.message, onRetry: _submit)
            else
              const EmptyView(
                message:
                    'Ingresa la placa del vehículo que abandona el predio',
                icon: Icons.logout,
              ),
          ],
        );
      },
    );
  }

  Widget _successCard(String placa, bool fueraHorario) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.success.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.success, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.check_circle,
                  color: AppColors.success, size: 32),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  'Salida registrada para $placa (${DateFormatter.dateTime(_fechaHoraSalida)})',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ),
            ],
          ),
          if (fueraHorario) ...[
            const SizedBox(height: 8),
            const Text(
              'Observación generada: Salida registrada fuera de horario habitual.',
              style: TextStyle(fontSize: 12, color: AppColors.warning),
            ),
          ],
        ],
      ),
    );
  }
}
