import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/transaction.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/status_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';
import '../../../transactions/presentation/widgets/transactions_toolbar.dart';

const _kind = TransactionKind.sale;

class SalesListPage extends ConsumerWidget {
  const SalesListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncList = ref.watch(transactionsStreamProvider(_kind));
    final filtered = ref.watch(filteredTransactionsProvider(_kind));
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
            title: 'Ventes',
            subtitle: "Toutes les ventes et leur statut.",
            breadcrumbs: const ['Tableau de bord', 'Ventes'],
            actions: [
              PrimaryButton(
                label: 'Exporter',
                icon: Icons.file_download_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Nouvelle vente',
                icon: Icons.add,
                onPressed: () => context.go('/sales/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const TransactionsToolbar(kind: _kind),
          const TransactionsSummaryBar(kind: _kind),
          asyncList.when(
            loading: () => const AppCard(
              child: SizedBox(
                height: 160,
                child: Center(child: CircularProgressIndicator()),
              ),
            ),
            error: (e, _) => AppCard(
              child: EmptyState(
                icon: Icons.error_outline,
                title: 'Impossible de charger les ventes',
                subtitle: '$e',
              ),
            ),
            data: (_) => filtered.isEmpty
                ? AppCard(
                    child: EmptyState(
                      icon: Icons.point_of_sale_outlined,
                      title: 'Aucune vente',
                      subtitle:
                          'Enregistrez votre première vente ou ajustez vos filtres.',
                      action: PrimaryButton(
                        label: 'Nouvelle vente',
                        icon: Icons.add,
                        onPressed: () => context.go('/sales/new'),
                      ),
                    ),
                  )
                : _Table(transactions: filtered),
          ),
        ],
      ),
    );
  }
}

class _Table extends ConsumerWidget {
  const _Table({required this.transactions});
  final List<Transaction> transactions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: AppDataTable(
        columns: const [
          'Référence',
          'Client',
          'Date',
          'Articles',
          'Montant',
          'Statut',
          'Actions',
        ],
        rows: [
          for (final t in transactions)
            [
              Text(t.reference, style: AppTextStyles.subtitle),
              Text(t.contactName),
              Text(AppFormatters.shortDate(t.date)),
              Text('${AppFormatters.number(t.itemCount)} articles'),
              Text(AppFormatters.currency(t.total),
                  style: AppTextStyles.subtitle),
              StatusChip(label: t.status.label, kind: t.status.chipKind),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    tooltip: 'Voir',
                    onPressed: () => context.go('/sales/${t.id}'),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline,
                        size: 18, color: AppColors.danger),
                    tooltip: 'Supprimer',
                    onPressed: () => _confirmDelete(context, ref, t),
                  ),
                ],
              ),
            ],
        ],
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, Transaction t) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer cette vente ?'),
        content: Text(
            'Supprimer ${t.reference} (${AppFormatters.currency(t.total)}) ? Action irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(transactionsRepositoryProvider).delete(t.id);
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
