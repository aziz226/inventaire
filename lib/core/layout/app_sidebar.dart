import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import 'nav_item.dart';

/// Left-side navigation used both inline (desktop) and inside a Drawer
/// (mobile / tablet). The active branch is highlighted via [activeIndex].
class AppSidebar extends StatelessWidget {
  const AppSidebar({
    super.key,
    required this.sections,
    required this.activeIndex,
    required this.onSelect,
    this.collapsed = false,
    this.width = 260,
  });

  /// Flattened list of sections. Selection index is computed across all
  /// items (ignoring section headers) to match `StatefulShellRoute`.
  final List<NavSection> sections;
  final int activeIndex;
  final ValueChanged<int> onSelect;
  final bool collapsed;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: collapsed ? 72 : width,
      color: AppColors.sidebarBackground,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Logo(collapsed: collapsed),
            const SizedBox(height: AppSpacing.s8),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    vertical: AppSpacing.s8, horizontal: AppSpacing.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: _buildSections(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSections() {
    final widgets = <Widget>[];
    int flatIndex = 0;

    for (var s = 0; s < sections.length; s++) {
      final section = sections[s];
      if (!collapsed) {
        widgets.add(Padding(
          padding: EdgeInsets.only(
            top: s == 0 ? AppSpacing.s4 : AppSpacing.s20,
            bottom: AppSpacing.s8,
            left: AppSpacing.s12,
          ),
          child: Text(
            section.title.toUpperCase(),
            style: AppTextStyles.label.copyWith(
              color: AppColors.sidebarSectionLabel,
              letterSpacing: 0.8,
            ),
          ),
        ));
      }
      for (final item in section.items) {
        final idx = flatIndex;
        widgets.add(_NavTile(
          item: item,
          selected: idx == activeIndex,
          collapsed: collapsed,
          onTap: () => onSelect(idx),
        ));
        flatIndex++;
      }
    }
    return widgets;
  }
}

class _Logo extends StatelessWidget {
  const _Logo({required this.collapsed});
  final bool collapsed;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 64,
      padding: EdgeInsets.symmetric(
        horizontal: collapsed ? AppSpacing.s16 : AppSpacing.s24,
      ),
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisAlignment: collapsed
            ? MainAxisAlignment.center
            : MainAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: const Icon(Icons.inventory_2,
                size: 18, color: AppColors.textInverse),
          ),
          if (!collapsed) ...[
            const SizedBox(width: AppSpacing.s12),
            Text(
              'Daoudy Telecom',
              style: AppTextStyles.h4.copyWith(color: AppColors.textInverse),
            ),
          ],
        ],
      ),
    );
  }
}

class _NavTile extends StatefulWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.collapsed,
    required this.onTap,
  });

  final NavItem item;
  final bool selected;
  final bool collapsed;
  final VoidCallback onTap;

  @override
  State<_NavTile> createState() => _NavTileState();
}

class _NavTileState extends State<_NavTile> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final Color bg = widget.selected
        ? AppColors.sidebarItemActiveBg
        : (_hover
            ? Colors.white.withValues(alpha: 0.06)
            : Colors.transparent);
    final Color fg = widget.selected
        ? AppColors.sidebarItemActive
        : AppColors.sidebarItemInactive;

    return Tooltip(
      message: widget.collapsed ? widget.item.label : '',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 2),
            padding: EdgeInsets.symmetric(
              horizontal: widget.collapsed ? 0 : AppSpacing.s12,
              vertical: AppSpacing.s12,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.circular(AppRadius.r8),
            ),
            child: Row(
              mainAxisAlignment: widget.collapsed
                  ? MainAxisAlignment.center
                  : MainAxisAlignment.start,
              children: [
                Icon(widget.item.icon, size: 20, color: fg),
                if (!widget.collapsed) ...[
                  const SizedBox(width: AppSpacing.s12),
                  Expanded(
                    child: Text(
                      widget.item.label,
                      style: AppTextStyles.subtitle.copyWith(color: fg),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
