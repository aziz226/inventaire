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
import '../providers/invoices_providers.dart';

class InvoiceDetailPage extends ConsumerWidget {
  const InvoiceDetailPage({super.key, required this.invoiceId});
  final String invoiceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final invoice = ref.watch(invoiceByIdProvider(invoiceId));
    final lines = ref.watch(transactionLinesProvider(invoiceId));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (invoice == null) {
      return Padding(
        padding: EdgeInsets.all(sidePadding),
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Facture introuvable',
          action: PrimaryButton(
            label: 'Retour aux factures',
            onPressed: () => context.go('/invoices'),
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
            title: invoice.reference,
            subtitle: 'Facture à ${invoice.contactName}',
            breadcrumbs: ['Tableau de bord', 'Factures', invoice.reference],
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Imprimer',
                icon: Icons.print_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Envoyer la facture',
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
              transaction: invoice.copyWith(lines: loadedLines),
              counterpartyLabel: 'Facturé à',
              printable: true,
            ),
          ),
        ],
      ),
    );
  }
}
