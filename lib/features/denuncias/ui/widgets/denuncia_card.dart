import 'dart:convert';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/denuncia.dart';

class DenunciaCard extends StatelessWidget {
  final Denuncia denuncia;
  final VoidCallback? onPresentarDescargo;
  final VoidCallback? onAplicarSancion;

  const DenunciaCard({
    super.key,
    required this.denuncia,
    this.onPresentarDescargo,
    this.onAplicarSancion,
  });

  Color get _statusColor {
    if (denuncia.resuelta) return AppColors.success;
    if (denuncia.conDescargo) return AppColors.info;
    return AppColors.warning;
  }

  Widget? _buildFotoPreview(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      try {
        final bytes = base64Decode(url.split(',').last);
        return ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.memory(bytes,
              height: 120, width: double.infinity, fit: BoxFit.cover),
        );
      } catch (_) {
        return null;
      }
    }
    if (url.startsWith('http://') || url.startsWith('https://')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          url,
          height: 120,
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
    final preview = _buildFotoPreview(denuncia.fotoUrl);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: denuncia.esReincidente
              ? AppColors.error.withValues(alpha: 0.6)
              : AppColors.borderLight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              PlateBadge(placa: denuncia.placa),
              const SizedBox(width: 8),
              StatusPill(
                label: 'Inciso ${denuncia.codigoInfraccion})',
                color: AppColors.accent,
              ),
              const Spacer(),
              StatusPill(label: denuncia.estado, color: _statusColor),
            ],
          ),
          if (denuncia.esReincidente) ...[
            const SizedBox(height: AppSpacing.sm),
            const StatusPill(
              label: 'REINCIDENTE · Alerta de suspensión/retiro',
              color: AppColors.error,
              icon: Icons.warning_amber_rounded,
            ),
          ],
          const SizedBox(height: AppSpacing.md),
          Text(
            denuncia.tipoInfraccionNombre,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            denuncia.descripcion,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
          if (preview != null) ...[
            const SizedBox(height: AppSpacing.sm),
            preview,
          ],
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: 12,
            runSpacing: 6,
            children: [
              if (denuncia.usuarioNombre != null &&
                  denuncia.usuarioNombre!.isNotEmpty)
                _meta(Icons.person_outline, denuncia.usuarioNombre!),
              if (denuncia.ubicacion != null && denuncia.ubicacion!.isNotEmpty)
                _meta(Icons.location_on_outlined, denuncia.ubicacion!),
              if (denuncia.reportadoPorNombre != null &&
                  denuncia.reportadoPorNombre!.isNotEmpty)
                _meta(Icons.security, 'Por: ${denuncia.reportadoPorNombre}'),
              if (denuncia.fechaCreacion != null)
                _meta(
                  Icons.calendar_today,
                  DateFormatter.dateTime(denuncia.fechaCreacion),
                ),
            ],
          ),
          if (denuncia.descargo != null && denuncia.descargo!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.md),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.info.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Descargo del usuario:',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.info,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    denuncia.descargo!,
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
          if (onPresentarDescargo != null || onAplicarSancion != null) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (onPresentarDescargo != null &&
                    (denuncia.descargo == null ||
                        denuncia.descargo!.isEmpty) &&
                    !denuncia.resuelta)
                  TextButton.icon(
                    onPressed: onPresentarDescargo,
                    icon: const Icon(Icons.edit_note, size: 18),
                    label: const Text('Presentar descargo'),
                  ),
                if (onAplicarSancion != null && !denuncia.resuelta)
                  ElevatedButton.icon(
                    onPressed: onAplicarSancion,
                    icon: const Icon(Icons.gavel, size: 16),
                    label: const Text('Resolver / Sancionar'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(160, 40),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _meta(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
