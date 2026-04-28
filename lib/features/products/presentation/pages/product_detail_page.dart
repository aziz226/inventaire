import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/buttons/primary_button.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/status_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/page_header.dart';
import '../../../../shared/widgets/product_image.dart';
import '../providers/products_providers.dart';

class ProductDetailPage extends ConsumerWidget {
  const ProductDetailPage({super.key, required this.productId});

  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final product = ref.watch(productByIdProvider(productId));
    final sidePadding =
        Breakpoints.isMobile(context) ? AppSpacing.s16 : AppSpacing.s24;

    if (product == null) {
      return SingleChildScrollView(
        padding: EdgeInsets.all(sidePadding),
        child: Column(
          children: [
            PageHeader(
              title: 'Produit introuvable',
              breadcrumbs: const ['Tableau de bord', 'Produits', 'Inconnu'],
              showBack: true,
            ),
            const SizedBox(height: AppSpacing.s24),
            EmptyState(
              icon: Icons.error_outline,
              title: "Ce produit n'existe pas",
              subtitle: "Il a peut-être été supprimé ou le lien est incorrect.",
              action: PrimaryButton(
                label: 'Retour aux produits',
                onPressed: () => context.go('/products'),
              ),
            ),
          ],
        ),
      );
    }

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
            title: product.name,
            subtitle: '${product.brandName} · ${product.categoryName}',
            breadcrumbs: ['Tableau de bord', 'Produits', product.name],
            showBack: true,
            actions: [
              PrimaryButton(
                label: 'Modifier',
                icon: Icons.edit_outlined,
                onPressed: () => context.go('/products/${product.id}/edit'),
                variant: PrimaryButtonVariant.outlined,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s24),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final wide = constraints.maxWidth >= 900;
              final main = _MainInfo(productId: productId);
              final side = _SidePanel(productId: productId);
              if (wide) {
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: main),
                    const SizedBox(width: AppSpacing.s24),
                    Expanded(flex: 1, child: side),
                  ],
                );
              }
              return Column(
                children: [
                  main,
                  const SizedBox(height: AppSpacing.s24),
                  side,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MainInfo extends ConsumerWidget {
  const _MainInfo({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(productByIdProvider(productId))!;
    return Column(
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ProductImageLarge(imageUrl: p.imageUrl),
              const SizedBox(height: AppSpacing.s20),
              Row(
                children: [
                  ProductImage(
                    imageUrl: p.imageUrl,
                    size: 72,
                    iconSize: 32,
                    radius: 12,
                  ),
                  const SizedBox(width: AppSpacing.s16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.name, style: AppTextStyles.h3),
                        const SizedBox(height: AppSpacing.s4),
                        Row(
                          children: [
                            Text('SKU: ${p.sku}',
                                style: AppTextStyles.caption),
                            const SizedBox(width: AppSpacing.s12),
                            StatusChip(
                                label: p.status.label, kind: p.status.chipKind),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s24),
              const Divider(),
              const SizedBox(height: AppSpacing.s16),
              Text('Description', style: AppTextStyles.subtitle),
              const SizedBox(height: AppSpacing.s8),
              Text(p.description, style: AppTextStyles.body),
            ],
          ),
        ),
      ],
    );
  }
}

class _SidePanel extends ConsumerWidget {
  const _SidePanel({required this.productId});
  final String productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(productByIdProvider(productId))!;
    final margin = ((p.price - p.cost) / p.price) * 100;

    return AppCard(
      title: 'Prix & stock',
      child: Column(
        children: [
          _Row(label: 'Prix de vente', value: AppFormatters.currency(p.price)),
          _Row(label: 'Coût', value: AppFormatters.currency(p.cost)),
          _Row(
            label: 'Marge',
            value: '${margin.toStringAsFixed(1)} %',
            valueColor: margin > 30 ? AppColors.success : AppColors.warning,
          ),
          const Divider(height: AppSpacing.s32),
          _Row(label: 'Stock disponible', value: AppFormatters.number(p.stock)),
          _Row(
            label: 'Valeur du stock',
            value: AppFormatters.currency(p.stock * p.cost),
          ),
          _Row(label: 'Catégorie', value: p.categoryName),
          _Row(label: 'Marque', value: p.brandName),
          _Row(label: 'Ajouté le', value: AppFormatters.shortDate(p.createdAt)),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          Text(
            value,
            style: AppTextStyles.subtitle.copyWith(color: valueColor),
          ),
        ],
      ),
    );
  }
}
