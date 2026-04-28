import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../providers/dashboard_providers.dart';

class TopProducts extends ConsumerWidget {
  const TopProducts({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(topProductsProvider);

    return AppCard(
      title: 'Produits les plus vendus',
      trailing: TextButton(onPressed: () {}, child: const Text('Tout voir')),
      child: async.when(
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text('Erreur : $e'),
        data: (products) {
          return Column(
            children: [
              for (final p in products)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.primarySurface,
                          borderRadius: BorderRadius.circular(AppRadius.r8),
                        ),
                        child: const Icon(Icons.inventory_2_outlined,
                            size: 18, color: AppColors.primary),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: AppTextStyles.subtitle),
                            Text(
                              '${p.category} · ${AppFormatters.number(p.sold)} vendus',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        ),
                      ),
                      Text(
                        AppFormatters.compactCurrency(p.revenue),
                        style: AppTextStyles.subtitle,
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
