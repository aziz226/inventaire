import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/responsive/breakpoints.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';

/// Standard list/detail/form page header.
class PageHeader extends StatelessWidget {
  const PageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.breadcrumbs = const [],
    this.actions = const [],
    this.showBack = false,
  });

  final String title;
  final String? subtitle;
  final List<String> breadcrumbs;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);

    final titleRow = Row(
      children: [
        if (showBack)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s8),
            child: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => context.canPop()
                  ? context.pop()
                  : context.go('/dashboard'),
              tooltip: 'Retour',
            ),
          ),
        Expanded(child: Text(title, style: AppTextStyles.h2)),
      ],
    );

    final left = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (breadcrumbs.isNotEmpty) ...[
          _Breadcrumbs(items: breadcrumbs),
          const SizedBox(height: AppSpacing.s8),
        ],
        titleRow,
        if (subtitle case final s?) ...[
          const SizedBox(height: AppSpacing.s4),
          Padding(
            padding: EdgeInsets.only(left: showBack ? 52 : 0),
            child: Text(s, style: AppTextStyles.body),
          ),
        ],
      ],
    );

    final right = Wrap(spacing: AppSpacing.s8, children: actions);

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          left,
          if (actions.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.s12),
            right,
          ],
        ],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(child: left),
        right,
      ],
    );
  }
}

class _Breadcrumbs extends StatelessWidget {
  const _Breadcrumbs({required this.items});
  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < items.length; i++) ...[
          Text(
            items[i],
            style: AppTextStyles.caption.copyWith(
              color: i == items.length - 1
                  ? AppColors.textPrimary
                  : AppColors.textMuted,
              fontWeight: i == items.length - 1
                  ? FontWeight.w600
                  : FontWeight.w400,
            ),
          ),
          if (i < items.length - 1)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.chevron_right,
                size: 14,
                color: AppColors.textMuted,
              ),
            ),
        ],
      ],
    );
  }
}
