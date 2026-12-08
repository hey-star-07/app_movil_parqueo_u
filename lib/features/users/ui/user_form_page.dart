import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../logic/users_cubit.dart';
import '../logic/users_state.dart';

class UserFormPage extends StatefulWidget {
  const UserFormPage({super.key});

  @override
  State<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends State<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _apellidoCtrl = TextEditingController();
  final _ciCtrl = TextEditingController();
  final _correoCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _pass2Ctrl = TextEditingController();
  final _licenciaCtrl = TextEditingController();

  int _rolId = 2; // USER por defecto
  String _cargo = AppConstants.tipoEstudiante;
  String _areaCodigo = 'C';
  String _estadoRoseta = 'VIGENTE';
  DateTime _vigenciaInicio = DateTime(DateTime.now().year, 1, 1);
  DateTime _vigenciaFin = DateTime(DateTime.now().year, 12, 31);

  final int _listaBlancaId = 1;
  final int _estadoId = 1; // ACTIVO
  bool _obscure1 = true;
  bool _obscure2 = true;
  bool _saving = false;

  bool get _esRolUser => _rolId == 2;

  int get _tipoUsuarioIdFromCargo {
    switch (_cargo) {
      case AppConstants.tipoDocente:
        return 1;
      case AppConstants.tipoEstudiante:
        return 2;
      case AppConstants.tipoAdministrativo:
        return 3;
      default:
        return 4;
    }
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _apellidoCtrl.dispose();
    _ciCtrl.dispose();
    _correoCtrl.dispose();
    _passCtrl.dispose();
    _pass2Ctrl.dispose();
    _licenciaCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isInicio}) async {
    final initial = isInicio ? _vigenciaInicio : _vigenciaFin;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2024, 1, 1),
      lastDate: DateTime(2030, 12, 31),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isInicio) {
        _vigenciaInicio = picked;
      } else {
        _vigenciaFin = picked;
      }
    });
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final ok = await context.read<UsersCubit>().create(
          nombre: _nombreCtrl.text.trim(),
          apellido: _apellidoCtrl.text.trim(),
          ci: _ciCtrl.text.trim(),
          correo: _correoCtrl.text.trim(),
          password:
              _esRolUser ? 'umsaUser#${_ciCtrl.text.trim()}' : _passCtrl.text,
          rolId: _rolId,
          listaBlancaId: _listaBlancaId,
          estadoId: _estadoId,
          tipoUsuarioId: _tipoUsuarioIdFromCargo,
          cargo: _cargo,
          areaCodigo: _esRolUser ? _areaCodigo : null,
          estadoRoseta: _esRolUser ? _estadoRoseta : null,
          vigenciaInicio: _esRolUser ? _vigenciaInicio : null,
          vigenciaFin: _esRolUser ? _vigenciaFin : null,
          licencia: _esRolUser ? _licenciaCtrl.text.trim() : null,
        );

    if (!mounted) return;
    setState(() => _saving = false);

    if (ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuario registrado correctamente'),
          backgroundColor: AppColors.success,
        ),
      );
      if (context.canPop()) {
        context.pop(true);
      } else {
        context.go('/admin/users');
      }
    } else {
      final state = context.read<UsersCubit>().state;
      final msg =
          state is UsersError ? state.message : 'No se pudo crear el usuario';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Nuevo usuario')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            DropdownButtonFormField<int>(
              initialValue: _rolId,
              decoration: const InputDecoration(
                labelText: 'Rol del sistema *',
                prefixIcon: Icon(Icons.admin_panel_settings_outlined),
              ),
              items: const [
                DropdownMenuItem(
                    value: 2, child: Text('USER (Usuario del parqueo)')),
                DropdownMenuItem(value: 3, child: Text('ADMIN_PARQUEO')),
                DropdownMenuItem(value: 4, child: Text('SEGURIDAD')),
                DropdownMenuItem(value: 1, child: Text('ADMIN_SISTEMA')),
              ],
              onChanged: (v) => setState(() => _rolId = v ?? 2),
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Nombre *',
              controller: _nombreCtrl,
              prefixIcon: Icons.person_outline,
              validator: (v) => Validators.nombre(v, field: 'Nombre'),
              inputFormatters: [
                AppInputFormatters.soloLetras,
                AppInputFormatters.maxLength(100),
              ],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Apellido *',
              controller: _apellidoCtrl,
              prefixIcon: Icons.person_outline,
              validator: (v) => Validators.nombre(v, field: 'Apellido'),
              inputFormatters: [
                AppInputFormatters.soloLetras,
                AppInputFormatters.maxLength(100),
              ],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'CI *',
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
              label: 'Correo institucional (@umsa.bo) *',
              hint: 'usuario@umsa.bo',
              controller: _correoCtrl,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
              validator: Validators.umsaEmail,
              inputFormatters: [
                AppInputFormatters.email,
                AppInputFormatters.maxLength(150),
              ],
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<String>(
              initialValue: _cargo,
              decoration: const InputDecoration(
                labelText: 'Cargo / Tipo de usuario *',
                prefixIcon: Icon(Icons.work_outline),
              ),
              items: AppConstants.cargosDisponibles
                  .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                  .toList(),
              onChanged: (v) =>
                  setState(() => _cargo = v ?? AppConstants.tipoEstudiante),
            ),

            if (_esRolUser) ...[
              const SizedBox(height: AppSpacing.lg),
              const Text(
                'Datos de Roseta y Conducción',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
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
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _areaCodigo,
                decoration: const InputDecoration(
                  labelText: 'Área autorizada *',
                  prefixIcon: Icon(Icons.grid_view),
                ),
                items: AppConstants.areasCodigos
                    .map((a) => DropdownMenuItem(
                          value: a,
                          child:
                              Text(a == 'SP' ? 'Segundo Patio (SP)' : 'Área $a'),
                        ))
                    .toList(),
                onChanged: (v) => setState(() => _areaCodigo = v ?? 'C'),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: _estadoRoseta,
                decoration: const InputDecoration(
                  labelText: 'Estado de la Roseta *',
                  prefixIcon: Icon(Icons.verified_outlined),
                ),
                items: const [
                  DropdownMenuItem(value: 'VIGENTE', child: Text('VIGENTE')),
                  DropdownMenuItem(value: 'VENCIDA', child: Text('VENCIDA')),
                  DropdownMenuItem(
                      value: 'SUSPENDIDA', child: Text('SUSPENDIDA')),
                  DropdownMenuItem(value: 'RETIRADA', child: Text('RETIRADA')),
                ],
                onChanged: (v) =>
                    setState(() => _estadoRoseta = v ?? 'VIGENTE'),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(isInicio: true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Vigencia inicio *',
                          prefixIcon: Icon(Icons.calendar_today, size: 18),
                        ),
                        child: Text(DateFormatter.date(_vigenciaInicio)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickDate(isInicio: false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Vigencia fin *',
                          prefixIcon: Icon(Icons.event, size: 18),
                        ),
                        child: Text(DateFormatter.date(_vigenciaFin)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                'Tiempo restante calculado: ${DateFormatter.textoVigenciaRestante(_vigenciaFin, estado: _estadoRoseta)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Contraseña *',
                controller: _passCtrl,
                obscureText: _obscure1,
                prefixIcon: Icons.lock_outline,
                validator: Validators.password,
                inputFormatters: [AppInputFormatters.maxLength(50)],
                suffixIcon: IconButton(
                  icon:
                      Icon(_obscure1 ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure1 = !_obscure1),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Confirmar contraseña *',
                controller: _pass2Ctrl,
                obscureText: _obscure2,
                prefixIcon: Icons.lock_outline,
                validator: (v) =>
                    Validators.confirmPassword(v, _passCtrl.text),
                inputFormatters: [AppInputFormatters.maxLength(50)],
                suffixIcon: IconButton(
                  icon:
                      Icon(_obscure2 ? Icons.visibility_off : Icons.visibility),
                  onPressed: () => setState(() => _obscure2 = !_obscure2),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.xl),
            AppButton(
              label: 'Crear usuario',
              icon: Icons.save,
              loading: _saving,
              onPressed: _saving ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
