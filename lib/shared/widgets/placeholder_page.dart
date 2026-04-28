import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Minimal placeholder for routes not yet implemented.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({super.key, required this.title, this.icon});

  final String title;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon ?? Icons.construction,
              size: 64, color: AppColors.textMuted),
          const SizedBox(height: AppSpacing.s16),
          Text(title, style: AppTextStyles.h2),
          const SizedBox(height: AppSpacing.s8),
          Text('Écran bientôt disponible.', style: AppTextStyles.body),
        ],
      ),
    );
  }
}
