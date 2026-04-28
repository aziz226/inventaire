import 'package:flutter/material.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// Split-screen auth shell:
/// - Desktop: left panel = orange illustration area, right panel = form card.
/// - Mobile : form card only, centered.
class AuthLayout extends StatelessWidget {
  const AuthLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.footer,
  });

  final String title;
  final String subtitle;
  final Widget body;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);

    final form = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _Brand(),
              const SizedBox(height: AppSpacing.s32),
              Text(title, style: AppTextStyles.h2),
              const SizedBox(height: AppSpacing.s8),
              Text(subtitle, style: AppTextStyles.body),
              const SizedBox(height: AppSpacing.s24),
              body,
              if (footer != null) ...[
                const SizedBox(height: AppSpacing.s24),
                Center(child: footer!),
              ],
            ],
          ),
        ),
      ),
    );

    if (!isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: SafeArea(child: form),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Row(
        children: [
          const Expanded(flex: 1, child: _IllustrationPanel()),
          Expanded(flex: 1, child: form),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppRadius.r8),
          ),
          child: const Icon(Icons.inventory_2,
              size: 20, color: AppColors.textInverse),
        ),
        const SizedBox(width: AppSpacing.s12),
        Text(
          'Daoudy Telecom',
          style: AppTextStyles.h3.copyWith(color: AppColors.textPrimary),
        ),
      ],
    );
  }
}

class _IllustrationPanel extends StatelessWidget {
  const _IllustrationPanel();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(AppRadius.r8),
                    ),
                    child: const Icon(Icons.inventory_2,
                        size: 20, color: AppColors.textInverse),
                  ),
                  const SizedBox(width: AppSpacing.s12),
                  Text(
                    'Daoudy Telecom',
                    style: AppTextStyles.h3
                        .copyWith(color: AppColors.textInverse),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                'Développez votre activité avec\nDaoudy Telecom.',
                style: AppTextStyles.h1.copyWith(
                  color: AppColors.textInverse,
                  fontSize: 36,
                ),
              ),
              const SizedBox(height: AppSpacing.s16),
              Text(
                'Gestion puissante du stock, des ventes et de la clientèle à portée de main.',
                style: AppTextStyles.body.copyWith(
                  color: Colors.white.withValues(alpha: 0.85),
                ),
              ),
              const Spacer(flex: 2),
              // Decorative bubble cluster (pure CSS-style shapes).
              Center(
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    _bubble(220, 0.10),
                    _bubble(150, 0.16),
                    _bubble(80, 0.24),
                    const Icon(Icons.shopping_bag_outlined,
                        size: 40, color: AppColors.textInverse),
                  ],
                ),
              ),
              const Spacer(flex: 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bubble(double size, double alpha) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: alpha),
        shape: BoxShape.circle,
      ),
    );
  }
}
