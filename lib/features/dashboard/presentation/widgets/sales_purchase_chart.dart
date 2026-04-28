import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../providers/dashboard_providers.dart';

class SalesPurchaseChart extends ConsumerWidget {
  const SalesPurchaseChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sales = ref.watch(salesSeriesProvider);
    final purchases = ref.watch(purchasesSeriesProvider);

    return AppCard(
      title: 'Ventes vs Achats',
      trailing: _legend(),
      child: SizedBox(
        height: 280,
        child: (sales.isLoading || purchases.isLoading)
            ? const Center(child: CircularProgressIndicator())
            : (sales.hasError || purchases.hasError)
                ? const Center(child: Text('Impossible de charger le graphique'))
                : _BarChart(
                    salesValues: sales.value!.map((p) => p.value).toList(),
                    purchasesValues:
                        purchases.value!.map((p) => p.value).toList(),
                    labels: sales.value!.map((p) => p.label).toList(),
                  ),
      ),
    );
  }

  Widget _legend() {
    return Row(
      children: [
        _legendDot(AppColors.primary, 'Ventes'),
        const SizedBox(width: AppSpacing.s16),
        _legendDot(AppColors.info, 'Achats'),
      ],
    );
  }

  Widget _legendDot(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: AppTextStyles.caption),
      ],
    );
  }
}

class _BarChart extends StatelessWidget {
  const _BarChart({
    required this.salesValues,
    required this.purchasesValues,
    required this.labels,
  });

  final List<double> salesValues;
  final List<double> purchasesValues;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxVal = [...salesValues, ...purchasesValues]
        .reduce((a, b) => a > b ? a : b);
    final interval = (maxVal / 4).ceilToDouble();

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxVal + interval,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => AppColors.secondary,
          ),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: interval,
          getDrawingHorizontalLine: (_) => FlLine(
            color: AppColors.divider,
            strokeWidth: 1,
          ),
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
              interval: interval,
              getTitlesWidget: (value, _) {
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: Text(
                    value.toInt().toString(),
                    style: AppTextStyles.caption,
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, _) {
                final idx = value.toInt();
                if (idx < 0 || idx >= labels.length) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(labels[idx], style: AppTextStyles.caption),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < salesValues.length; i++)
            BarChartGroupData(
              x: i,
              barsSpace: 4,
              barRods: [
                BarChartRodData(
                  toY: salesValues[i],
                  color: AppColors.primary,
                  width: 8,
                  borderRadius: BorderRadius.circular(3),
                ),
                BarChartRodData(
                  toY: purchasesValues[i],
                  color: AppColors.info,
                  width: 8,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
