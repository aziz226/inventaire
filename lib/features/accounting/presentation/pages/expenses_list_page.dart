import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/expense.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/status_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/accounting_providers.dart';

class ExpensesListPage extends ConsumerWidget {
  const ExpensesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(expensesStreamProvider);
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
            title: 'Dépenses',
            subtitle:
                'Suivez toutes les sorties d\'argent de votre activité.',
            breadcrumbs: const [
              'Tableau de bord',
              'Comptabilité',
              'Dépenses'
            ],
            actions: [
              PrimaryButton(
                label: 'Nouvelle dépense',
                icon: Icons.add,
                onPressed: () => context.go('/accounting/expenses/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          asyncList.when(
            loading: () => const AppCard(
              child: SizedBox(
                height: 200,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => AppCard(
              child: EmptyState(
                icon: Icons.error_outline,
                title: 'Impossible de charger les dépenses',
                subtitle: '$e',
              ),
            ),
            data: (list) => list.isEmpty
                ? AppCard(
                    child: EmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'Aucune dépense pour l\'instant',
                      subtitle:
                          'Ajoutez votre première dépense pour commencer à suivre votre comptabilité.',
                      action: PrimaryButton(
                        label: 'Nouvelle dépense',
                        icon: Icons.add,
                        onPressed: () =>
                            context.go('/accounting/expenses/new'),
                      ),
                    ),
                  )
                : AppCard(
                    padding: EdgeInsets.zero,
                    child: AppDataTable(
                      columns: const [
                        'Description',
                        'Catégorie',
                        'Date',
                        'Mode',
                        'Montant',
                        'Actions',
                      ],
                      rows: [
                        for (final e in list) _row(context, ref, e),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  List<Widget> _row(BuildContext context, WidgetRef ref, Expense e) {
    return [
      SizedBox(
        width: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(e.description,
                style: AppTextStyles.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
            if (e.notes.isNotEmpty)
              Text(e.notes,
                  style: AppTextStyles.caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
      StatusChip(label: e.category, kind: StatusChipKind.neutral),
      Text(AppFormatters.shortDate(e.date)),
      Text(e.paymentMethod),
      Text(
        '- ${AppFormatters.currency(e.amount)}',
        style: AppTextStyles.subtitle.copyWith(color: AppColors.danger),
      ),
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, size: 18),
            tooltip: 'Modifier',
            onPressed: () =>
                context.go('/accounting/expenses/${e.id}/edit'),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline,
                size: 18, color: AppColors.danger),
            tooltip: 'Supprimer',
            onPressed: () => _confirmDelete(context, ref, e),
          ),
        ],
      ),
    ];
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Expense e) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette dépense ?'),
        content: Text(
            'Supprimer « ${e.description} » (${AppFormatters.currency(e.amount)}) ? Action irréversible.'),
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
        await ref.read(expensesRepositoryProvider).delete(e.id);
      } catch (err) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec de la suppression : $err'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}
