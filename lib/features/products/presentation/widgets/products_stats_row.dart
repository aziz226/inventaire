import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/kpi_data.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/cards/kpi_card.dart';
import '../providers/products_providers.dart';

class ProductsStatsRow extends ConsumerWidget {
  const ProductsStatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(productsProvider);
    final total = products.length;
    final lowStock =
        products.where((p) => p.status == ProductStatus.lowStock).length;
    final outOfStock =
        products.where((p) => p.status == ProductStatus.outOfStock).length;
    final totalUnits = ref.watch(totalStockUnitsProvider);
    final inventoryValue = ref.watch(totalStockValueProvider);

    final kpis = <KpiData>[
      KpiData(
        label: 'Total des produits',
        value: AppFormatters.number(total),
        icon: Icons.inventory_2_outlined,
        accent: AppColors.primary,
        deltaPercent: 2.3,
        deltaLabel: 'r\u00e9f\u00e9rences',
      ),
      KpiData(
        label: 'Total d\u2019unit\u00e9s en stock',
        value: AppFormatters.number(totalUnits),
        icon: Icons.inventory_outlined,
        accent: AppColors.info,
        deltaPercent: 0,
        deltaLabel: 'unit\u00e9s toutes r\u00e9f\u00e9rences',
      ),
      KpiData(
        label: 'Valeur du stock',
        value: AppFormatters.compactCurrency(inventoryValue),
        icon: Icons.account_balance_wallet_outlined,
        accent: AppColors.success,
        deltaPercent: 4.1,
        deltaLabel: 'au co\u00fbt d\u2019achat',
      ),
      KpiData(
        label: 'Stock faible',
        value: AppFormatters.number(lowStock),
        icon: Icons.warning_amber_outlined,
        accent: AppColors.warning,
        deltaPercent: lowStock > 0 ? 1.0 : 0.0,
        deltaLabel: '\u00e0 r\u00e9approvisionner',
      ),
      KpiData(
        label: 'En rupture',
        value: AppFormatters.number(outOfStock),
        icon: Icons.remove_shopping_cart_outlined,
        accent: AppColors.danger,
        deltaPercent: -1.5,
        deltaLabel: 'r\u00e9f\u00e9rences',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        int columns;
        if (Breakpoints.isMobile(context)) {
          columns = 1;
        } else if (Breakpoints.isTablet(context)) {
          columns = 2;
        } else if (constraints.maxWidth < 1300) {
          columns = 3;
        } else {
          columns = 5;
        }
        const gap = AppSpacing.s16;
        final itemWidth = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final k in kpis)
              SizedBox(width: itemWidth, child: KpiCard(data: k)),
          ],
        );
      },
    );
  }
}
