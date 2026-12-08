import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/input_formatters.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../logic/entry_cubit.dart';
import '../../logic/entry_state.dart';
import '../../models/validation_result.dart';

class EntryForm extends StatefulWidget {
  final ValidationResult validation;
  final int registradoPor;
  final void Function(int numPersonas, DateTime fechaHoraEntrada) onRegister;

  const EntryForm({
    super.key,
    required this.validation,
    required this.registradoPor,
    required this.onRegister,
  });

  @override
  State<EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends State<EntryForm> {
  final _formKey = GlobalKey<FormState>();
  final _personasCtrl = TextEditingController(text: '1');
  DateTime _fechaHoraEntrada = DateTime.now();

  @override
  void dispose() {
    _personasCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _fechaHoraEntrada,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_fechaHoraEntrada),
    );
    if (time == null || !mounted) return;
    setState(() {
      _fechaHoraEntrada =
          DateTime(date.year, date.month, date.day, time.hour, time.minute);
    });
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    widget.onRegister(int.parse(_personasCtrl.text.trim()), _fechaHoraEntrada);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Registro de Ingreso (Usuario Autorizado)',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Cantidad de personas a bordo *',
              controller: _personasCtrl,
              keyboardType: TextInputType.number,
              prefixIcon: Icons.people_outline,
              validator: Validators.numPersonas,
              inputFormatters: [
                AppInputFormatters.soloNumeros,
                AppInputFormatters.maxLength(2),
              ],
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: AppSpacing.md),
            InkWell(
              onTap: _pickDateTime,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Fecha y hora de entrada *',
                  prefixIcon: Icon(Icons.access_time),
                  suffixIcon: Icon(Icons.edit_calendar_outlined),
                ),
                child: Text(
                  DateFormatter.dateTime(_fechaHoraEntrada),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            BlocBuilder<EntryCubit, EntryState>(
              builder: (context, state) {
                final loading = state is EntryLoading;
                return AppButton(
                  label: 'Registrar ingreso (+1 ocupación)',
                  icon: Icons.login,
                  loading: loading,
                  onPressed: loading ? null : _submit,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
