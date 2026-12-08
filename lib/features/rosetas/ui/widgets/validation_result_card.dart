import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../models/roseta_validation.dart';

class ValidationResultCard extends StatelessWidget {
  final RosetaValidation validation;
  const ValidationResultCard({super.key, required this.validation});

  @override
  Widget build(BuildContext context) {
    final ok = validation.autorizado;
    final color = ok ? AppColors.success : AppColors.error;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: color, width: 2),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.10),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppSpacing.radiusLg),
                topRight: Radius.circular(AppSpacing.radiusLg),
              ),
              border: const Border(
                bottom: BorderSide(color: AppColors.border, width: 1),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  ok ? Icons.check_circle : Icons.cancel,
                  color: color,
                  size: 48,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        validation.resultado,
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        validation.motivo,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _row('Placa', validation.placa),
                if (validation.areaCodigo != null)
                  _row('Área autorizada', validation.areaCodigo!),
                if (validation.estadoRoseta != null)
                  _row('Estado roseta', validation.estadoRoseta!,
                      color: validation.estadoRoseta == 'VIGENTE'
                          ? AppColors.success
                          : AppColors.error),
                if (validation.vigenciaFin != null)
                  _row('Vence', DateFormatter.date(validation.vigenciaFin)),
                _row(
                  'Cupo disponible',
                  '${validation.cupoDisponible}',
                  color: validation.cupoDisponible > 0
                      ? AppColors.success
                      : AppColors.error,
                ),
                _row(
                  'Sanción activa',
                  validation.sancionActiva ? 'Sí' : 'No',
                  color: validation.sancionActiva
                      ? AppColors.error
                      : AppColors.success,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text(label,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textSecondary,
              )),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: color ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}