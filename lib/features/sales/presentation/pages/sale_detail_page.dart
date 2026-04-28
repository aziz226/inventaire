import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/transaction_views.dart';
import '../../../transactions/presentation/providers/transactions_providers.dart';
import '../providers/sales_providers.dart';

class SaleDetailPage extends ConsumerWidget {
  const SaleDetailPage({super.key, required this.saleId});
  final String saleId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sale = ref.watch(saleByIdProvider(saleId));
    final lines = ref.watch(transactionLinesProvider(saleId));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (sale == null) {
      return Padding(
        padding: EdgeInsets.all(sidePadding),
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Vente introuvable',
          action: PrimaryButton(
            label: 'Retour aux ventes',
            onPressed: () => context.go('/sales'),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sidePadding, AppSpacing.s24, sidePadding, AppSpacing.s32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PageHeader(
            title: sale.reference,
            subtitle: 'Vente à ${sale.contactName}',
            breadcrumbs: ['Tableau de bord', 'Ventes', sale.reference],
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Imprimer',
                icon: Icons.print_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Envoyer',
                icon: Icons.send_outlined,
                onPressed: () {},
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          lines.when(
            loading: () => const SizedBox(
              height: 160,
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (e, _) => Text('Erreur : $e'),
            data: (loadedLines) => TransactionDetail(
              transaction: sale.copyWith(lines: loadedLines),
              counterpartyLabel: 'Client',
            ),
          ),
        ],
      ),
    );
  }
}
