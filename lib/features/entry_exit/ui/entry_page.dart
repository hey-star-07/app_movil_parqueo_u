import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/di/dependency_injection.dart';
import '../../../core/network/offline_queue_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../areas/logic/areas_cubit.dart';
import '../../areas/logic/areas_state.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../data/entry_exit_repository.dart';
import '../logic/entry_cubit.dart';
import '../logic/entry_state.dart';
import '../models/validation_result.dart';
import 'widgets/entry_form.dart';
import 'widgets/validation_result_card.dart';

class EntryPage extends StatefulWidget {
  const EntryPage({super.key});

  @override
  State<EntryPage> createState() => _EntryPageState();
}

class _EntryPageState extends State<EntryPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();
  int _pendingSync = 0;

  @override
  void initState() {
    super.initState();
    _loadQueue();
    context.read<AreasCubit>().load();
  }

  Future<void> _loadQueue() async {
    final pending = await getIt<OfflineQueueService>().getPending();
    if (!mounted) return;
    setState(() => _pendingSync = pending.length);
  }

  Future<void> _syncOffline() async {
    final count = await getIt<EntryExitRepository>().syncOfflineQueue();
    await _loadQueue();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Se sincronizaron $count registros offline'
              : 'No se pudieron sincronizar registros (revisa conexión)',
        ),
        backgroundColor: count > 0 ? AppColors.success : AppColors.warning,
      ),
    );
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    super.dispose();
  }

  void _search() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<EntryCubit>().validatePlate(_placaCtrl.text.trim());
    context.read<AreasCubit>().load();
  }

  Future<void> _reportIrregularity(String placa) async {
    String tipo = 'SIN_ROSETA';
    final detalleCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Reportar irregularidad ($placa)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: tipo,
                decoration: const InputDecoration(labelText: 'Tipo de alerta'),
                items: const [
                  DropdownMenuItem(
                      value: 'SIN_ROSETA', child: Text('Ingreso sin roseta')),
                  DropdownMenuItem(
                      value: 'SOBORNO', child: Text('Intento de soborno')),
                  DropdownMenuItem(
                      value: 'FUERZA', child: Text('Uso de la fuerza')),
                  DropdownMenuItem(
                      value: 'ROSETA_FALSA',
                      child: Text('Posible falsificación de roseta')),
                ],
                onChanged: (v) =>
                    setDialogState(() => tipo = v ?? 'SIN_ROSETA'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: detalleCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observación para supervisión',
                  hintText: 'Describe lo sucedido...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              style:
                  ElevatedButton.styleFrom(backgroundColor: AppColors.error),
              child: const Text('Registrar alerta'),
            ),
          ],
        ),
      ),
    );

    if (ok == true && mounted) {
      final auth = context.read<AuthCubit>().state;
      final userId = auth is AuthAuthenticated ? auth.user.usuarioId : 0;
      await context.read<EntryCubit>().reportIncident(
            placa: placa,
            tipoIrregularidad: tipo,
            detalle: detalleCtrl.text.trim().isEmpty
                ? 'Irregularidad reportada en control de ingreso'
                : detalleCtrl.text.trim(),
            reportadoPor: userId,
          );
      await _loadQueue();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Alerta registrada y enviada a supervisión'),
            backgroundColor: AppColors.warning,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EntryCubit, EntryState>(
      listener: (context, state) async {
        if (state is EntryRegistered) {
          await _loadQueue();
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.ingresoId == 0
                  ? 'Ingreso de ${state.placa} guardado offline'
                  : 'Ingreso #${state.ingresoId} registrado para ${state.placa}'),
              backgroundColor: AppColors.success,
            ),
          );
          _placaCtrl.clear();
          context.read<EntryCubit>().reset();
        }
        if (state is EntryError) {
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
              title: 'Control de Ingreso',
              subtitle: 'Valida placa, roseta, sanciones, denuncias y horario',
            ),
            if (_pendingSync > 0) ...[
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.warning.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  border: Border.all(color: AppColors.warning),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.cloud_off, color: AppColors.warning),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '$_pendingSync operaciones offline pendientes de sincronizar',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _syncOffline,
                      child: const Text('Sincronizar'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Form(
              key: _formKey,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: AppTextField(
                      label: 'Placa del vehículo',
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
                      onPressed: state is EntryLoading ? null : _search,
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
            if (state is EntryLoading)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 32),
                child: LoadingIndicator(message: 'Validando vehículo...'),
              )
            else if (state is EntryValidated)
              _buildValidated(context, state.validation)
            else if (state is EntryError)
              ErrorView(message: state.message, onRetry: _search)
            else
              const EmptyView(
                message:
                    'Ingresa una placa para validar su ficha completa y registrar el ingreso',
                icon: Icons.login,
              ),
          ],
        );
      },
    );
  }

  Widget _buildValidated(BuildContext context, ValidationResult v) {
    if (!v.autorizado) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValidationResultCard(validation: v),
          if (v.cupoDisponible <= 0)
            BlocBuilder<AreasCubit, AreasState>(
              builder: (context, areasState) {
                if (areasState is AreasLoaded) {
                  final alternativas = areasState.areas
                      .where((a) => a.espaciosDisponibles > 0)
                      .toList();
                  if (alternativas.isNotEmpty) {
                    return Container(
                      margin: const EdgeInsets.only(top: AppSpacing.md),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.info.withValues(alpha: 0.1),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        border: Border.all(color: AppColors.info),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Áreas alternativas con cupo disponible:',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: alternativas
                                .map((a) => Chip(
                                      label: Text(
                                        'Área ${a.codigo} (${a.espaciosDisponibles} libres)',
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    );
                  }
                }
                return const SizedBox.shrink();
              },
            ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Reportar irregularidad en control',
            icon: Icons.warning_amber_rounded,
            color: AppColors.accent,
            onPressed: () => _reportIrregularity(v.placa),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppButton(
            label: 'Nueva búsqueda',
            outlined: true,
            icon: Icons.refresh,
            onPressed: () => context.read<EntryCubit>().reset(),
          ),
        ],
      );
    }

    final auth = context.read<AuthCubit>().state;
    final registradoPor = auth is AuthAuthenticated ? auth.user.usuarioId : 0;

    return Column(
      children: [
        ValidationResultCard(validation: v),
        const SizedBox(height: AppSpacing.lg),
        EntryForm(
          validation: v,
          registradoPor: registradoPor,
          onRegister: (numPersonas, fechaHoraEntrada) {
            context.read<EntryCubit>().registerEntry(
                  placa: v.placa,
                  areaId: v.areaId!,
                  conductor: v.nombreUsuario ?? 'Usuario autorizado',
                  licencia: v.licenciaUsuario ?? 'REGISTRADA',
                  numPersonas: numPersonas,
                  fechaHoraEntrada: fechaHoraEntrada,
                  registradoPor: registradoPor,
                );
          },
        ),
      ],
    );
  }
}
