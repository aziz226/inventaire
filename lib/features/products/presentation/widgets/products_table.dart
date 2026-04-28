import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/widgets/cards/app_card.dart';
import '../../../../shared/widgets/cards/status_chip.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/product_image.dart';
import '../../../../shared/widgets/tables/app_data_table.dart';
import '../providers/products_providers.dart';

class ProductsTable extends ConsumerWidget {
  const ProductsTable({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(filteredProductsProvider);
    final total = ref.watch(productsProvider).length;

    if (products.isEmpty) {
      return AppCard(
        child: EmptyState(
          icon: Icons.search_off,
          title: total == 0 ? 'Aucun produit pour l\'instant' : 'Aucun produit ne correspond à vos filtres',
          subtitle: total == 0
              ? 'Ajoutez votre premier produit pour commencer à suivre votre inventaire.'
              : 'Essayez d\'effacer vos filtres ou de modifier votre recherche.',
          action: total == 0
              ? ElevatedButton.icon(
                  onPressed: () => context.go('/products/new'),
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Ajouter un produit'),
                )
              : OutlinedButton(
                  onPressed: () =>
                      ref.read(productsFilterProvider.notifier).reset(),
                  child: const Text('Effacer les filtres'),
                ),
        ),
      );
    }

    return AppCard(
      padding: EdgeInsets.zero,
      child: AppDataTable(
        columns: const [
          'Produit',
          'SKU',
          'Catégorie',
          'Prix',
          'Stock',
          'Statut',
          'Actions',
        ],
        rows: [
          for (final p in products)
            [
              // Product — icon + name/brand
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ProductImage(imageUrl: p.imageUrl),
                  const SizedBox(width: AppSpacing.s12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(p.name, style: AppTextStyles.subtitle),
                      Text(p.brandName, style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
              Text(p.sku, style: AppTextStyles.body),
              Text(p.categoryName, style: AppTextStyles.body),
              Text(AppFormatters.currency(p.price),
                  style: AppTextStyles.subtitle),
              Text(AppFormatters.number(p.stock)),
              StatusChip(label: p.status.label, kind: p.status.chipKind),
              _RowActions(product: p),
            ],
        ],
      ),
    );
  }
}

class _RowActions extends ConsumerWidget {
  const _RowActions({required this.product});
  final Product product;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: const Icon(Icons.visibility_outlined, size: 18),
          tooltip: 'Voir',
          onPressed: () => context.go('/products/${product.id}'),
        ),
        IconButton(
          icon: const Icon(Icons.edit_outlined, size: 18),
          tooltip: 'Modifier',
          onPressed: () => context.go('/products/${product.id}/edit'),
        ),
        IconButton(
          icon: const Icon(Icons.delete_outline,
              size: 18, color: AppColors.danger),
          tooltip: 'Supprimer',
          onPressed: () => _confirmDelete(context, ref),
        ),
      ],
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ce produit ?'),
        content: Text(
            'Supprimer « ${product.name} » ? Cette action est irréversible.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(productsRepositoryProvider).delete(product.id);
      } catch (e) {
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Échec de la suppression : $e'),
            backgroundColor: AppColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}

