import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/section_header.dart';
import '../../areas/logic/areas_cubit.dart';
import '../../areas/logic/areas_state.dart';
import '../../areas/models/area.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/visitor_cubit.dart';
import '../logic/visitor_state.dart';

class VisitorFormPage extends StatefulWidget {
  const VisitorFormPage({super.key});

  @override
  State<VisitorFormPage> createState() => _VisitorFormPageState();
}

class _VisitorFormPageState extends State<VisitorFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _ciCtrl = TextEditingController();
  final _licenciaCtrl = TextEditingController();
  final _personasCtrl = TextEditingController(text: '1');
  final _motivoCtrl = TextEditingController();
  final _oficinaCtrl = TextEditingController();
  final _placaCtrl = TextEditingController();
  int? _areaId;
  int _duracionHoras = 2;
  DateTime _fechaHoraEntrada = DateTime.now();

  @override
  void initState() {
    super.initState();
    context.read<AreasCubit>().load();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _ciCtrl.dispose();
    _licenciaCtrl.dispose();
    _personasCtrl.dispose();
    _motivoCtrl.dispose();
    _oficinaCtrl.dispose();
    _placaCtrl.dispose();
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
    if (_areaId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un área con cupo disponible'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }
    final auth = context.read<AuthCubit>().state;
    final registradoPor = auth is AuthAuthenticated ? auth.user.usuarioId : 0;

    context.read<VisitorCubit>().register(
          nombre: _nombreCtrl.text.trim(),
          ci: _ciCtrl.text.trim(),
          licencia: _licenciaCtrl.text.trim(),
          numPersonas: int.parse(_personasCtrl.text.trim()),
          motivo: _motivoCtrl.text.trim(),
          oficinaVisita: _oficinaCtrl.text.trim(),
          placa: _placaCtrl.text.trim().toUpperCase(),
          areaId: _areaId!,
          fechaHoraEntrada: _fechaHoraEntrada,
          registradoPor: registradoPor,
          duracionHoras: _duracionHoras,
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VisitorCubit, VisitorState>(
      listener: (context, state) {
        if (state is VisitorRegistered) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.ingresoId == 0
                    ? 'Visitante guardado en modo offline'
                    : 'Pase temporal emitido (Ingreso #${state.ingresoId})',
              ),
              backgroundColor: AppColors.success,
            ),
          );
          _nombreCtrl.clear();
          _ciCtrl.clear();
          _licenciaCtrl.clear();
          _personasCtrl.text = '1';
          _motivoCtrl.clear();
          _oficinaCtrl.clear();
          _placaCtrl.clear();
          setState(() {
            _areaId = null;
            _fechaHoraEntrada = DateTime.now();
          });
          context.read<VisitorCubit>().reset();
        }
        if (state is VisitorError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final loading = state is VisitorLoading;
        return Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const SectionHeader(
                title: 'Pase Temporal · Visitante Autorizado',
                subtitle:
                    'HCU, visitantes internacionales o gestiones momentáneas (prioridad Área D)',
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Nombre completo del visitante *',
                controller: _nombreCtrl,
                prefixIcon: Icons.person_outline,
                validator: (v) => Validators.nombre(v, field: 'Nombre'),
                inputFormatters: [
                  AppInputFormatters.soloLetras,
                  AppInputFormatters.maxLength(150),
                ],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'CI / Documento *',
                controller: _ciCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.badge_outlined,
                validator: Validators.ci,
                inputFormatters: [
                  AppInputFormatters.soloNumeros,
                  AppInputFormatters.maxLength(10),
                ],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Número de licencia de conducir *',
                hint: 'Solo números',
                controller: _licenciaCtrl,
                keyboardType: TextInputType.number,
                prefixIcon: Icons.credit_card_outlined,
                validator: Validators.licencia,
                inputFormatters: [
                  AppInputFormatters.licencia,
                  AppInputFormatters.maxLength(15),
                ],
                textInputAction: TextInputAction.next,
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
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Motivo de visita *',
                hint: 'Ej: Sesión HCU / Reunión institucional',
                controller: _motivoCtrl,
                prefixIcon: Icons.info_outline,
                validator: (v) =>
                    Validators.descripcion(v, field: 'Motivo', min: 3, max: 250),
                inputFormatters: [AppInputFormatters.maxLength(250)],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Persona u oficina que visita *',
                hint: 'Ej: Rectorado / Consejo Universitario',
                controller: _oficinaCtrl,
                prefixIcon: Icons.business_outlined,
                validator: (v) =>
                    Validators.required(v, field: 'Oficina que visita'),
                inputFormatters: [AppInputFormatters.maxLength(150)],
                textInputAction: TextInputAction.next,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Placa del vehículo *',
                hint: 'Ej: 5678DEF',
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
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                initialValue: _duracionHoras,
                decoration: const InputDecoration(
                  labelText: 'Vigencia corta del pase temporal',
                  prefixIcon: Icon(Icons.timer_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1 hora')),
                  DropdownMenuItem(value: 2, child: Text('2 horas')),
                  DropdownMenuItem(
                      value: 4, child: Text('4 horas (Sesión / Evento)')),
                ],
                onChanged: (v) => setState(() => _duracionHoras = v ?? 2),
              ),
              const SizedBox(height: AppSpacing.md),
              BlocBuilder<AreasCubit, AreasState>(
                builder: (context, areasState) {
                  if (areasState is AreasLoaded) {
                    final disponibles = areasState.areas
                        .where((a) => a.espaciosDisponibles > 0)
                        .toList();
                    if (_areaId == null && disponibles.isNotEmpty) {
                      final areaD = disponibles.where((a) => a.codigo == 'D');
                      _areaId = (areaD.isNotEmpty
                              ? areaD.first
                              : disponibles.first)
                          .areaId;
                    }
                    return DropdownButtonFormField<int>(
                      initialValue: _areaId,
                      decoration: const InputDecoration(
                        labelText: 'Área asignada (Sujeto a cupo)',
                        prefixIcon: Icon(Icons.grid_view),
                      ),
                      items: disponibles
                          .map((Area a) => DropdownMenuItem(
                                value: a.areaId,
                                child: Text(
                                  'Área ${a.codigo} · ${a.espaciosDisponibles} libres',
                                ),
                              ))
                          .toList(),
                      onChanged: (v) => setState(() => _areaId = v),
                      validator: (v) =>
                          v == null ? 'No hay áreas con cupo disponible' : null,
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const SizedBox(height: AppSpacing.xl),
              AppButton(
                label: 'Emitir pase temporal y registrar ingreso',
                icon: Icons.person_add,
                loading: loading,
                onPressed: loading ? null : _submit,
              ),
            ],
          ),
        );
      },
    );
  }
}
