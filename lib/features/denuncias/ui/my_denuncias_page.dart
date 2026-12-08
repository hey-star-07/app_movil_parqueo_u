import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../logic/denuncias_cubit.dart';
import '../logic/denuncias_state.dart';
import 'widgets/denuncia_card.dart';

class MyDenunciasPage extends StatefulWidget {
  const MyDenunciasPage({super.key});

  @override
  State<MyDenunciasPage> createState() => _MyDenunciasPageState();
}

class _MyDenunciasPageState extends State<MyDenunciasPage> {
  @override
  void initState() {
    super.initState();
    context.read<DenunciasCubit>().loadMine();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Denuncias'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<DenunciasCubit>().loadMine(),
          ),
        ],
      ),
      body: BlocBuilder<DenunciasCubit, DenunciasState>(
        builder: (context, state) {
          if (state is DenunciasLoading) {
            return const LoadingIndicator(message: 'Cargando denuncias...');
          }
          if (state is DenunciasError) {
            return ErrorView(
              message: state.message,
              onRetry: () => context.read<DenunciasCubit>().loadMine(),
            );
          }
          if (state is DenunciasLoaded) {
            if (state.denuncias.isEmpty) {
              return const EmptyView(
                message: 'No tienes denuncias registradas',
                icon: Icons.report_outlined,
              );
            }
            return RefreshIndicator(
              onRefresh: () async =>
                  context.read<DenunciasCubit>().loadMine(),
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.lg),
                itemCount: state.denuncias.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(height: AppSpacing.md),
                itemBuilder: (_, i) =>
                    DenunciaCard(denuncia: state.denuncias[i]),
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}