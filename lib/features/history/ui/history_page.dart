import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../shared/widgets/empty_view.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../shared/widgets/section_header.dart';
import '../logic/history_cubit.dart';
import '../logic/history_state.dart';
import 'widgets/history_tile.dart';

class HistoryPage extends StatefulWidget {
  final int? usuarioId;

  const HistoryPage({super.key, this.usuarioId});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final cubit = context.read<HistoryCubit>();
    if (widget.usuarioId == null) {
      cubit.loadMine();
    } else {
      cubit.loadByUser(widget.usuarioId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final esPropio = widget.usuarioId == null;
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, state) {
        if (state is HistoryLoading) {
          return const LoadingIndicator(message: 'Cargando historial...');
        }
        if (state is HistoryError) {
          return ErrorView(message: state.message, onRetry: _load);
        }
        if (state is HistoryLoaded) {
          return RefreshIndicator(
            onRefresh: () async => _load(),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                SectionHeader(
                  title: esPropio
                      ? 'Mi Historial de Ingresos'
                      : 'Historial del usuario #${widget.usuarioId}',
                  subtitle: '${state.entries.length} movimientos registrados',
                  trailing: IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _load,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                if (state.entries.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: EmptyView(
                      message: 'No hay ingresos registrados',
                      icon: Icons.history,
                    ),
                  )
                else
                  ...state.entries.map(
                    (e) => Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: HistoryTile(entry: e),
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
