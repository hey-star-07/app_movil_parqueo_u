import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../logic/sanciones_cubit.dart';
import '../logic/sanciones_state.dart';
import 'widgets/sancion_card.dart';

class MySancionesPage extends StatefulWidget {
  const MySancionesPage({super.key});

  @override
  State<MySancionesPage> createState() => _MySancionesPageState();
}

class _MySancionesPageState extends State<MySancionesPage> {
  @override
  void initState() {
    super.initState();
    context.read<SancionesCubit>().loadMine();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Sanciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<SancionesCubit>().loadMine(),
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
              onRetry: () => context.read<SancionesCubit>().loadMine(),
            );
          }
          if (state is SancionesLoaded) {
            if (state.sanciones.isEmpty) {
              return const EmptyView(
                message: 'No tienes sanciones registradas',
                icon: Icons.gavel_outlined,
              );
            }
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<SancionesCubit>().loadMine(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: state.sanciones.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) =>
                    SancionCard(sancion: state.sanciones[i]),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}