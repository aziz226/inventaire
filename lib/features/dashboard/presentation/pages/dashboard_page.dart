import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../widgets/kpi_row.dart';
import '../widgets/profit_chart.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/sales_purchase_chart.dart';
import '../widgets/top_customers.dart';
import '../widgets/top_products.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          const _DashboardHeader(),
          const SizedBox(height: AppSpacing.s24),
          const KpiRow(),
          const SizedBox(height: AppSpacing.s24),
          _ChartsRow(),
          const SizedBox(height: AppSpacing.s24),
          _BottomRow(),
        ],
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader();

  @override
  Widget build(BuildContext context) {
    final isMobile = Breakpoints.isMobile(context);

    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Tableau de bord', style: AppTextStyles.h2),
        const SizedBox(height: AppSpacing.s4),
        Text(
          "Bon retour, voici un aperçu de votre activité.",
          style: AppTextStyles.body,
        ),
      ],
    );

    final actions = Wrap(
      spacing: AppSpacing.s8,
      children: [
        PrimaryButton(
          label: '1 avr. – 16 avr.',
          icon: Icons.calendar_today_outlined,
          onPressed: () {},
          variant: PrimaryButtonVariant.outlined,
        ),
        PrimaryButton(
          label: 'Exporter',
          icon: Icons.file_download_outlined,
          onPressed: () {},
        ),
      ],
    );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          title,
          const SizedBox(height: AppSpacing.s12),
          actions,
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: title),
        actions,
      ],
    );
  }
}

class _ChartsRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isDesktop(context)) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: SalesPurchaseChart()),
          SizedBox(width: AppSpacing.s24),
          Expanded(flex: 1, child: ProfitChart()),
        ],
      );
    }
    return const Column(
      children: [
        SalesPurchaseChart(),
        SizedBox(height: AppSpacing.s24),
        ProfitChart(),
      ],
    );
  }
}

class _BottomRow extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    if (Breakpoints.isDesktop(context)) {
      return const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: RecentTransactions()),
          SizedBox(width: AppSpacing.s24),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                TopProducts(),
                SizedBox(height: AppSpacing.s24),
                TopCustomers(),
              ],
            ),
          ),
        ],
      );
    }
    return const Column(
      children: [
        RecentTransactions(),
        SizedBox(height: AppSpacing.s24),
        TopProducts(),
        SizedBox(height: AppSpacing.s24),
        TopCustomers(),
      ],
    );
  }
}

