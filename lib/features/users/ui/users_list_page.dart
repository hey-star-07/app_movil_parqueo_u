import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/status_pill.dart';
import '../logic/users_cubit.dart';
import '../logic/users_state.dart';
import '../models/user_detail.dart';
import 'widgets/user_card.dart';

class UsersListPage extends StatefulWidget {
  const UsersListPage({super.key});

  @override
  State<UsersListPage> createState() => _UsersListPageState();
}

class _UsersListPageState extends State<UsersListPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<UsersCubit>().load();
  }

  void _showUserModal(UserDetail u) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.12),
                  child: Text(
                    u.nombre.isNotEmpty ? u.nombre[0].toUpperCase() : '?',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        u.nombreCompleto,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        u.correo,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: u.estado,
                  color: u.activo ? AppColors.success : AppColors.error,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            const Divider(),
            const SizedBox(height: AppSpacing.sm),
            _infoRow('Rol del sistema', u.rol),
            _infoRow('CI', u.ci),
            _infoRow('Cargo / Tipo', u.tipoUsuario ?? 'No asignado'),
            _infoRow('Número de licencia', u.licencia ?? 'No registrada'),
            _infoRow('Área autorizada',
                u.areaCodigo != null ? 'Área ${u.areaCodigo}' : 'Sin área'),
            _infoRow('Estado de roseta', u.estadoRoseta ?? 'Sin roseta'),
            if (u.vigenciaFin != null) ...[
              _infoRow(
                'Vigencia',
                '${DateFormatter.date(u.vigenciaInicio)} → ${DateFormatter.date(u.vigenciaFin)}',
              ),
              _infoRow('Días restantes', u.diasRestantesTexto),
            ],
            if (u.placa != null && u.placa!.isNotEmpty)
              _infoRow('Placa asociada', u.placa!),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text('Cerrar'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(ctx);
                      context.read<UsersCubit>().toggleStatus(u.usuarioId, !u.activo);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          u.activo ? AppColors.error : AppColors.success,
                    ),
                    icon: Icon(u.activo ? Icons.block : Icons.check_circle),
                    label: Text(u.activo ? 'Deshabilitar' : 'Habilitar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        BlocBuilder<UsersCubit, UsersState>(
          builder: (context, state) {
            if (state is UsersLoading) {
              return const LoadingIndicator(message: 'Cargando usuarios...');
            }
            if (state is UsersError) {
              return ErrorView(
                message: state.message,
                onRetry: () => context.read<UsersCubit>().load(),
              );
            }
            if (state is UsersLoaded) {
              final q = _query.trim().toLowerCase();
              final filtered = state.users.where((u) {
                return q.isEmpty ||
                    u.nombreCompleto.toLowerCase().contains(q) ||
                    u.correo.toLowerCase().contains(q) ||
                    u.ci.toLowerCase().contains(q) ||
                    u.rol.toLowerCase().contains(q) ||
                    (u.tipoUsuario?.toLowerCase().contains(q) ?? false);
              }).toList();

              return RefreshIndicator(
                onRefresh: () => context.read<UsersCubit>().load(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    88,
                  ),
                  children: [
                    SectionHeader(
                      title: 'Usuarios del Sistema',
                      subtitle:
                          '${filtered.length} de ${state.users.length} cuentas · Toca una tarjeta para ver detalles',
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: () => context.read<UsersCubit>().load(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      decoration: const InputDecoration(
                        hintText:
                            'Buscar al instante por nombre, correo, CI o rol...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: EmptyView(
                          message: 'No hay usuarios que coincidan',
                          icon: Icons.people_outline,
                        ),
                      )
                    else
                      ...filtered.map(
                        (u) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: UserCard(
                            user: u,
                            onTap: () => _showUserModal(u),
                            onToggle: () => context
                                .read<UsersCubit>()
                                .toggleStatus(u.usuarioId, !u.activo),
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
            onPressed: () async {
              await context.push('/admin/users/new');
              if (context.mounted) context.read<UsersCubit>().load();
            },
            icon: const Icon(Icons.person_add),
            label: const Text('Nuevo usuario'),
          ),
        ),
      ],
    );
  }
}
