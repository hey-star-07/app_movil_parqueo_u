import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../models/area.dart';

class AvailabilityIndicator extends StatelessWidget {
  final AreaSemaforo semaforo;
  final bool showLabel;

  const AvailabilityIndicator({
    super.key,
    required this.semaforo,
    this.showLabel = true,
  });

  Color get color {
    switch (semaforo) {
      case AreaSemaforo.disponible:
        return AppColors.disponible;
      case AreaSemaforo.porLlenarse:
        return AppColors.porLlenarse;
      case AreaSemaforo.sinCupo:
        return AppColors.sinCupo;
    }
  }

  String get label {
    switch (semaforo) {
      case AreaSemaforo.disponible:
        return 'DISPONIBLE';
      case AreaSemaforo.porLlenarse:
        return 'POR LLENARSE';
      case AreaSemaforo.sinCupo:
        return 'SIN CUPO';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          if (showLabel) ...[
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
