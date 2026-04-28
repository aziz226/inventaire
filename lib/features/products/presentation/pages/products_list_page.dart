import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/page_header.dart';
import '../widgets/products_stats_row.dart';
import '../widgets/products_table.dart';
import '../widgets/products_toolbar.dart';

class ProductsListPage extends ConsumerWidget {
  const ProductsListPage({super.key});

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
          PageHeader(
            title: 'Produits',
            subtitle: 'Gérez votre inventaire, vos prix et vos niveaux de stock.',
            breadcrumbs: const ['Tableau de bord', 'Produits'],
            actions: [
              PrimaryButton(
                label: 'Exporter',
                icon: Icons.file_download_outlined,
                onPressed: () {},
                variant: PrimaryButtonVariant.outlined,
              ),
              PrimaryButton(
                label: 'Ajouter un produit',
                icon: Icons.add,
                onPressed: () => context.go('/products/new'),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          const ProductsStatsRow(),
          const SizedBox(height: AppSpacing.s24),
          const ProductsToolbar(),
          const SizedBox(height: AppSpacing.s16),
          const ProductsTable(),
        ],
      ),
    );
  }
}
