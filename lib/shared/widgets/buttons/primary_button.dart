import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';

class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.variant = PrimaryButtonVariant.filled,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final PrimaryButtonVariant variant;

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.textInverse,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18),
                const SizedBox(width: AppSpacing.s8),
              ],
              Text(label),
            ],
          );

    final handler = loading ? null : onPressed;

    switch (variant) {
      case PrimaryButtonVariant.filled:
        return ElevatedButton(onPressed: handler, child: child);
      case PrimaryButtonVariant.outlined:
        return OutlinedButton(onPressed: handler, child: child);
      case PrimaryButtonVariant.ghost:
        return TextButton(onPressed: handler, child: child);
    }
  }
}

enum PrimaryButtonVariant { filled, outlined, ghost }
