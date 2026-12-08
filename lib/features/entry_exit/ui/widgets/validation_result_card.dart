import 'dart:convert';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/utils/schedule_helper.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/validation_result.dart';

class ValidationResultCard extends StatelessWidget {
  final ValidationResult validation;
  const ValidationResultCard({super.key, required this.validation});

  Widget? _buildFoto(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      try {
        final bytes = base64Decode(url.split(',').last);
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(bytes,
              height: 150, width: double.infinity, fit: BoxFit.cover),
        );
      } catch (_) {
        return null;
      }
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.network(
          url,
          height: 150,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
      );
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final ok = validation.autorizado;
    final color = ok ? AppColors.success : AppColors.error;
    final schedule =
        ScheduleHelper.evaluate(tipoUsuario: validation.tipoUsuario);
    final fotoWidget = _buildFoto(validation.fotoUrl);

    final tieneAlerta = validation.sancionActiva || validation.denunciaActiva;
    final textoSancionDenuncia = validation.sancionActiva &&
            validation.denunciaActiva
        ? 'Sanción activa · ${validation.denunciasCount} denuncia(s)'
        : validation.sancionActiva
            ? 'Sanción ACTIVA'
            : validation.denunciaActiva
                ? '${validation.denunciasCount} denuncia(s) pendiente(s)'
                : 'Sin sanciones ni denuncias';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: color, width: 1.8),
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
                bottom: BorderSide(color: AppColors.borderLight),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  ok ? Icons.check_circle : Icons.cancel,
                  color: color,
                  size: 40,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        validation.resultado,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    PlateBadge(placa: validation.placa),
                    const Spacer(),
                    if (validation.areaCodigo != null)
                      StatusPill(
                        label: 'Área ${validation.areaCodigo}',
                        color: AppColors.primary,
                      ),
                  ],
                ),
                if (fotoWidget != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  fotoWidget,
                ] else ...[
                  const SizedBox(height: AppSpacing.sm),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceMuted,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.no_photography_outlined,
                            size: 16, color: AppColors.textSecondary),
                        SizedBox(width: 8),
                        Text(
                          'Foto del vehículo con matrícula no cargada aún',
                          style: TextStyle(
                              fontSize: 11.5, color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                _row('Nombre del conductor',
                    validation.nombreUsuario ?? 'No registrado'),
                _row('Número de licencia',
                    validation.licenciaUsuario ?? 'No registrado'),
                _row(
                    'Tipo de vehículo', validation.tipoVehiculo ?? 'Automóvil'),
                _row('Marca', validation.marca ?? '—'),
                _row('Color', validation.color ?? '—'),
                _row(
                  'Estado de la roseta',
                  validation.estadoRoseta ?? 'SIN ROSETA',
                  color: validation.estadoRoseta == 'VIGENTE'
                      ? AppColors.success
                      : AppColors.error,
                ),
                if (validation.vigenciaFin != null)
                  _row(
                    'Vigencia restante',
                    '${DateFormatter.date(validation.vigenciaFin)} (${validation.diasRestantesTexto})',
                  ),
                _row(
                  'Sanción / Denuncia',
                  textoSancionDenuncia,
                  color: tieneAlerta ? AppColors.error : AppColors.success,
                ),
                _row(
                  'Cupo disponible',
                  '${validation.cupoDisponible} espacios',
                  color: validation.cupoDisponible > 0
                      ? AppColors.success
                      : AppColors.error,
                ),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: (schedule.permitido
                            ? AppColors.success
                            : AppColors.error)
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        schedule.permitido
                            ? Icons.schedule
                            : Icons.warning_amber_rounded,
                        size: 18,
                        color: schedule.permitido
                            ? AppColors.success
                            : AppColors.error,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          schedule.permitido
                              ? 'Dentro del horario disponible (${schedule.rangoLabel})'
                              : 'Fuera de horario (${schedule.rangoLabel})',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: schedule.permitido
                                ? AppColors.success
                                : AppColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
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
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: color ?? AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
