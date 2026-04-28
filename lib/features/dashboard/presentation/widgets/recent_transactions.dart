import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/status_chip.dart';
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/dashboard_providers.dart';

class RecentTransactions extends ConsumerWidget {
  const RecentTransactions({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(recentOrdersProvider);

    return AppCard(
      title: 'Transactions récentes',
      trailing: TextButton(
        onPressed: () {},
        child: const Text('Tout voir'),
      ),
      child: async.when(
        loading: () => const SizedBox(
          height: 140,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text('Erreur : $e'),
        data: (orders) {
          return AppDataTable(
            columns: const ['Référence', 'Client', 'Date', 'Montant', 'Statut'],
            rows: [
              for (final o in orders)
                [
                  Text(o.reference, style: AppTextStyles.subtitle),
                  Text(o.customer),
                  Text(AppFormatters.shortDate(o.date)),
                  Text(AppFormatters.currency(o.amount),
                      style: AppTextStyles.subtitle),
                  StatusChip(label: o.status, kind: o.statusKind),
                ],
            ],
          );
        },
      ),
    );
  }
}
