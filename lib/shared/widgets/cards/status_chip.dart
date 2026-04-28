import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_typography.dart';

enum StatusChipKind { success, warning, danger, info, neutral }

class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label, required this.kind});

  final String label;
  final StatusChipKind kind;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = _colors(kind);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s8,
        vertical: AppSpacing.s4,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.r6),
      ),
      child: Text(
        label,
        style: AppTextStyles.label.copyWith(color: fg),
      ),
    );
  }

  (Color, Color) _colors(StatusChipKind k) {
    switch (k) {
      case StatusChipKind.success:
        return (AppColors.success, AppColors.successSurface);
      case StatusChipKind.warning:
        return (AppColors.primaryDark, AppColors.warningSurface);
      case StatusChipKind.danger:
        return (AppColors.danger, AppColors.dangerSurface);
      case StatusChipKind.info:
        return (AppColors.info, AppColors.infoSurface);
      case StatusChipKind.neutral:
        return (AppColors.textSecondary, AppColors.divider);
    }
  }
}
