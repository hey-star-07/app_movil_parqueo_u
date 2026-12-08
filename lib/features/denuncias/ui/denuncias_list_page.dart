import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../auth/logic/auth_cubit.dart';
import '../../auth/logic/auth_state.dart';
import '../logic/denuncias_cubit.dart';
import '../logic/denuncias_state.dart';
import 'widgets/denuncia_card.dart';

class DenunciasListPage extends StatefulWidget {
  final bool onlyMine;

  const DenunciasListPage({super.key, this.onlyMine = false});

  @override
  State<DenunciasListPage> createState() => _DenunciasListPageState();
}

class _DenunciasListPageState extends State<DenunciasListPage> {
  String _query = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    final cubit = context.read<DenunciasCubit>();
    if (widget.onlyMine) {
      cubit.loadMine();
    } else {
      cubit.loadAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthCubit>().state;
    final rol = auth is AuthAuthenticated ? auth.user.rol : '';
    final isSeguridad = rol == AppConstants.roleSeguridad;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.onlyMine ? 'Mis Denuncias' : 'Denuncias',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      floatingActionButton: isSeguridad
          ? FloatingActionButton.extended(
              onPressed: () async {
                await context.push('/seguridad/denuncia/nueva');
                if (mounted) _loadData();
              },
              icon: const Icon(Icons.add_alert),
              label: const Text('Nueva denuncia'),
            )
          : null,
      body: BlocBuilder<DenunciasCubit, DenunciasState>(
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
              if (q.isEmpty) return true;
              return (d.placa?.toLowerCase().contains(q) ?? false) ||
                  d.tipoInfraccion.toLowerCase().contains(q) ||
                  (d.infraccionCodigo?.toLowerCase().contains(q) ?? false) ||
                  d.descripcion.toLowerCase().contains(q) ||
                  (d.sancionado?.toLowerCase().contains(q) ?? false);
            }).toList();

            return RefreshIndicator(
              onRefresh: () async => _loadData(),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Buscar por placa, inciso o descripción...',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onChanged: (v) => setState(() => _query = v),
                    ),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? const EmptyView(
                            message: 'No hay denuncias registradas',
                            icon: Icons.verified_user_outlined,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(
                              AppSpacing.lg,
                              0,
                              AppSpacing.lg,
                              88,
                            ),
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.md),
                            itemBuilder: (_, i) => DenunciaCard(
                              denuncia: filtered[i],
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