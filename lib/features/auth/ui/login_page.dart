import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/layouts/auth_layout.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../logic/auth_cubit.dart';
import '../logic/auth_state.dart';

enum LoginMode { password, ci }

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _correoCtrl = TextEditingController();
  final _secretoCtrl = TextEditingController();

  /// Modo por defecto: CI (docente/estudiante).
  LoginMode _mode = LoginMode.ci;
  bool _obscure = true;
  AutovalidateMode _autoValidate = AutovalidateMode.disabled;

  bool get _esCi => _mode == LoginMode.ci;

  @override
  void dispose() {
    _correoCtrl.dispose();
    _secretoCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      setState(() => _autoValidate = AutovalidateMode.onUserInteraction);
      return;
    }
    final cubit = context.read<AuthCubit>();
    if (_esCi) {
      cubit.login(
        correo: _correoCtrl.text.trim(),
        ci: _secretoCtrl.text.trim(),
      );
    } else {
      cubit.login(
        correo: _correoCtrl.text.trim(),
        password: _secretoCtrl.text,
      );
    }
  }

  void _toggleMode() {
    setState(() {
      _mode = _esCi ? LoginMode.password : LoginMode.ci;
      _secretoCtrl.clear();
      _obscure = true;
      _autoValidate = AutovalidateMode.disabled;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      title: 'Iniciar sesión',
      subtitle: _esCi
          ? 'Ingresa con tu correo institucional y CI'
          : 'Ingresa con tu correo y contraseña',
      child: BlocConsumer<AuthCubit, AuthState>(
        listener: (context, state) {
          if (state is AuthError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoading;
          return Form(
            key: _formKey,
            autovalidateMode: _autoValidate,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ===== Correo =====
                AppTextField(
                  label: 'Correo institucional',
                  hint: 'usuario@umsa.bo',
                  controller: _correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                  inputFormatters: [
                    AppInputFormatters.email,
                    AppInputFormatters.maxLength(150),
                  ],
                  textInputAction: TextInputAction.next,
                  enabled: !loading,
                ),
                const SizedBox(height: AppSpacing.lg),

                // ===== CI o Contraseña =====
                AppTextField(
                  label: _esCi ? 'CI' : 'Contraseña',
                  controller: _secretoCtrl,
                  keyboardType:
                      _esCi ? TextInputType.number : TextInputType.text,
                  obscureText: _esCi ? false : _obscure,
                  prefixIcon:
                      _esCi ? Icons.badge_outlined : Icons.lock_outline,
                  validator: _esCi ? Validators.ci : Validators.password,
                  inputFormatters: _esCi
                      ? [
                          AppInputFormatters.soloNumeros,
                          AppInputFormatters.maxLength(10),
                        ]
                      : [AppInputFormatters.maxLength(50)],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  enabled: !loading,
                  suffixIcon: _esCi
                      ? null
                      : IconButton(
                          icon: Icon(
                            _obscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColors.textSecondary,
                          ),
                          onPressed: () =>
                              setState(() => _obscure = !_obscure),
                        ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // ===== Toggle de modo =====
                TextButton.icon(
                  onPressed: loading ? null : _toggleMode,
                  icon: Icon(
                    _esCi ? Icons.lock_outline : Icons.badge_outlined,
                    size: 18,
                  ),
                  label: Text(
                    _esCi
                        ? 'Soy administrador/seguridad (usar contraseña)'
                        : 'Soy docente/estudiante (usar CI)',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                // ===== Botón =====
                AppButton(
                  label: 'Ingresar',
                  loading: loading,
                  onPressed: loading ? null : _submit,
                  icon: Icons.login,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}