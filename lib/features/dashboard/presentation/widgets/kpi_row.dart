import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/cards/kpi_card.dart';
import '../providers/dashboard_providers.dart';

class KpiRow extends ConsumerWidget {
  const KpiRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(kpiProvider);

    return async.when(
      loading: () => const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Text('Error: $e'),
      data: (items) {
        return LayoutBuilder(
          builder: (context, constraints) {
            final columns = Breakpoints.isMobile(context)
                ? 1
                : Breakpoints.isTablet(context)
                    ? 2
                    : 4;
            const gap = AppSpacing.s16;
            final itemWidth =
                (constraints.maxWidth - gap * (columns - 1)) / columns;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final kpi in items)
                  SizedBox(width: itemWidth, child: KpiCard(data: kpi)),
              ],
            );
          },
        );
      },
    );
  }
}
