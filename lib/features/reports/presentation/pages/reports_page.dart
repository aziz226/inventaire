import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class ReportsPage extends ConsumerWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;
    final isDesktop = Breakpoints.isDesktop(context);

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
            title: 'Rapports',
            subtitle: 'Analyses des ventes, du stock et des finances.',
            breadcrumbs: const ['Tableau de bord', 'Rapports'],
            actions: [
              PrimaryButton(
                label: 'Exporter PDF',
                icon: Icons.file_download_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const _Kpis(),
          const SizedBox(height: AppSpacing.s24),
          isDesktop
              ? const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _RevenueChart()),
                    SizedBox(width: AppSpacing.s24),
                    Expanded(child: _CategoriesChart()),
                  ],
                )
              : const Column(
                  children: [
                    _RevenueChart(),
                    SizedBox(height: AppSpacing.s24),
                    _CategoriesChart(),
                  ],
                ),
          const SizedBox(height: AppSpacing.s24),
          const _PaymentBreakdown(),
        ],
      ),
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis();

  @override
  Widget build(BuildContext context) {
    final kpis = <KpiData>[
      const KpiData(
        label: 'Chiffre d\'affaires mensuel',
        value: '84 920 €',
        icon: Icons.euro,
        accent: AppColors.success,
        deltaPercent: 14.2,
        deltaLabel: 'vs mois dernier',
      ),
      const KpiData(
        label: 'Panier moyen',
        value: '312,50 €',
        icon: Icons.shopping_bag_outlined,
        accent: AppColors.primary,
        deltaPercent: 3.1,
        deltaLabel: 'vs mois dernier',
      ),
      const KpiData(
        label: 'Marge brute',
        value: '38,4 %',
        icon: Icons.pie_chart_outline,
        accent: AppColors.info,
        deltaPercent: 1.8,
        deltaLabel: 'vs mois dernier',
      ),
      const KpiData(
        label: 'Taux de remboursement',
        value: '2,1 %',
        icon: Icons.refresh,
        accent: AppColors.warning,
        deltaPercent: -0.4,
        deltaLabel: 'vs mois dernier',
      ),
    ];
    return LayoutBuilder(
      builder: (ctx, constraints) {
        final cols = Breakpoints.isMobile(ctx)
            ? 1
            : Breakpoints.isTablet(ctx)
                ? 2
                : 4;
        const gap = AppSpacing.s16;
        final w = (constraints.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final k in kpis) SizedBox(width: w, child: KpiCard(data: k)),
          ],
        );
      },
    );
  }
}

class _RevenueChart extends StatelessWidget {
  const _RevenueChart();

  @override
  Widget build(BuildContext context) {
    final data = [
      (12.0, 'Janv.'),
      (18.0, 'Févr.'),
      (14.0, 'Mars'),
      (22.0, 'Avr.'),
      (19.0, 'Mai'),
      (27.0, 'Juin'),
      (32.0, 'Juil.'),
      (28.0, 'Août'),
      (35.0, 'Sept.'),
      (31.0, 'Oct.'),
      (40.0, 'Nov.'),
      (48.0, 'Déc.'),
    ];
    return AppCard(
      title: 'Évolution du CA',
      child: SizedBox(
        height: 280,
        child: LineChart(
          LineChartData(
            minX: 0,
            maxX: (data.length - 1).toDouble(),
            minY: 0,
            maxY: 55,
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              getDrawingHorizontalLine: (_) =>
                  FlLine(color: AppColors.divider, strokeWidth: 1),
            ),
            borderData: FlBorderData(show: false),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              rightTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 36,
                  interval: 10,
                  getTitlesWidget: (v, _) => Text(
                    '${v.toInt()} k€',
                    style: AppTextStyles.caption,
                  ),
                ),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 28,
                  interval: 1,
                  getTitlesWidget: (v, _) {
                    final idx = v.toInt();
                    return idx < 0 || idx >= data.length
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(data[idx].$2,
                                style: AppTextStyles.caption),
                          );
                  },
                ),
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var i = 0; i < data.length; i++)
                    FlSpot(i.toDouble(), data[i].$1),
                ],
                isCurved: true,
                color: AppColors.primary,
                barWidth: 3,
                dotData: const FlDotData(show: false),
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      AppColors.primary.withValues(alpha: 0.3),
                      AppColors.primary.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesChart extends StatelessWidget {
  const _CategoriesChart();

  @override
  Widget build(BuildContext context) {
    final data = <(String, double, Color)>[
      ('Électronique', 48, AppColors.primary),
      ('Mobilier', 22, AppColors.info),
      ('Bureau', 18, AppColors.success),
      ('Papeterie', 12, AppColors.warning),
    ];
    final total = data.fold<double>(0, (a, d) => a + d.$2);

    return AppCard(
      title: 'Ventes par catégorie',
      child: SizedBox(
        height: 280,
        child: Row(
          children: [
            Expanded(
              flex: 3,
              child: PieChart(
                PieChartData(
                  sectionsSpace: 2,
                  centerSpaceRadius: 48,
                  sections: [
                    for (final d in data)
                      PieChartSectionData(
                        color: d.$3,
                        value: d.$2,
                        title: '${(d.$2 / total * 100).toStringAsFixed(0)}%',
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
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final d in data)
                    Padding(
                      padding:
                          const EdgeInsets.symmetric(vertical: AppSpacing.s4),
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: d.$3,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.s8),
                          Text(d.$1, style: AppTextStyles.subtitle),
                          const SizedBox(width: AppSpacing.s8),
                          Text(
                            '${d.$2.toInt()}%',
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

class _PaymentBreakdown extends StatelessWidget {
  const _PaymentBreakdown();

  @override
  Widget build(BuildContext context) {
    final data = <(String, double, double, Color)>[
      ('Carte', 24540, 62, AppColors.primary),
      ('Espèces', 8420, 21, AppColors.info),
      ('Virement', 5210, 13, AppColors.success),
      ('Autre', 1620, 4, AppColors.warning),
    ];

    return AppCard(
      title: 'Moyens de paiement',
      child: Column(
        children: [
          for (final d in data)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppSpacing.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(d.$1, style: AppTextStyles.subtitle),
                      ),
                      Text(
                        AppFormatters.currency(d.$2),
                        style: AppTextStyles.subtitle,
                      ),
                      const SizedBox(width: AppSpacing.s16),
                      Text(
                        '${d.$3.toInt()}%',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.s8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: d.$3 / 100,
                      backgroundColor: AppColors.divider,
                      color: d.$4,
                      minHeight: 6,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
