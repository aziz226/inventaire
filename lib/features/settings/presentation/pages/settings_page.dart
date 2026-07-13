import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/inputs/app_text_field.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../auth/presentation/providers/auth_providers.dart';

/// Minimal local UI state for the preferences form.
final _notifEmail = StateProvider<bool>((_) => true);
final _notifPush = StateProvider<bool>((_) => false);
final _notifSms = StateProvider<bool>((_) => false);
final _darkMode = StateProvider<bool>((_) => false);
final _compactMode = StateProvider<bool>((_) => false);

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sidePadding,
        AppSpacing.s24,
        sidePadding,
        AppSpacing.s32,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: 'Paramètres',
            subtitle: 'Gérez votre profil, votre sécurité et vos préférences.',
            breadcrumbs: const ['Tableau de bord', 'Paramètres'],
          ),
          const SizedBox(height: AppSpacing.s24),
          const _Profile(),
          const SizedBox(height: AppSpacing.s16),
          const _Security(),
          const SizedBox(height: AppSpacing.s16),
          _Notifications(ref: ref),
          const SizedBox(height: AppSpacing.s16),
          _Appearance(ref: ref),
        ],
      ),
    );
  }
}

class _Profile extends ConsumerWidget {
  const _Profile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final fullName = user?.userMetadata?['full_name'] as String? ?? '';
    final email = user?.email ?? '';

    return AppCard(
      title: 'Profil',
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.primarySurface,
                child: Icon(Icons.person,
                    color: AppColors.primary, size: 32),
              ),
              const SizedBox(width: AppSpacing.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(fullName.isNotEmpty ? fullName : 'Utilisateur', style: AppTextStyles.h4),
                    Text(email, style: AppTextStyles.body),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.upload_outlined, size: 18),
                label: const Text('Charger une photo'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s20),
          if (Breakpoints.isMobile(context))
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(label: 'Nom complet', hintText: fullName),
                const SizedBox(height: AppSpacing.s16),
                AppTextField(label: 'E-mail', hintText: email),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                      label: 'Nom complet', hintText: fullName),
                ),
                const SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: AppTextField(
                      label: 'E-mail', hintText: email),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              PrimaryButton(
                label: 'Enregistrer le profil',
                icon: Icons.check,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Security extends StatelessWidget {
  const _Security();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      title: 'Sécurité',
      child: Column(
        children: [
          if (Breakpoints.isMobile(context))
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: const [
                AppTextField(
                    label: 'Mot de passe actuel',
                    obscureText: true,
                    hintText: '••••••••'),
                SizedBox(height: AppSpacing.s16),
                AppTextField(
                    label: 'Nouveau mot de passe',
                    obscureText: true,
                    hintText: '••••••••'),
                SizedBox(height: AppSpacing.s16),
                AppTextField(
                    label: 'Confirmer le mot de passe',
                    obscureText: true,
                    hintText: '••••••••'),
              ],
            )
          else
            const Row(
              children: [
                Expanded(
                  child: AppTextField(
                      label: 'Mot de passe actuel',
                      obscureText: true,
                      hintText: '••••••••'),
                ),
                SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: AppTextField(
                      label: 'Nouveau mot de passe',
                      obscureText: true,
                      hintText: '••••••••'),
                ),
                SizedBox(width: AppSpacing.s16),
                Expanded(
                  child: AppTextField(
                      label: 'Confirmer',
                      obscureText: true,
                      hintText: '••••••••'),
                ),
              ],
            ),
          const SizedBox(height: AppSpacing.s20),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              PrimaryButton(
                label: 'Mettre à jour le mot de passe',
                icon: Icons.lock_outline,
                onPressed: () {},
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Notifications extends ConsumerWidget {
  const _Notifications({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef _) {
    return AppCard(
      title: 'Notifications',
      child: Column(
        children: [
          _Toggle(
            title: 'Notifications par e-mail',
            subtitle: 'Nouvelles commandes, factures et rapports.',
            value: ref.watch(_notifEmail),
            onChanged: (v) => ref.read(_notifEmail.notifier).state = v,
          ),
          _Toggle(
            title: 'Notifications push',
            subtitle: 'Alertes temps réel sur vos appareils.',
            value: ref.watch(_notifPush),
            onChanged: (v) => ref.read(_notifPush.notifier).state = v,
          ),
          _Toggle(
            title: 'Notifications SMS',
            subtitle: 'Alertes critiques uniquement.',
            value: ref.watch(_notifSms),
            onChanged: (v) => ref.read(_notifSms.notifier).state = v,
          ),
        ],
      ),
    );
  }
}

class _Appearance extends ConsumerWidget {
  const _Appearance({required this.ref});
  final WidgetRef ref;

  @override
  Widget build(BuildContext context, WidgetRef _) {
    return AppCard(
      title: 'Apparence',
      child: Column(
        children: [
          _Toggle(
            title: 'Mode sombre',
            subtitle: 'Réduire la fatigue oculaire en faible luminosité.',
            value: ref.watch(_darkMode),
            onChanged: (v) => ref.read(_darkMode.notifier).state = v,
          ),
          _Toggle(
            title: 'Disposition compacte',
            subtitle: 'Tables et cartes plus denses sur grands écrans.',
            value: ref.watch(_compactMode),
            onChanged: (v) => ref.read(_compactMode.notifier).state = v,
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.subtitle),
                Text(subtitle, style: AppTextStyles.caption),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
