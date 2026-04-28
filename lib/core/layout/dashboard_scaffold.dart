import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../responsive/breakpoints.dart';
import '../theme/app_colors.dart';
import 'app_header.dart';
import 'app_sidebar.dart';
import 'nav_item.dart';

/// Persistent shell around every dashboard route.
///
/// - Desktop (≥1024): inline sidebar + content in a Row.
/// - Tablet / Mobile (<1024): sidebar moves to a Drawer, hamburger in header.
class DashboardScaffold extends StatelessWidget {
  const DashboardScaffold({
    super.key,
    required this.navigationShell,
    required this.sections,
  });

  final StatefulNavigationShell navigationShell;
  final List<NavSection> sections;

  @override
  Widget build(BuildContext context) {
    final isDesktop = Breakpoints.isDesktop(context);
    final isLarge = Breakpoints.isLargeDesktop(context);

    final sidebar = AppSidebar(
      sections: sections,
      activeIndex: navigationShell.currentIndex,
      collapsed: !isLarge && isDesktop, // collapse between 1024 and 1440
      onSelect: (i) {
        navigationShell.goBranch(i, initialLocation: i == navigationShell.currentIndex);
      },
    );

    if (isDesktop) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            sidebar,
            Expanded(
              child: Column(
                children: [
                  const AppHeader(),
                  Expanded(child: navigationShell),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // Mobile / tablet: sidebar in drawer.
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: Drawer(
        backgroundColor: AppColors.sidebarBackground,
        width: 260,
        child: AppSidebar(
          sections: sections,
          activeIndex: navigationShell.currentIndex,
          onSelect: (i) {
            navigationShell.goBranch(i,
                initialLocation: i == navigationShell.currentIndex);
            Navigator.of(context).pop();
          },
        ),
      ),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(64),
        child: Builder(
          builder: (ctx) => AppHeader(
            showMenu: true,
            onMenuPressed: () => Scaffold.of(ctx).openDrawer(),
          ),
        ),
      ),
      body: navigationShell,
    );
  }
}
