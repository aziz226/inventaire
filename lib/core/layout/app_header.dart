import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/presentation/providers/auth_providers.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class AppHeader extends ConsumerWidget implements PreferredSizeWidget {
  const AppHeader({super.key, this.onMenuPressed, this.showMenu = false});

  final VoidCallback? onMenuPressed;
  final bool showMenu;

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: AppColors.surface,
      elevation: 0,
      child: Container(
        decoration: const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s16),
        child: Row(
          children: [
            if (showMenu)
              IconButton(
                icon: const Icon(Icons.menu),
                onPressed: onMenuPressed,
                tooltip: 'Menu',
              ),
            // (no-op anchor pour maintenir la logique)
            if (showMenu) const SizedBox(width: AppSpacing.s8),
            Expanded(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: TextField(
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 20),
                    hintText: 'Rechercher produits, commandes, clients…',
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s12,
                      vertical: AppSpacing.s12,
                    ),
                    fillColor: AppColors.background,
                    filled: true,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.r8),
                      borderSide: BorderSide.none,
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.r8),
                      borderSide:
                          const BorderSide(color: AppColors.primary, width: 1),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.s16),
            _IconAction(icon: Icons.dark_mode_outlined, onTap: () {}),
            _IconAction(
              icon: Icons.notifications_none_outlined,
              onTap: () {},
              badge: true,
            ),
            const SizedBox(width: AppSpacing.s8),
            _UserChip(),
            IconButton(
              icon: const Icon(Icons.logout, color: AppColors.textSecondary),
              tooltip: 'Déconnexion',
              onPressed: () async {
                await ref.read(authRepositoryProvider).signOut();
                // La redirection vers /auth/login est automatique
                // grâce à l'auth guard du router.
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _IconAction extends StatelessWidget {
  const _IconAction({required this.icon, required this.onTap, this.badge = false});

  final IconData icon;
  final VoidCallback onTap;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Stack(
        children: [
          IconButton(
            icon: Icon(icon, color: AppColors.textSecondary),
            onPressed: onTap,
          ),
          if (badge)
            Positioned(
              right: 10,
              top: 10,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _UserChip extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final fullName = user?.userMetadata?['full_name'] as String?;
    final email = user?.email ?? '';
    final displayName = (fullName != null && fullName.isNotEmpty)
        ? fullName
        : (email.isNotEmpty ? email.split('@').first : 'Utilisateur');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s8),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primarySurface,
            child: Icon(Icons.person, color: AppColors.primary, size: 20),
          ),
          const SizedBox(width: AppSpacing.s8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(displayName, style: AppTextStyles.subtitle),
              Text(
                email.isNotEmpty ? email : 'Administrateur',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
