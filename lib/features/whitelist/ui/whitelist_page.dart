import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/input_formatters.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/whitelist_cubit.dart';
import '../logic/whitelist_state.dart';
import 'widgets/email_tile.dart';

class WhitelistPage extends StatefulWidget {
  const WhitelistPage({super.key});

  @override
  State<WhitelistPage> createState() => _WhitelistPageState();
}

class _WhitelistPageState extends State<WhitelistPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<WhitelistCubit>().load();
  }

  Future<void> _showAddDialog() async {
    final formKey = GlobalKey<FormState>();
    final correoCtrl = TextEditingController();
    int rolId = 2; // USER
    int tipoUsuarioId = 1; // Docente

    final added = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: AppSpacing.lg,
            right: AppSpacing.lg,
            top: AppSpacing.lg,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + AppSpacing.lg,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Autorizar en Lista de Usuarios Autorizados',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Solo los correos registrados aquí pueden iniciar sesión en el sistema.',
                  style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Correo institucional',
                  hint: 'nombre@umsa.bo',
                  controller: correoCtrl,
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Icons.email_outlined,
                  validator: Validators.email,
                  inputFormatters: [
                    AppInputFormatters.email,
                    AppInputFormatters.maxLength(150),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  initialValue: rolId,
                  decoration: const InputDecoration(labelText: 'Rol asignado'),
                  items: const [
                    DropdownMenuItem(
                        value: 2, child: Text('USER (Docente / Est. / Adm.)')),
                    DropdownMenuItem(value: 3, child: Text('ADMIN_PARQUEO')),
                    DropdownMenuItem(value: 4, child: Text('SEGURIDAD')),
                    DropdownMenuItem(value: 1, child: Text('ADMIN_SISTEMA')),
                  ],
                  onChanged: (v) => setModalState(() => rolId = v ?? 2),
                ),
                const SizedBox(height: AppSpacing.md),
                DropdownButtonFormField<int>(
                  initialValue: tipoUsuarioId,
                  decoration:
                      const InputDecoration(labelText: 'Tipo de usuario'),
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Docente')),
                    DropdownMenuItem(value: 2, child: Text('Estudiante')),
                    DropdownMenuItem(value: 3, child: Text('Administrativo')),
                    DropdownMenuItem(value: 4, child: Text('Autoridad')),
                  ],
                  onChanged: (v) =>
                      setModalState(() => tipoUsuarioId = v ?? 1),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Autorizar usuario',
                  icon: Icons.check_circle_outline,
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final ok = await context.read<WhitelistCubit>().add(
                          correo: correoCtrl.text.trim(),
                          rolId: rolId,
                          tipoUsuarioId: tipoUsuarioId,
                        );
                    if (ctx.mounted) Navigator.pop(ctx, ok);
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Usuario agregado a la Lista de Usuarios Autorizados'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocBuilder<WhitelistCubit, WhitelistState>(
          builder: (context, state) {
            if (state is WhitelistLoading) {
              return const LoadingIndicator(
                  message: 'Cargando lista de usuarios autorizados...');
            }
            if (state is WhitelistError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<WhitelistCubit>().load(),
              );
            }
            if (state is WhitelistLoaded) {
              final q = _query.trim().toLowerCase();
              final filtered = state.entries.where((e) {
                return q.isEmpty ||
                    e.correo.toLowerCase().contains(q) ||
                    (e.rol?.toLowerCase().contains(q) ?? false);
              }).toList();

              return RefreshIndicator(
                onRefresh: () => context.read<WhitelistCubit>().load(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    88,
                  ),
                  children: [
                    SectionHeader(
                      title: 'Lista de Usuarios Autorizados',
                      subtitle:
                          '${filtered.length} de ${state.entries.length} registros',
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => context.read<WhitelistCubit>().load(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      decoration: const InputDecoration(
                        hintText: 'Buscar al instante por correo o rol...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: EmptyView(
                          message:
                              'No hay correos en la lista de usuarios autorizados',
                          icon: Icons.mark_email_unread_outlined,
                        ),
                      )
                    else
                      ...filtered.map(
                        (e) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: EmailTile(
                            entry: e,
                            onDelete: () async {
                              final ok = await ConfirmDialog.show(
                                context,
                                title: 'Quitar autorización',
                                message:
                                    '¿Seguro que deseas remover "${e.correo}" de los usuarios autorizados?',
                                confirmLabel: 'Eliminar',
                              );
                              if (ok && context.mounted) {
                                context
                                    .read<WhitelistCubit>()
                                    .remove(e.listaBlancaId);
                              }
                            },
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }
            return const SizedBox.shrink();
          },
        ),
        Positioned(
          right: AppSpacing.lg,
          bottom: AppSpacing.lg,
          child: FloatingActionButton.extended(
            onPressed: _showAddDialog,
            icon: const Icon(Icons.add),
            label: const Text('Autorizar correo'),
          ),
        ),
      ],
    );
  }
}
