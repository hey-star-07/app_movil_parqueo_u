import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../models/sancion.dart';

class SancionCard extends StatelessWidget {
  final Sancion sancion;
  const SancionCard({super.key, required this.sancion});

  @override
  Widget build(BuildContext context) {
    final activa = sancion.activa;
    final color = activa ? AppColors.error : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: color, width: 1.4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                activa ? Icons.gavel : Icons.check_circle,
                color: color,
                size: 26,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  sancion.tipoSancion,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: color, width: 1),
                ),
                child: Text(
                  activa ? 'ACTIVA' : 'RESUELTA',
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (sancion.tipoSancionDescripcion != null) ...[
            const SizedBox(height: 6),
            Text(
              sancion.tipoSancionDescripcion!,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          if (sancion.infraccionCodigo != null) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.warning),
              ),
              child: Text(
                'Infracción ${sancion.infraccionCodigo}'
                '${sancion.infraccionDescripcion != null ? ' · ${sancion.infraccionDescripcion}' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          const Divider(height: 1),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              const Icon(Icons.calendar_today,
                  size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                'Aplicada: ${DateFormatter.dateTime(sancion.fechaSancion)}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          if (sancion.fechaResolucion != null) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.check_circle,
                    size: 14, color: AppColors.success),
                const SizedBox(width: 4),
                Text(
                  'Resuelta: ${DateFormatter.dateTime(sancion.fechaResolucion)}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ],
          if (sancion.observacion != null &&
              sancion.observacion!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              sancion.observacion!,
              style: const TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}