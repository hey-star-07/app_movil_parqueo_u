import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../logic/denuncias_cubit.dart';
import '../logic/denuncias_state.dart';
import '../models/tipo_infraccion.dart';

class DenunciaFormPage extends StatefulWidget {
  const DenunciaFormPage({super.key});

  @override
  State<DenunciaFormPage> createState() => _DenunciaFormPageState();
}

class _DenunciaFormPageState extends State<DenunciaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _placaCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  List<TipoInfraccion> _tipos = [];
  TipoInfraccion? _selectedTipo;

  @override
  void initState() {
    super.initState();
    _loadTipos();
  }

  Future<void> _loadTipos() async {
    final cubit = context.read<DenunciasCubit>();
    await cubit.loadTipos();
    if (!mounted) return;
    final state = cubit.state;
    if (state is TiposInfraccionLoaded) {
      setState(() {
        _tipos = state.tipos;
        _selectedTipo = _tipos.isNotEmpty ? _tipos.first : null;
      });
    }
  }

  @override
  void dispose() {
    _placaCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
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
    context.read<DenunciasCubit>().create(
          tipoInfraccionId: _selectedTipo!.tipoInfraccionId,
          descripcion: _descCtrl.text.trim(),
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
                content: Text('Denuncia registrada correctamente'),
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
                  label: 'Placa del vehículo (opcional)',
                  hint: 'Ej: 1234ABC',
                  controller: _placaCtrl,
                  prefixIcon: Icons.pin_outlined,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return Validators.placa(v);
                  },
                  inputFormatters: [
                    AppInputFormatters.placa,
                    AppInputFormatters.maxLength(10),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  initialValue: _selectedTipo?.tipoInfraccionId,
                  decoration: const InputDecoration(
                    labelText: 'Inciso de infracción (a–i) *',
                    prefixIcon: Icon(Icons.gavel_outlined),
                  ),
                  items: _tipos
                      .map(
                        (t) => DropdownMenuItem(
                          value: t.tipoInfraccionId,
                          child: Text(
                            '${t.codigo}) ${t.descripcion}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v == null) return;
                    setState(() {
                      _selectedTipo = _tipos.firstWhere(
                        (t) => t.tipoInfraccionId == v,
                      );
                    });
                  },
                  validator: (v) =>
                      v == null ? 'Selecciona un inciso' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Detalle de la denuncia *',
                  hint: 'Describe la infracción observada...',
                  controller: _descCtrl,
                  maxLines: 4,
                  validator: (v) => Validators.descripcion(
                    v,
                    field: 'Detalle',
                    min: 5,
                    max: 500,
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Registrar denuncia',
                  icon: Icons.report,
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