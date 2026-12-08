import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/sanciones_cubit.dart';
import '../logic/sanciones_state.dart';
import '../models/sancion.dart';
import 'widgets/sancion_card.dart';

class SancionesPage extends StatefulWidget {
  const SancionesPage({super.key});

  @override
  State<SancionesPage> createState() => _SancionesPageState();
}

class _SancionesPageState extends State<SancionesPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    context.read<SancionesCubit>().loadAll();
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
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: ctrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Detalle de resolución',
                  hintText: 'Ej: Descargo aceptado / Multa cancelada...',
                ),
                validator: (v) => (v == null || v.trim().length < 5)
                    ? 'Ingresa el detalle'
                    : null,
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: 'Confirmar resolución',
                icon: Icons.check_circle,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  await context.read<SancionesCubit>().resolve(
                        s.sancionId,
                        observacion: ctrl.text.trim(),
                      );
                  if (ctx.mounted) Navigator.pop(ctx, true);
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
      context.read<SancionesCubit>().loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final isAdmin = auth is AuthAuthenticated &&
        auth.user.rol == AppConstants.roleAdminSistema;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Sanciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<SancionesCubit>().loadAll(),
          ),
        ],
      ),
      body: BlocBuilder<SancionesCubit, SancionesState>(
        builder: (context, state) {
          if (state is SancionesLoading) {
            return const LoadingIndicator(message: 'Cargando sanciones...');
          }
          if (state is SancionesError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<SancionesCubit>().loadAll(),
            );
          }
          if (state is SancionesLoaded) {
            final q = _query.trim().toLowerCase();
            final filtered = state.sanciones.where((s) {
              if (q.isEmpty) return true;
              return s.tipoSancion.toLowerCase().contains(q) ||
                  (s.sancionado?.toLowerCase().contains(q) ?? false) ||
                  (s.infraccionCodigo?.toLowerCase().contains(q) ?? false);
            }).toList();

            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<SancionesCubit>().loadAll(),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Buscar por tipo, sancionado o inciso...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const EmptyView(
                            message: 'No hay sanciones registradas',
                            icon: Icons.gavel_outlined,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              0,
                              AppSpacing.lg,
                              AppSpacing.lg,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (_, i) => GestureDetector(
                              onTap: isAdmin && filtered[i].activa
                                  ? () => _resolveDialog(filtered[i])
                                  : null,
                              child: SancionCard(
                                sancion: filtered[i],
                              ),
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
    );
  }
}