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
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/contacts_providers.dart';

/// Shared list page used by both Customers and Suppliers.
class ContactsListPage extends ConsumerWidget {
  const ContactsListPage({super.key, required this.kind});

  final ContactKind kind;

  String get _label => kind == ContactKind.customer ? 'Clients' : 'Fournisseurs';
  String get _basePath =>
      kind == ContactKind.customer ? '/customers' : '/suppliers';
  String get _singular => kind == ContactKind.customer ? 'client' : 'fournisseur';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(filteredContactsProvider(kind));
    final total = ref.watch(contactsProvider(kind)).length;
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
            title: _label,
            subtitle: kind == ContactKind.customer
                ? 'Les personnes et entreprises à qui vous vendez.'
                : 'Les personnes et entreprises auprès de qui vous achetez.',
            breadcrumbs: ['Tableau de bord', _label],
            actions: [
              PrimaryButton(
                label: 'Exporter',
                icon: Icons.file_download_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Ajouter un $_singular',
                icon: Icons.add,
                onPressed: () => context.go('$_basePath/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          TextField(
            onChanged: (v) =>
                ref.read(contactsQueryProvider(kind).notifier).state = v,
            decoration: InputDecoration(
              hintText: 'Rechercher par nom, e-mail ou entreprise…',
              prefixIcon: const Icon(Icons.search, size: 20),
              fillColor: AppColors.surface,
              filled: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s12,
                vertical: AppSpacing.s12,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s16),
          if (list.isEmpty)
            AppCard(
              child: EmptyState(
                icon: Icons.people_outline,
                title: total == 0
                    ? 'Aucun $_singular pour l\'instant'
                    : 'Aucun $_singular ne correspond à votre recherche',
                action: total == 0
                    ? PrimaryButton(
                        label: 'Ajouter un $_singular',
                        icon: Icons.add,
                        onPressed: () => context.go('$_basePath/new'),
                      )
                    : null,
              ),
            )
          else
            AppCard(
              padding: EdgeInsets.zero,
              child: AppDataTable(
                columns: [
                  'Nom',
                  'Entreprise',
                  'Contact',
                  'Localisation',
                  kind == ContactKind.customer ? 'Dépensé' : 'Facturé',
                  'Commandes',
                  'Actions',
                ],
                rows: [
                  for (final c in list)
                    [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: kind == ContactKind.customer
                                ? AppColors.infoSurface
                                : AppColors.primarySurface,
                            child: Text(
                              c.initials,
                              style: AppTextStyles.label.copyWith(
                                color: kind == ContactKind.customer
                                    ? AppColors.info
                                    : AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s12),
                          Text(c.name, style: AppTextStyles.subtitle),
                        ],
                      ),
                      Text(c.company),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(c.email),
                          Text(c.phone, style: AppTextStyles.caption),
                        ],
                      ),
                      Text('${c.city}, ${c.country}'),
                      Text(
                        AppFormatters.compactCurrency(c.totalAmount),
                        style: AppTextStyles.subtitle,
                      ),
                      Text(AppFormatters.number(c.transactionCount)),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.visibility_outlined,
                                size: 18),
                            onPressed: () => context.go('$_basePath/${c.id}'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit_outlined, size: 18),
                            onPressed: () =>
                                context.go('$_basePath/${c.id}/edit'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                size: 18, color: AppColors.danger),
                            onPressed: () => _confirmDelete(context, ref, c),
                          ),
                        ],
                      ),
                    ],
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Contact c) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Supprimer ce $_singular ?'),
        content: Text('Supprimer « ${c.name} » ? Action irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style:
                ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(contactsRepositoryProvider).delete(c.id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
