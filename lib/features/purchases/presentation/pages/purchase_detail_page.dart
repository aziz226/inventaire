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
import '../providers/purchases_providers.dart';

class PurchaseDetailPage extends ConsumerWidget {
  const PurchaseDetailPage({super.key, required this.purchaseId});
  final String purchaseId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final purchase = ref.watch(purchaseByIdProvider(purchaseId));
    final lines = ref.watch(transactionLinesProvider(purchaseId));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (purchase == null) {
      return Padding(
        padding: EdgeInsets.all(sidePadding),
        child: EmptyState(
          icon: Icons.local_shipping_outlined,
          title: 'Achat introuvable',
          action: PrimaryButton(
            label: 'Retour aux achats',
            onPressed: () => context.go('/purchases'),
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
            title: purchase.reference,
            subtitle: 'Achat auprès de ${purchase.contactName}',
            breadcrumbs: ['Tableau de bord', 'Achats', purchase.reference],
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Imprimer',
                icon: Icons.print_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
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
              transaction: purchase.copyWith(lines: loadedLines),
              counterpartyLabel: 'Fournisseur',
            ),
          ),
        ],
      ),
    );
  }
}
