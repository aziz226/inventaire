import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/contact.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../providers/contacts_providers.dart';

class ContactDetailPage extends ConsumerWidget {
  const ContactDetailPage({super.key, required this.kind, required this.id});

  final ContactKind kind;
  final String id;

  String get _basePath =>
      kind == ContactKind.customer ? '/customers' : '/suppliers';
  String get _label =>
      kind == ContactKind.customer ? 'Clients' : 'Fournisseurs';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = ref.watch(contactByIdProvider((kind: kind, id: id)));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (c == null) {
      return Padding(
        padding: EdgeInsets.all(sidePadding),
        child: EmptyState(
          icon: Icons.person_off_outlined,
          title: kind == ContactKind.customer
              ? 'Client introuvable'
              : 'Fournisseur introuvable',
          action: PrimaryButton(
            label: 'Retour',
            onPressed: () => context.go(_basePath),
          ),
        ),
      );
    }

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
            title: c.name,
            subtitle: c.company,
            breadcrumbs: ['Tableau de bord', _label, c.name],
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Modifier',
                icon: Icons.edit_outlined,
                onPressed: () => context.go('$_basePath/${c.id}/edit'),
                variant: PrimaryButtonVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          AppCard(
            child: Row(
              children: [
                CircleAvatar(
                  radius: 32,
                  backgroundColor: kind == ContactKind.customer
                      ? AppColors.infoSurface
                      : AppColors.primarySurface,
                  child: Text(
                    c.initials,
                    style: AppTextStyles.h3.copyWith(
                      color: kind == ContactKind.customer
                          ? AppColors.info
                          : AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.s20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.name, style: AppTextStyles.h3),
                      Text(c.company, style: AppTextStyles.body),
                      const SizedBox(height: AppSpacing.s8),
                      Wrap(
                        spacing: AppSpacing.s16,
                        runSpacing: AppSpacing.s4,
                        children: [
                          _Icon(Icons.mail_outline, c.email),
                          _Icon(Icons.phone_outlined, c.phone),
                          _Icon(Icons.place_outlined, '${c.city}, ${c.country}'),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.s24),
          AppCard(
            title: 'Activité',
            child: LayoutBuilder(
              builder: (ctx, constraints) {
                final wide = constraints.maxWidth >= 600;
                final stats = <Widget>[
                  _StatTile(
                    label: kind == ContactKind.customer
                        ? 'Total dépensé'
                        : 'Total facturé',
                    value: AppFormatters.currency(c.totalAmount),
                    color: AppColors.primary,
                  ),
                  _StatTile(
                    label: kind == ContactKind.customer
                        ? 'Commandes'
                        : 'Achats',
                    value: AppFormatters.number(c.transactionCount),
                    color: AppColors.info,
                  ),
                  _StatTile(
                    label: kind == ContactKind.customer
                        ? 'Client depuis'
                        : 'Fournisseur depuis',
                    value: AppFormatters.shortDate(c.createdAt),
                    color: AppColors.success,
                  ),
                ];
                return wide
                    ? Row(
                        children: [
                          for (var i = 0; i < stats.length; i++) ...[
                            if (i > 0) const SizedBox(width: AppSpacing.s16),
                            Expanded(child: stats[i]),
                          ],
                        ],
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < stats.length; i++) ...[
                            if (i > 0) const SizedBox(height: AppSpacing.s16),
                            stats[i],
                          ],
                        ],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Icon extends StatelessWidget {
  const _Icon(this.icon, this.text);
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 4),
        Text(text, style: AppTextStyles.caption),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.s16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppRadius.r8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.s4),
          Text(value, style: AppTextStyles.h4.copyWith(color: color)),
        ],
      ),
    );
  }
}
