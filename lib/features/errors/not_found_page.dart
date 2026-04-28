import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../shared/widgets/buttons/primary_button.dart';

class NotFoundPage extends StatelessWidget {
  const NotFoundPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.s32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: AppColors.primarySurface,
                    borderRadius: BorderRadius.circular(AppRadius.r24),
                  ),
                  child: Center(
                    child: Text(
                      '404',
                      style: AppTextStyles.h1.copyWith(
                        fontSize: 52,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.s24),
                Text('Page introuvable', style: AppTextStyles.h2),
                const SizedBox(height: AppSpacing.s8),
                Text(
                  "La page que vous recherchez n'existe pas ou a été déplacée.",
                  style: AppTextStyles.body,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s24),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PrimaryButton(
                      label: 'Retour',
                      icon: Icons.arrow_back,
                      onPressed: () => context.canPop()
                          ? context.pop()
                          : context.go('/dashboard'),
                      variant: PrimaryButtonVariant.outlined,
                    ),
                    const SizedBox(width: AppSpacing.s12),
                    PrimaryButton(
                      label: 'Tableau de bord',
                      icon: Icons.home_outlined,
                      onPressed: () => context.go('/dashboard'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
