import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

class SocialLoginRow extends StatelessWidget {
  const SocialLoginRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: Divider(color: AppColors.border)),
            Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
              child: Text('ou continuer avec', style: AppTextStyles.caption),
            ),
            const Expanded(child: Divider(color: AppColors.border)),
          ],
        ),
        const SizedBox(height: AppSpacing.s16),
        Row(
          children: [
            Expanded(child: _SocialButton(label: 'Google', icon: Icons.g_mobiledata, onTap: () {})),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: _SocialButton(label: 'Apple', icon: Icons.apple, onTap: () {})),
            const SizedBox(width: AppSpacing.s12),
            Expanded(child: _SocialButton(label: 'Facebook', icon: Icons.facebook, onTap: () {})),
          ],
        ),
      ],
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.s12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 22, color: AppColors.textPrimary),
          const SizedBox(width: 6),
          Text(
            label,
            style: AppTextStyles.subtitle,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
