import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/status_pill.dart';
import '../../models/whitelist_entry.dart';

class EmailTile extends StatelessWidget {
  final WhitelistEntry entry;
  final VoidCallback onDelete;

  const EmailTile({
    super.key,
    required this.entry,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: (entry.activo ? AppColors.primary : AppColors.textSecondary)
                  .withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              Icons.mark_email_read_outlined,
              color: entry.activo ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.correo,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (entry.rol != null && entry.rol!.isNotEmpty)
                      StatusPill(
                        label: entry.rol!,
                        color: AppColors.primary,
                      ),
                    if (entry.tipoUsuario != null &&
                        entry.tipoUsuario!.isNotEmpty)
                      StatusPill(
                        label: entry.tipoUsuario!,
                        color: AppColors.secondary,
                      ),
                    StatusPill(
                      label: entry.tieneCuenta ? 'Con cuenta' : 'Autorizado',
                      color: entry.tieneCuenta
                          ? AppColors.success
                          : AppColors.info,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            tooltip: 'Eliminar de lista blanca',
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
