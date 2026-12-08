import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/denuncias_cubit.dart';
import '../logic/denuncias_state.dart';
import '../models/tipo_infraccion.dart';
import 'widgets/photo_capture_widget.dart';

class DenunciaFormPage extends StatefulWidget {
  const DenunciaFormPage({super.key});

  @override
  State<DenunciaFormPage> createState() => _DenunciaFormPageState();
}

class _DenunciaFormPageState extends State<DenunciaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();
  final _ubicacionCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  late List<TipoInfraccion> _tipos;
  TipoInfraccion? _selectedTipo;
  String? _fotoUrl;

  @override
  void initState() {
    super.initState();
    _tipos = TipoInfraccion.catalogoOficial;
    _loadTipos();
  }

  Future<void> _loadTipos() async {
    await context.read<DenunciasCubit>().loadTipos();
    if (!mounted) return;
    final list = context.read<DenunciasCubit>().tipos;
    if (list.isNotEmpty) {
      setState(() => _tipos = list);
    }
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    _ubicacionCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _openIncisoPicker() async {
    final chosen = await showModalBottomSheet<TipoInfraccion>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.78,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'Seleccionar Denuncia (Incisos a–i)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                controller: scrollCtrl,
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _tipos.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (_, i) {
                  final t = _tipos[i];
                  final selected =
                      _selectedTipo?.tipoInfraccionId == t.tipoInfraccionId;
                  return InkWell(
                    onTap: () => Navigator.pop(ctx, t),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.primary.withValues(alpha: 0.08)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.primary
                              : AppColors.borderLight,
                          width: selected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Inciso ${t.codigo}) ${t.nombre}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            t.descripcion,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          if (t.sancionSugerida != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Sanción: ${t.sancionSugerida}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.amber.shade900,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
    if (chosen != null && mounted) {
      setState(() => _selectedTipo = chosen);
    }
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (_selectedTipo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona el inciso de denuncia (a–i)'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final auth = context.read<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.usuarioId : 0;

    context.read<DenunciasCubit>().create(
          placa: _placaCtrl.text.trim(),
          tipoInfraccionId: _selectedTipo!.tipoInfraccionId,
          codigoInfraccion: _selectedTipo!.codigo,
          descripcion: _descCtrl.text.trim(),
          reportadoPor: userId,
          fotoUrl: _fotoUrl,
          ubicacion: _ubicacionCtrl.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nueva Denuncia')),
      body: BlocConsumer<DenunciasCubit, DenunciasState>(
        listener: (context, state) {
          if (state is DenunciaCreated) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Denuncia emitida y notificada al usuario'),
                backgroundColor: AppColors.success,
              ),
            );
            context.pop();
          } else if (state is DenunciasError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is DenunciasLoading;
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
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
                ),
                const SizedBox(height: AppSpacing.md),
                // Selector con detalle visible al elegir
                InkWell(
                  onTap: _openIncisoPicker,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Denuncia (Incisos a–i) *',
                      prefixIcon: Icon(Icons.gavel_outlined),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    child: _selectedTipo == null
                        ? const Text(
                            'Toca para ver el detalle y elegir un inciso...',
                            style: TextStyle(color: AppColors.textSecondary),
                          )
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_selectedTipo!.codigo}) ${_selectedTipo!.nombre}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _selectedTipo!.descripcion,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Ubicación *',
                  hint: 'Ej: Patio Principal - Curva Área C',
                  controller: _ubicacionCtrl,
                  prefixIcon: Icons.location_on_outlined,
                  validator: (v) =>
                      Validators.required(v, field: 'Ubicación'),
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Detalle de observación / denuncia *',
                  hint: 'Describe la infracción observada...',
                  controller: _descCtrl,
                  maxLines: 3,
                  validator: (v) => Validators.descripcion(
                    v,
                    field: 'Detalle de observación',
                    min: 5,
                    max: 400,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                PhotoCaptureWidget(
                  title: 'Evidencia fotográfica (opcional)',
                  subtitle: 'Toma una foto o adjunta desde tu celular',
                  placaReferencia: _placaCtrl.text,
                  onChanged: (v) => _fotoUrl = v,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Emitir denuncia oficial',
                  icon: Icons.report,
                  color: AppColors.accent,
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
