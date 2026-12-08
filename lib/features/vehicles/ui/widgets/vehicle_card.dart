import 'dart:convert';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/plate_badge.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/vehicle.dart';

class VehicleCard extends StatelessWidget {
  final Vehicle vehicle;
  final VoidCallback? onUploadPhoto;
  final VoidCallback? onToggleStatus;

  const VehicleCard({
    super.key,
    required this.vehicle,
    this.onUploadPhoto,
    this.onToggleStatus,
  });

  IconData get _vehicleIcon {
    switch (vehicle.tipoVehiculoId) {
      case 2:
        return Icons.two_wheeler;
      case 3:
        return Icons.agriculture;
      case 5:
        return Icons.local_shipping;
      default:
        return Icons.directions_car;
    }
  }

  Widget? _buildPhotoPreview(String? url) {
    if (url == null || url.isEmpty) return null;
    if (url.startsWith('data:image')) {
      try {
        final bytes = base64Decode(url.split(',').last);
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.memory(
            bytes,
            height: 150,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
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
    final hasPhoto = vehicle.fotoUrl != null && vehicle.fotoUrl!.isNotEmpty;
    final preview = _buildPhotoPreview(vehicle.fotoUrl);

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
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_vehicleIcon, color: AppColors.primary, size: 28),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PlateBadge(placa: vehicle.placa, compact: true),
                        StatusPill(
                          label: vehicle.tipoLabel,
                          color: AppColors.secondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [vehicle.marca, vehicle.modelo, vehicle.color]
                          .where((e) => e != null && e.isNotEmpty)
                          .join(' · '),
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              StatusPill(
                label: vehicle.activo ? 'Activo' : 'Inactivo',
                color: vehicle.activo ? AppColors.success : AppColors.error,
              ),
            ],
          ),
          if (vehicle.propietario != null &&
              vehicle.propietario!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                const Icon(Icons.person_outline,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 6),
                Text(
                  'Propietario: ${vehicle.propietario}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          if (preview != null) ...[
            const SizedBox(height: AppSpacing.md),
            preview,
          ],
          const SizedBox(height: AppSpacing.md),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: hasPhoto
                  ? AppColors.success.withValues(alpha: 0.08)
                  : AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
            ),
            child: Row(
              children: [
                Icon(
                  hasPhoto
                      ? Icons.verified_outlined
                      : Icons.photo_camera_outlined,
                  size: 18,
                  color: hasPhoto ? AppColors.success : AppColors.warning,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hasPhoto
                        ? 'Foto con matrícula registrada'
                        : 'Falta foto del vehículo con matrícula',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: hasPhoto
                          ? AppColors.success
                          : Colors.amber.shade900,
                    ),
                  ),
                ),
                if (onUploadPhoto != null)
                  TextButton.icon(
                    onPressed: onUploadPhoto,
                    icon: const Icon(Icons.camera_alt_outlined, size: 16),
                    label: Text(hasPhoto ? 'Cambiar' : 'Subir foto'),
                  ),
                if (onToggleStatus != null)
                  TextButton(
                    onPressed: onToggleStatus,
                    child: Text(vehicle.activo ? 'Deshabilitar' : 'Habilitar'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
