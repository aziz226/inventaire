import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/kpi_data.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/kpi_card.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../products/presentation/providers/products_providers.dart';
import '../providers/accounting_providers.dart';

class AccountingOverviewPage extends ConsumerWidget {
  const AccountingOverviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    final monthSales = ref.watch(currentMonthSalesTotalProvider);
    final monthSalesCount = ref.watch(currentMonthSalesCountProvider);
    final monthExpenses = ref.watch(currentMonthExpensesTotalProvider);
    final savingsBalance = ref.watch(savingsBalanceProvider);
    final netProfit = monthSales - monthExpenses;
    final stockValue = ref.watch(totalStockValueProvider);
    final stockUnits = ref.watch(totalStockUnitsProvider);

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
            title: 'Comptabilité',
            subtitle:
                'Vue d\'ensemble de vos finances : ventes, dépenses, bénéfice et épargne.',
            breadcrumbs: const ['Tableau de bord', 'Comptabilité'],
            actions: [
              PrimaryButton(
                label: 'Nouvelle dépense',
                icon: Icons.add,
                onPressed: () => context.go('/accounting/expenses/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          _Kpis(
            sales: monthSales,
            salesCount: monthSalesCount,
            expenses: monthExpenses,
            profit: netProfit,
            savings: savingsBalance,
            stockValue: stockValue,
            stockUnits: stockUnits,
          ),
          const SizedBox(height: AppSpacing.s24),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final wide = constraints.maxWidth >= 1000;
              final left = const _ExpensesByCategoryChart();
              final right = _MonthlyComparisonChart(sales: monthSales);
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: left),
                    const SizedBox(width: AppSpacing.s24),
                    Expanded(child: right),
                  ],
                );
              }
              return Column(children: [
                left,
                const SizedBox(height: AppSpacing.s24),
                right,
              ]);
            },
          ),
          const SizedBox(height: AppSpacing.s24),
          const _RecentExpenses(),
        ],
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// KPIs
// ───────────────────────────────────────────────────────────────────────────

class _Kpis extends StatelessWidget {
  const _Kpis({
    required this.sales,
    required this.salesCount,
    required this.expenses,
    required this.profit,
    required this.savings,
    required this.stockValue,
    required this.stockUnits,
  });

  final double sales;
  final int salesCount;
  final double expenses;
  final double profit;
  final double savings;
  final double stockValue;
  final int stockUnits;

  @override
  Widget build(BuildContext context) {
    // Valeurs comptables : affichées en format complet (avec centimes)
    // pour éviter toute perte de précision due à l'arrondi compact.
    final kpis = <KpiData>[
      KpiData(
        label: 'Ventes du mois',
        value: AppFormatters.currency(sales),
        icon: Icons.point_of_sale_outlined,
        accent: AppColors.success,
        deltaPercent: 0,
        deltaLabel: salesCount == 0
            ? 'aucune vente ce mois-ci'
            : '$salesCount vente${salesCount > 1 ? "s" : ""}',
      ),
      KpiData(
        label: 'D\u00e9penses du mois',
        value: AppFormatters.currency(expenses),
        icon: Icons.receipt_long_outlined,
        accent: AppColors.danger,
        deltaPercent: 0,
        deltaLabel: 'total ce mois-ci',
      ),
      KpiData(
        label: profit >= 0 ? 'B\u00e9n\u00e9fice net' : 'Perte nette',
        value: AppFormatters.currency(profit.abs()),
        icon: Icons.account_balance_wallet_outlined,
        accent: profit >= 0 ? AppColors.primary : AppColors.danger,
        deltaPercent: sales > 0 ? (profit / sales) * 100 : 0,
        deltaLabel: 'marge sur ventes',
      ),
      KpiData(
        label: 'Valeur du stock',
        value: AppFormatters.currency(stockValue),
        icon: Icons.inventory_2_outlined,
        accent: AppColors.warning,
        deltaPercent: 0,
        deltaLabel: '${AppFormatters.number(stockUnits)} unit\u00e9s',
      ),
      KpiData(
        label: 'Coffre d\u2019\u00e9pargne',
        value: AppFormatters.currency(savings),
        icon: Icons.savings_outlined,
        accent: AppColors.info,
        deltaPercent: 0,
        deltaLabel: 'solde actuel',
      ),
    ];

    return LayoutBuilder(
      builder: (ctx, constraints) {
        int cols;
        if (Breakpoints.isMobile(ctx)) {
          cols = 1;
        } else if (Breakpoints.isTablet(ctx)) {
          cols = 2;
        } else if (constraints.maxWidth < 1300) {
          cols = 3;
        } else {
          cols = 5;
        }
        const gap = AppSpacing.s16;
        final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final k in kpis)
              SizedBox(width: w, child: KpiCard(data: k)),
          ],
        );
      },
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Dépenses par catégorie (donut)
// ───────────────────────────────────────────────────────────────────────────

class _ExpensesByCategoryChart extends ConsumerWidget {
  const _ExpensesByCategoryChart();

