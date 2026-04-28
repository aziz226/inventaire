import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../providers/dashboard_providers.dart';

class TopCustomers extends ConsumerWidget {
  const TopCustomers({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(topCustomersProvider);

    return AppCard(
      title: 'Meilleurs clients',
      trailing: TextButton(onPressed: () {}, child: const Text('Tout voir')),
      child: async.when(
        loading: () => const SizedBox(
          height: 120,
          child: Center(child: CircularProgressIndicator()),
        ),
        error: (e, _) => Text('Erreur : $e'),
        data: (customers) {
          return Column(
            children: [
              for (final c in customers)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.infoSurface,
                        child: Text(
                          c.name.substring(0, 1),
                          style: AppTextStyles.subtitle
                              .copyWith(color: AppColors.info),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.name, style: AppTextStyles.subtitle),
                            Text(c.email, style: AppTextStyles.caption),
                          ],
                        ),
                      ),
                      Text(
                        AppFormatters.compactCurrency(c.spent),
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
