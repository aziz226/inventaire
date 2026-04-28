import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/models/product.dart';
import '../../../../shared/models/taxonomy.dart';
import '../../../taxonomies/presentation/providers/taxonomies_providers.dart';
import '../providers/products_providers.dart';

class ProductsToolbar extends ConsumerWidget {
  const ProductsToolbar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(productsFilterProvider);
    final notifier = ref.read(productsFilterProvider.notifier);
    final isMobile = Breakpoints.isMobile(context);

    final search = SizedBox(
      width: isMobile ? double.infinity : 320,
      child: TextField(
        onChanged: notifier.setQuery,
        decoration: InputDecoration(
          hintText: 'Rechercher par nom ou SKU…',
          prefixIcon: const Icon(Icons.search, size: 20),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.s12,
            vertical: AppSpacing.s12,
          ),
          fillColor: AppColors.surface,
          filled: true,
        ),
      ),
    );

    final categories = ref.watch(taxonomiesProvider(TaxonomyKind.category));
    final categoryOptions = [
      'Toutes',
      ...categories.where((c) => c.isRoot).map((c) => c.name),
    ];
    final categoryDropdown = _StyledDropdown<String>(
      value: categoryOptions.contains(filter.category)
          ? filter.category
          : 'Toutes',
      items: [
        for (final c in categoryOptions)
          DropdownMenuItem(value: c, child: Text(c)),
      ],
      onChanged: (v) => notifier.setCategory(v ?? 'Toutes'),
    );

    final brands = ref.watch(taxonomiesProvider(TaxonomyKind.brand));
    final brandOptions = ['Toutes', ...brands.map((b) => b.name)];
    final brandDropdown = _StyledDropdown<String>(
      value: brandOptions.contains(filter.brand) ? filter.brand : 'Toutes',
      items: [
        for (final b in brandOptions)
          DropdownMenuItem(
            value: b,
            child: Text(b == 'Toutes' ? 'Toutes les marques' : b),
          ),
      ],
      onChanged: (v) => notifier.setBrand(v ?? 'Toutes'),
    );

    final statusDropdown = _StyledDropdown<ProductStatus?>(
      value: filter.status,
      items: [
        const DropdownMenuItem<ProductStatus?>(
          value: null,
          child: Text('Tous les statuts'),
        ),
        for (final s in ProductStatus.values)
          DropdownMenuItem(value: s, child: Text(s.label)),
      ],
      onChanged: notifier.setStatus,
    );

    final sortDropdown = _StyledDropdown<ProductSort>(
      value: filter.sort,
      items: [
        for (final s in ProductSort.values)
          DropdownMenuItem(
            value: s,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(_sortIcon(s),
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    s.label,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
      onChanged: (v) {
        if (v != null) notifier.setSort(v);
      },
    );

    final resetButton = !filter.isDefault
        ? TextButton.icon(
            onPressed: notifier.reset,
            icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
            label: const Text('Réinitialiser'),
          )
        : null;

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          search,
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(child: categoryDropdown),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: brandDropdown),
            ],
          ),
          const SizedBox(height: AppSpacing.s12),
          Row(
            children: [
              Expanded(child: statusDropdown),
              const SizedBox(width: AppSpacing.s12),
              Expanded(child: sortDropdown),
            ],
          ),
          if (resetButton case final btn?) ...[
            const SizedBox(height: AppSpacing.s12),
            Align(alignment: Alignment.centerRight, child: btn),
          ],
        ],
      );
    }

    return Wrap(
      spacing: AppSpacing.s12,
      runSpacing: AppSpacing.s12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        search,
        SizedBox(width: 200, child: categoryDropdown),
        SizedBox(width: 200, child: brandDropdown),
        SizedBox(width: 200, child: statusDropdown),
        SizedBox(width: 220, child: sortDropdown),
        ?resetButton,
      ],
    );
  }

  IconData _sortIcon(ProductSort s) {
    switch (s) {
      case ProductSort.dateDesc:
      case ProductSort.dateAsc:
        return Icons.calendar_today_outlined;
      case ProductSort.nameAsc:
      case ProductSort.nameDesc:
        return Icons.sort_by_alpha;
      case ProductSort.stockDesc:
      case ProductSort.stockAsc:
        return Icons.inventory_outlined;
      case ProductSort.priceDesc:
      case ProductSort.priceAsc:
        return Icons.euro;
    }
  }
}

class _StyledDropdown<T> extends StatelessWidget {
  const _StyledDropdown({
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.r8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButton<T>(
        value: value,
        isExpanded: true,
        underline: const SizedBox.shrink(),
        icon: const Icon(Icons.keyboard_arrow_down, size: 20),
        style: AppTextStyles.subtitle,
        items: items,
        onChanged: onChanged,
      ),
    );
  }
}
