import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/sancion.dart';

class SancionCard extends StatelessWidget {
  final Sancion sancion;
  final VoidCallback? onResolve;

  const SancionCard({
    super.key,
    required this.sancion,
    this.onResolve,
  });

  @override
  Widget build(BuildContext context) {
    final color = sancion.activa ? AppColors.error : AppColors.success;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: sancion.activa
              ? AppColors.error.withValues(alpha: 0.4)
              : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (sancion.placa != null && sancion.placa!.isNotEmpty) ...[
                PlateBadge(placa: sancion.placa!, compact: true),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  sancion.tipoSancion.replaceAll('_', ' '),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              StatusPill(label: sancion.estado, color: color),
            ],
          ),
          if (sancion.esReincidencia) ...[
            const SizedBox(height: AppSpacing.sm),
            const StatusPill(
              label: 'REINCIDENCIA · Flujo de suspensión/retiro',
              color: AppColors.accent,
              icon: Icons.repeat,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          if (sancion.usuarioNombre != null &&
              sancion.usuarioNombre!.isNotEmpty)
            Text(
              'Usuario: ${sancion.usuarioNombre}',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          const SizedBox(height: 4),
          Text(
            sancion.motivo,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              if (sancion.fechaInicio != null)
                Text(
                  'Inicio: ${DateFormatter.date(sancion.fechaInicio)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              if (sancion.fechaFin != null) ...[
                const SizedBox(width: 12),
                Text(
                  'Fin: ${DateFormatter.date(sancion.fechaFin)}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
          if (sancion.resolucion != null && sancion.resolucion!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Resolución: ${sancion.resolucion}',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
          if (onResolve != null && sancion.activa) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onResolve,
                icon: const Icon(Icons.check_circle_outline, size: 18),
                label: const Text('Resolver / Levantar sanción'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
