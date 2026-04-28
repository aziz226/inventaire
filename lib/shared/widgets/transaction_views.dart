import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_typography.dart';
import '../../core/utils/formatters.dart';
import '../models/transaction.dart';
import 'cards/app_card.dart';
import 'cards/status_chip.dart';
import 'empty_state.dart';
import 'tables/app_data_table.dart';

/// Reusable read-only table for transactions (sales / purchases / invoices).
class TransactionsTable extends ConsumerWidget {
  const TransactionsTable({
    super.key,
    required this.transactions,
    required this.counterpartyLabel,
    required this.detailRoute,
  });

  final List<Transaction> transactions;
  /// e.g. "Customer" or "Supplier".
  final String counterpartyLabel;
  /// Builds the route for a given transaction id (e.g. "/sales/s-001").
  final String Function(String id) detailRoute;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (transactions.isEmpty) {
      return const AppCard(
        child: EmptyState(
          icon: Icons.receipt_long_outlined,
          title: 'Aucune transaction pour l\'instant',
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: AppDataTable(
        columns: [
          'Référence',
          counterpartyLabel,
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
              Text(t.counterpartyName),
              Text(AppFormatters.shortDate(t.date)),
              Text('${t.itemCount} articles'),
              Text(AppFormatters.currency(t.total),
                  style: AppTextStyles.subtitle),
              StatusChip(label: t.status.label, kind: t.status.chipKind),
              IconButton(
                icon: const Icon(Icons.visibility_outlined, size: 18),
                tooltip: 'Voir',
                onPressed: () => context.go(detailRoute(t.id)),
              ),
            ],
        ],
      ),
    );
  }
}

/// Reusable detail view for any transaction.
class TransactionDetail extends StatelessWidget {
  const TransactionDetail({
    super.key,
    required this.transaction,
    required this.counterpartyLabel,
    this.printable = false,
  });

  final Transaction transaction;
  final String counterpartyLabel;
  final bool printable;

  @override
  Widget build(BuildContext context) {
    final t = transaction;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.reference, style: AppTextStyles.h3),
                        const SizedBox(height: AppSpacing.s4),
                        Text(
                          'Émise le ${AppFormatters.shortDate(t.date)}',
                          style: AppTextStyles.caption,
                        ),
                      ],
                    ),
                  ),
                  StatusChip(label: t.status.label, kind: t.status.chipKind),
                ],
              ),
              const SizedBox(height: AppSpacing.s24),
              const Divider(),
              const SizedBox(height: AppSpacing.s16),
              _InfoRow(label: counterpartyLabel, value: t.counterpartyName),
              _InfoRow(label: 'Moyen de paiement', value: t.paymentMethod),
              const SizedBox(height: AppSpacing.s16),
              Text('Articles', style: AppTextStyles.subtitle),
              const SizedBox(height: AppSpacing.s8),
              _LinesTable(lines: t.lines),
              const SizedBox(height: AppSpacing.s16),
              const Divider(),
              const SizedBox(height: AppSpacing.s12),
              _TotalsRow(label: 'Sous-total', value: t.subtotal),
              _TotalsRow(label: 'TVA', value: t.tax),
              const SizedBox(height: AppSpacing.s8),
              _TotalsRow(label: 'Total', value: t.total, emphasized: true),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinesTable extends StatelessWidget {
  const _LinesTable({required this.lines});
  final List<TransactionLine> lines;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.r8),
      child: DataTable(
        headingRowColor: const WidgetStatePropertyAll(AppColors.background),
        headingRowHeight: 40,
        dataRowMinHeight: 44,
        dataRowMaxHeight: 48,
        horizontalMargin: AppSpacing.s12,
        columnSpacing: AppSpacing.s16,
        dividerThickness: 0.5,
        headingTextStyle: AppTextStyles.label.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w700,
        ),
        dataTextStyle: AppTextStyles.body,
        columns: const [
          DataColumn(label: Text('Produit')),
          DataColumn(label: Text('Qté'), numeric: true),
          DataColumn(label: Text('Prix U.'), numeric: true),
          DataColumn(label: Text('Sous-total'), numeric: true),
        ],
        rows: [
          for (final l in lines)
            DataRow(cells: [
              DataCell(Text(l.productName)),
              DataCell(Text(l.quantity.toString())),
              DataCell(Text(AppFormatters.currency(l.unitPrice))),
              DataCell(Text(
                AppFormatters.currency(l.subtotal),
                style: AppTextStyles.subtitle,
              )),
            ]),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        children: [
          SizedBox(
            width: 140,
            child: Text(label, style: AppTextStyles.caption),
          ),
          Expanded(child: Text(value, style: AppTextStyles.subtitle)),
        ],
      ),
    );
  }
}

class _TotalsRow extends StatelessWidget {
  const _TotalsRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });
  final String label;
  final double value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final style = emphasized ? AppTextStyles.h4 : AppTextStyles.body;
    final valueStyle = emphasized
        ? AppTextStyles.h4.copyWith(color: AppColors.primary)
        : AppTextStyles.subtitle;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(AppFormatters.currency(value), style: valueStyle),
        ],
      ),
    );
  }
}
