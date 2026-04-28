import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/utils/formatters.dart';
import '../../models/kpi_data.dart';
import 'app_card.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({super.key, required this.data});

  final KpiData data;

  @override
  Widget build(BuildContext context) {
    final deltaPositive = data.deltaPercent >= 0;
    final deltaColor =
        deltaPositive ? AppColors.success : AppColors.danger;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.s20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _IconTile(icon: data.icon, color: data.accent),
          const SizedBox(width: AppSpacing.s16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(data.label, style: AppTextStyles.body),
                const SizedBox(height: AppSpacing.s4),
                // FittedBox : la valeur se réduit automatiquement pour tenir
                // sur une ligne, plutôt que d'être tronquée avec "…".
                // Essentiel pour les montants comptables précis.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    data.value,
                    style: AppTextStyles.h3,
                    maxLines: 1,
                  ),
                ),
                const SizedBox(height: AppSpacing.s8),
                Row(
                  children: [
                    // Le badge pourcentage ne s'affiche que si la variation
                    // est significative — évite d'afficher "+0,0 %" quand
                    // il n'y a rien à comparer.
                    if (data.deltaPercent.abs() >= 0.1) ...[
                      Icon(
                        deltaPositive
                            ? Icons.arrow_upward
                            : Icons.arrow_downward,
                        size: 14,
                        color: deltaColor,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        AppFormatters.percent(data.deltaPercent),
                        style: AppTextStyles.label.copyWith(color: deltaColor),
                      ),
                      const SizedBox(width: AppSpacing.s4),
                    ],
                    Flexible(
                      child: Text(
                        data.deltaLabel,
                        style: AppTextStyles.caption,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  const _IconTile({required this.icon, required this.color});
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.r10),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
