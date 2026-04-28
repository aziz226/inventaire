import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/transaction.dart';
import '../providers/transactions_providers.dart';

/// Toolbar partagée pour Ventes / Achats / Factures — recherche, filtre
/// par mois, par statut, tri.
class TransactionsToolbar extends ConsumerWidget {
  const TransactionsToolbar({super.key, required this.kind});

  final TransactionKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(transactionsFilterProvider(kind));
    final notifier = ref.read(transactionsFilterProvider(kind).notifier);
    final months = ref.watch(availableMonthsProvider(kind));
    final isMobile = Breakpoints.isMobile(context);

    final counterpartyLabel =
        kind == TransactionKind.purchase ? 'fournisseur' : 'client';

    final search = SizedBox(
      width: isMobile ? double.infinity : 300,
      child: TextField(
        onChanged: notifier.setQuery,
        decoration: InputDecoration(
          hintText: 'Rechercher référence ou $counterpartyLabel…',
          prefixIcon: const Icon(Icons.search, size: 20),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          fillColor: AppColors.surface,
          filled: true,
        ),
      ),
    );

    final monthDropdown = _StyledDropdown<String?>(
      value: filter.month,
      items: [
        const DropdownMenuItem<String?>(
          value: null,
          child: Text('Tous les mois'),
        ),
        for (final m in months)
          DropdownMenuItem<String?>(
            value: m,
            child: Text(_monthLabel(m)),
          ),
      ],
      onChanged: notifier.setMonth,
    );

    final statusDropdown = _StyledDropdown<TransactionStatus?>(
      value: filter.status,
      items: [
        const DropdownMenuItem<TransactionStatus?>(
          value: null,
          child: Text('Tous les statuts'),
        ),
        for (final s in TransactionStatus.forKind(kind))
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: notifier.setStatus,
    );

    final sortDropdown = _StyledDropdown<TransactionSort>(
      value: filter.sort,
      items: [
        for (final s in TransactionSort.values)
          DropdownMenuItem(
            value: s,
            child: Text(s.label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (v) {
        if (v != null) notifier.setSort(v);
      },
    );

    final resetButton = !filter.isDefault
        ? TextButton.icon(
            onPressed: notifier.reset,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
            label: const Text('Réinitialiser'),
          )
        : null;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          search,
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(child: monthDropdown),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: statusDropdown),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          sortDropdown,
          if (resetButton case final btn?) ...[
            const SizedBox(height: AppSpacing.s8),
            Align(alignment: Alignment.centerRight, child: btn),
          ],
        ],
      );
    }

    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        search,
        SizedBox(width: 180, child: monthDropdown),
        SizedBox(width: 200, child: statusDropdown),
        SizedBox(width: 220, child: sortDropdown),
        ?resetButton,
      ],
    );
  }

  String _monthLabel(String yyyyMm) {
    final parts = yyyyMm.split('-');
    if (parts.length != 2) return yyyyMm;
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    if (year == null || month == null) return yyyyMm;
    return AppFormatters.monthYear(DateTime(year, month));
  }
}

/// Petit bandeau récapitulatif sous la toolbar : "5 résultats · 18 400 XOF".
class TransactionsSummaryBar extends ConsumerWidget {
  const TransactionsSummaryBar({super.key, required this.kind});

  final TransactionKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(filteredTransactionsSummaryProvider(kind));
    if (summary.count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.s12,
      ),
      child: Row(
        children: [
          Icon(Icons.filter_list,
              size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            '${summary.count} résultat${summary.count > 1 ? "s" : ""}',
            style: AppTextStyles.caption,
          ),
          const SizedBox(width: AppSpacing.s16),
          Icon(Icons.account_balance_wallet_outlined,
              size: 16, color: AppColors.textSecondary),
          const SizedBox(width: 6),
          Text(
            'Total : ${AppFormatters.currency(summary.total)}',
            style: AppTextStyles.subtitle,
          ),
        ],
      ),
    );
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.r8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.keyboard_arrow_down, size: 20),
        style: AppTextStyles.subtitle,
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
