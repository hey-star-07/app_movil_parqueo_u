import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/entry.dart';

class InsideVehicleTile extends StatelessWidget {
  final Entry entry;
  final VoidCallback? onRegisterExit;

  const InsideVehicleTile({
    super.key,
    required this.entry,
    this.onRegisterExit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.directions_car,
                    color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        PlateBadge(placa: entry.placa ?? '—', compact: true),
                        const SizedBox(width: 8),
                        StatusPill(
                          label: 'Área ${entry.area ?? '—'}',
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Conductor: ${entry.conductor}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Entrada: ${DateFormatter.dateTime(entry.horaEntrada)} · ${entry.numPersonas} pers.',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    if (entry.oficinaVisita != null &&
                        entry.oficinaVisita!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Visita: ${entry.oficinaVisita}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (onRegisterExit != null &&
              entry.placa != null &&
              entry.placa!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onRegisterExit,
                icon: const Icon(Icons.logout, size: 17),
                label: const Text('Registrar salida rápida'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
