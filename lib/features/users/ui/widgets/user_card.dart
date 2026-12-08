import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/user_detail.dart';

class UserCard extends StatelessWidget {
  final UserDetail user;
  final VoidCallback onToggle;
  final VoidCallback? onTap;

  const UserCard({
    super.key,
    required this.user,
    required this.onToggle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          border: Border.all(color: AppColors.borderLight),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: AppColors.primary.withValues(alpha: 0.1),
              child: Text(
                user.nombre.isNotEmpty ? user.nombre[0].toUpperCase() : '?',
                style: const TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.nombreCompleto,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${user.correo} · CI ${user.ci}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      StatusPill(label: user.rol, color: AppColors.primary),
                      if (user.tipoUsuario != null &&
                          user.tipoUsuario!.isNotEmpty)
                        StatusPill(
                          label: user.tipoUsuario!,
                          color: AppColors.secondary,
                        ),
                      StatusPill(
                        label: user.estado,
                        color: user.activo ? AppColors.success : AppColors.error,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                user.activo ? Icons.toggle_on : Icons.toggle_off,
                color: user.activo ? AppColors.success : AppColors.textSecondary,
                size: 34,
              ),
              onPressed: onToggle,
              tooltip: user.activo ? 'Deshabilitar' : 'Habilitar',
            ),
          ],
        ),
      ),
    );
  }
}
