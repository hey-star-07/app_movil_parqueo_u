import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/sanciones_cubit.dart';
import '../logic/sanciones_state.dart';
import '../models/sancion.dart';
import 'widgets/sancion_card.dart';

class SancionesPage extends StatefulWidget {
  final bool onlyMine;

  const SancionesPage({super.key, this.onlyMine = false});

  @override
  State<SancionesPage> createState() => _SancionesPageState();
}

class _SancionesPageState extends State<SancionesPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final auth = context.read<AuthCubit>().state;
    final userId = auth is AuthAuthenticated ? auth.user.usuarioId : null;
    context.read<SancionesCubit>().load(
          onlyMine: widget.onlyMine,
          usuarioId: userId,
        );
  }

  Future<void> _resolveDialog(Sancion s) async {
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
                'Resolver sanción #${s.sancionId}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Detalle de resolución administrativa',
                  hintText: 'Ej: Descargo aceptado / Multa cancelada...',
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Ingresa el detalle de resolución'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Confirmar resolución',
                icon: Icons.check_circle,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final res = await context.read<SancionesCubit>().resolve(
                        sancionId: s.sancionId,
                        resolucion: ctrl.text.trim(),
                        onlyMine: widget.onlyMine,
                      );
                  if (ctx.mounted) Navigator.pop(ctx, res);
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
          content: Text('Sanción resuelta'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final isAdmin = auth is AuthAuthenticated &&
        auth.user.rol == AppConstants.roleAdminSistema;

    return BlocBuilder<SancionesCubit, SancionesState>(
      builder: (context, state) {
        if (state is SancionesLoading) {
          return const LoadingIndicator(message: 'Cargando sanciones...');
        }
        if (state is SancionesError) {
          return ErrorView(message: state.message, onRetry: _loadData);
        }
        if (state is SancionesLoaded) {
          final q = _query.trim().toLowerCase();
          final filtered = state.sanciones.where((s) {
            return q.isEmpty ||
                (s.placa?.toLowerCase().contains(q) ?? false) ||
                s.tipoSancion.toLowerCase().contains(q) ||
                s.motivo.toLowerCase().contains(q) ||
                (s.usuarioNombre?.toLowerCase().contains(q) ?? false);
          }).toList();

          return RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SectionHeader(
                  title: widget.onlyMine
                      ? 'Mis Sanciones'
                      : 'Sanciones y Reincidencias',
                  subtitle:
                      'Flujo: Amonestación → Reincidencia → Suspensión / Retiro',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadData,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  decoration: const InputDecoration(
                    hintText: 'Buscar al instante por placa, tipo o motivo...',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                ),
                const SizedBox(height: AppSpacing.md),
                if (filtered.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: EmptyView(
                      message: 'No hay sanciones registradas',
                      icon: Icons.gavel_outlined,
                    ),
                  )
                else
                  ...filtered.map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: SancionCard(
                        sancion: s,
                        onResolve: isAdmin ? () => _resolveDialog(s) : null,
                      ),
                    ),
                  ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
