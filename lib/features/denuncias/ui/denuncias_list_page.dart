import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/di/dependency_injection.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../../sanciones/data/sanciones_repository.dart';
import '../logic/denuncias_cubit.dart';
import '../logic/denuncias_state.dart';
import '../models/denuncia.dart';
import 'widgets/denuncia_card.dart';

class DenunciasListPage extends StatefulWidget {
  final bool onlyMine;

  const DenunciasListPage({super.key, this.onlyMine = false});

  @override
  State<DenunciasListPage> createState() => _DenunciasListPageState();
}

class _DenunciasListPageState extends State<DenunciasListPage> {
  String _estadoFiltro = 'TODAS';
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final auth = context.read<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.usuarioId : null;
    context.read<DenunciasCubit>().load(
          onlyMine: widget.onlyMine,
          usuarioId: userId,
        );
  }

  String _normEstado(String estado) =>
      estado.trim().toUpperCase().replaceAll(' ', '_');

  Future<void> _openDescargoDialog(Denuncia d) async {
    final ctrl = TextEditingController();
    final formKey = GlobalKey<FormState>();

    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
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
              Text(
                'Presentar descargo · Placa ${d.placa}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 4),
              Text(
                'Inciso ${d.codigoInfraccion}): ${d.tipoInfraccionNombre}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textSecondary),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: ctrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Explicación / Descargo',
                  hintText:
                      'Detalla los motivos o adjunta referencia de autorización...',
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Describe tu descargo (mínimo 5 caracteres)'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Enviar descargo',
                icon: Icons.send,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final auth = context.read<AuthCubit>().state;
                  final userId =
                      auth is AuthAuthenticated ? auth.user.usuarioId : null;
                  final sent =
                      await context.read<DenunciasCubit>().submitDescargo(
                            denunciaId: d.denunciaId,
                            descargo: ctrl.text.trim(),
                            onlyMine: widget.onlyMine,
                            usuarioId: userId,
                          );
                  if (ctx.mounted) Navigator.pop(ctx, sent);
                },
              ),
            ],
          ),
        ),
      ),
    );

    if (ok == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Descargo enviado para revisión de Administración'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  Future<void> _openSancionDialog(Denuncia d) async {
    String tipoSancion =
        d.esReincidente ? 'SUSPENSION_TEMPORAL' : 'AMONESTACION_ESCRITA';
    final motivoCtrl = TextEditingController(
      text:
          'Resolución de denuncia #${d.denunciaId} (Inciso ${d.codigoInfraccion})',
    );
    bool reincidencia = d.esReincidente;

    final applied = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Resolver denuncia #${d.denunciaId} (${d.placa})'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: tipoSancion,
                  decoration:
                      const InputDecoration(labelText: 'Medida a aplicar'),
                  items: const [
                    DropdownMenuItem(
                      value: 'LLAMADO_ATENCION',
                      child: Text('Llamado de atención'),
                    ),
                    DropdownMenuItem(
                      value: 'AMONESTACION_ESCRITA',
                      child: Text('Amonestación escrita'),
                    ),
                    DropdownMenuItem(
                      value: 'MULTA',
                      child: Text('Multa respectiva'),
                    ),
                    DropdownMenuItem(
                      value: 'SUSPENSION_TEMPORAL',
                      child: Text('Suspensión temporal de roseta'),
                    ),
                    DropdownMenuItem(
                      value: 'RETIRO_ROSETA',
                      child: Text('Retiro definitivo de roseta'),
                    ),
                  ],
                  onChanged: (v) => setDialogState(
                      () => tipoSancion = v ?? 'AMONESTACION_ESCRITA'),
                ),
                const SizedBox(height: 12),
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: reincidencia,
                  onChanged: (v) =>
                      setDialogState(() => reincidencia = v ?? false),
                  title: const Text('Marcar como reincidencia',
                      style: TextStyle(fontSize: 13)),
                ),
                TextField(
                  controller: motivoCtrl,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Resolución / Motivo',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await getIt<SancionesRepository>().create(
                    denunciaId: d.denunciaId,
                    usuarioId: d.usuarioId,
                    placa: d.placa,
                    tipoSancion: tipoSancion,
                    motivo: motivoCtrl.text.trim(),
                    esReincidencia: reincidencia,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                } catch (e) {
                  if (ctx.mounted) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AppColors.error,
                      ),
                    );
                  }
                }
              },
              child: const Text('Aplicar y notificar'),
            ),
          ],
        ),
      ),
    );

    if (applied == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Caso resuelto, sanción aplicada y usuario notificado'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final rol = auth is AuthAuthenticated ? auth.user.rol : '';
    final isSeguridad = rol == AppConstants.roleSeguridad;
    final isAdmin = rol == AppConstants.roleAdminSistema;
    final isUser = rol == AppConstants.roleUser;

    return Stack(
      children: [
        BlocBuilder<DenunciasCubit, DenunciasState>(
          builder: (context, state) {
            if (state is DenunciasLoading) {
              return const LoadingIndicator(message: 'Cargando denuncias...');
            }
            if (state is DenunciasError) {
              return ErrorView(message: state.message, onRetry: _loadData);
            }
            if (state is DenunciasLoaded) {
              final q = _query.trim().toLowerCase();
              final filtered = state.denuncias.where((d) {
                final est = _normEstado(d.estado);
                final matchEstado =
                    _estadoFiltro == 'TODAS' || est == _estadoFiltro;
                final matchQ = q.isEmpty ||
                    d.placa.toLowerCase().contains(q) ||
                    d.tipoInfraccionNombre.toLowerCase().contains(q) ||
                    d.codigoInfraccion.toLowerCase().contains(q) ||
                    d.descripcion.toLowerCase().contains(q) ||
                    (d.ubicacion?.toLowerCase().contains(q) ?? false) ||
                    (d.usuarioNombre?.toLowerCase().contains(q) ?? false);
                return matchEstado && matchQ;
              }).toList();

              return RefreshIndicator(
                onRefresh: () async => _loadData(),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    AppSpacing.lg,
                    AppSpacing.lg,
                    88,
                  ),
                  children: [
                    SectionHeader(
                      title: isUser
                          ? 'Mis Denuncias y Descargos'
                          : 'Inspecciones y Denuncias',
                      subtitle:
                          '${filtered.length} de ${state.denuncias.length} resultados · Tipificación (a–i)',
                      trailing: IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadData,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextField(
                      decoration: const InputDecoration(
                        hintText:
                            'Búsqueda rápida: placa, inciso, ubicación o usuario...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: const [
                          ('TODAS', 'Todas'),
                          ('PENDIENTE', 'Pendientes'),
                          ('CON_DESCARGO', 'Con descargo'),
                          ('RESUELTA', 'Resueltas'),
                        ].map((pair) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(pair.$2,
                                  style: const TextStyle(fontSize: 12)),
                              selected: _estadoFiltro == pair.$1,
                              onSelected: (_) =>
                                  setState(() => _estadoFiltro = pair.$1),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    if (filtered.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: EmptyView(
                          message: 'No hay denuncias que coincidan con el filtro',
                          icon: Icons.verified_user_outlined,
                        ),
                      )
                    else
                      ...filtered.map(
                        (d) => Padding(
                          padding: const EdgeInsets.only(bottom: AppSpacing.md),
                          child: DenunciaCard(
                            denuncia: d,
                            onPresentarDescargo:
                                isUser ? () => _openDescargoDialog(d) : null,
                            onAplicarSancion:
                                isAdmin ? () => _openSancionDialog(d) : null,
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
        if (isSeguridad)
          Positioned(
            right: AppSpacing.lg,
            bottom: AppSpacing.lg,
            child: FloatingActionButton.extended(
              onPressed: () async {
                await context.push('/seguridad/denuncia/nueva');
                if (context.mounted) _loadData();
              },
              icon: const Icon(Icons.add_alert),
              label: const Text('Nueva denuncia'),
            ),
          ),
      ],
    );
  }
}
