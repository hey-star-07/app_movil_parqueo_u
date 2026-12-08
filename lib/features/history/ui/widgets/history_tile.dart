import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/history_entry.dart';

class HistoryTile extends StatelessWidget {
  final HistoryEntry entry;
  const HistoryTile({super.key, required this.entry});

  @override
  Widget build(BuildContext context) {
    final dentro = entry.dentro;
    final color = dentro ? AppColors.primary : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlateBadge(placa: entry.placa ?? '—', compact: true),
              const SizedBox(width: 8),
              StatusPill(
                label: 'Área ${entry.area ?? '—'}',
                color: AppColors.secondary,
              ),
              const Spacer(),
              StatusPill(label: entry.estado ?? '—', color: color),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.md),
          _row(Icons.login, 'Entrada',
              DateFormatter.dateTime(entry.horaEntrada)),
          const SizedBox(height: 6),
          _row(
              Icons.logout, 'Salida', DateFormatter.dateTime(entry.horaSalida)),
          const SizedBox(height: 6),
          _row(Icons.timer_outlined, 'Duración', entry.duracionTexto),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
        const Spacer(),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