  static const _palette = [
    AppColors.primary,
    AppColors.info,
    AppColors.success,
    AppColors.warning,
    AppColors.danger,
    AppColors.secondary,
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final byCat = ref.watch(expensesByCategoryProvider);
    final entries = byCat.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (a, e) => a + e.value);

    return AppCard(
      title: 'Dépenses par catégorie',
      child: SizedBox(
        height: 300,
        child: entries.isEmpty
            ? Center(
                child: Text(
                  'Aucune dépense ce mois-ci.',
                  style: AppTextStyles.body,
                ),
              )
            : Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 2,
                        centerSpaceRadius: 48,
                        sections: [
                          for (var i = 0; i < entries.length; i++)
                            PieChartSectionData(
                              color: _palette[i % _palette.length],
                              value: entries[i].value,
                              title:
                                  '${(entries[i].value / total * 100).toStringAsFixed(0)}%',
                              radius: 70,
                              titleStyle: AppTextStyles.label.copyWith(
                                color: AppColors.textInverse,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (var i = 0; i < entries.length; i++)
                          Padding(
                            padding: const EdgeInsets.symmetric(
                                vertical: AppSpacing.s4),
                            child: Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: _palette[i % _palette.length],
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s8),
                                Expanded(
                                  child: Text(
                                    entries[i].key,
                                    style: AppTextStyles.subtitle,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  AppFormatters.compactCurrency(
                                      entries[i].value),
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Comparaison Ventes vs Dépenses (bar chart simple)
// ───────────────────────────────────────────────────────────────────────────

class _MonthlyComparisonChart extends ConsumerWidget {
  const _MonthlyComparisonChart({required this.sales});
  final double sales;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final expenses = ref.watch(currentMonthExpensesTotalProvider);
    final profit = sales - expenses;

    final maxY = [sales, expenses, profit.abs()]
        .reduce((a, b) => a > b ? a : b);
    final interval = maxY > 0 ? (maxY / 4).ceilToDouble() : 1.0;

    return AppCard(
      title: 'Ventes vs Dépenses vs Bénéfice (ce mois)',
      child: SizedBox(
        height: 300,
        child: BarChart(
          BarChartData(
            alignment: BarChartAlignment.spaceAround,
            maxY: (maxY + interval).toDouble(),
            barTouchData: BarTouchData(
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => AppColors.secondary,
                getTooltipItem: (group, gi, rod, ri) => BarTooltipItem(
                  AppFormatters.currency(rod.toY),
                  AppTextStyles.subtitle.copyWith(
                    color: AppColors.textInverse,
                  ),
                ),
              ),
            ),
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: interval,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppColors.divider, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false)),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 48,
                  interval: interval,
                  getTitlesWidget: (v, _) => Text(
                    AppFormatters.compactCurrency(v),
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  getTitlesWidget: (v, _) {
                    const labels = ['Ventes', 'Dépenses', 'Bénéfice'];
                    final i = v.toInt();
                    if (i < 0 || i >= labels.length) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child:
                          Text(labels[i], style: AppTextStyles.caption),
                    );
                  },
                ),
              ),
            ),
            barGroups: [
              _bar(0, sales, AppColors.success),
              _bar(1, expenses, AppColors.danger),
              _bar(2, profit.abs(),
                  profit >= 0 ? AppColors.primary : AppColors.danger),
            ],
          ),
        ),
      ),
    );
  }

  BarChartGroupData _bar(int x, double y, Color color) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: color,
          width: 36,
          borderRadius: BorderRadius.circular(6),
        ),
      ],
    );
  }
}

// ───────────────────────────────────────────────────────────────────────────
// Dépenses récentes
// ───────────────────────────────────────────────────────────────────────────

class _RecentExpenses extends ConsumerWidget {
  const _RecentExpenses();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(expensesProvider).take(5).toList();

    return AppCard(
      title: 'Dépenses récentes',
      trailing: TextButton(
        onPressed: () => context.go('/accounting/expenses'),
        child: const Text('Tout voir'),
      ),
      child: list.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.s16),
              child: Text(
                'Aucune dépense enregistrée. Ajoutez-en une pour commencer à suivre votre comptabilité.',
                style: AppTextStyles.body,
              ),
            )
          : Column(
              children: [
                for (final e in list)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.s8),
                    child: Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.dangerSurface,
                            borderRadius:
                                BorderRadius.circular(AppRadius.r8),
                          ),
                          child: const Icon(Icons.arrow_downward,
                              size: 18, color: AppColors.danger),
                        ),
                        const SizedBox(width: AppSpacing.s12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(e.description,
                                  style: AppTextStyles.subtitle),
                              Text(
                                '${e.category} · ${AppFormatters.shortDate(e.date)}',
                                style: AppTextStyles.caption,
                              ),
                            ],
                          ),
                        ),
                        Text(
                          '- ${AppFormatters.currency(e.amount)}',
                          style: AppTextStyles.subtitle
                              .copyWith(color: AppColors.danger),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
