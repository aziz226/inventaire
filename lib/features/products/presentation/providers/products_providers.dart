import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/product.dart';
import '../../../../shared/models/taxonomy.dart';
import '../../../taxonomies/presentation/providers/taxonomies_providers.dart';
import '../../data/products_repository.dart';

final productsRepositoryProvider =
    Provider<ProductsRepository>((_) => productsRepository);

/// Flux temps réel des produits (raw, sans jointure catégorie/marque).
final _rawProductsStreamProvider = StreamProvider.autoDispose<List<Product>>(
    (ref) => ref.watch(productsRepositoryProvider).watch());

/// Produits avec `categoryName` / `brandName` résolus depuis les streams
/// taxonomies (on évite les jointures SQL côté client).
final productsStreamProvider =
    Provider.autoDispose<AsyncValue<List<Product>>>((ref) {
  final raw = ref.watch(_rawProductsStreamProvider);
  final categories = ref.watch(taxonomiesProvider(TaxonomyKind.category));
  final brands = ref.watch(taxonomiesProvider(TaxonomyKind.brand));

  return raw.whenData((list) {
    final catById = {for (final c in categories) c.id: c.name};
    final brandById = {for (final b in brands) b.id: b.name};
    return [
      for (final p in list)
        p.copyWith(
          categoryName: catById[p.categoryId] ?? '',
          brandName: brandById[p.brandId] ?? '',
        ),
    ];
  });
});

final productsProvider = Provider<List<Product>>((ref) {
  return ref.watch(productsStreamProvider).asData?.value ?? const [];
});

// ---------------------------------------------------------------------------
// Filtres
// ---------------------------------------------------------------------------
/// Options de tri pour la liste produits.
enum ProductSort {
  dateDesc('Plus récent d\'abord'),
  dateAsc('Plus ancien d\'abord'),
  nameAsc('Nom A → Z'),
  nameDesc('Nom Z → A'),
  stockDesc('Stock élevé d\'abord'),
  stockAsc('Stock faible d\'abord'),
  priceDesc('Prix décroissant'),
  priceAsc('Prix croissant');

  const ProductSort(this.label);
  final String label;
}

class ProductsFilter {
  const ProductsFilter({
    this.query = '',
    this.category = 'Toutes',
    this.brand = 'Toutes',
    this.status,
    this.sort = ProductSort.dateDesc,
  });

  final String query;
  final String category;
  final String brand;
  final ProductStatus? status;
  final ProductSort sort;

  bool get isDefault =>
      query.isEmpty &&
      category == 'Toutes' &&
      brand == 'Toutes' &&
      status == null &&
      sort == ProductSort.dateDesc;

  ProductsFilter copyWith({
    String? query,
    String? category,
    String? brand,
    ProductStatus? status,
    ProductSort? sort,
    bool clearStatus = false,
  }) {
    return ProductsFilter(
      query: query ?? this.query,
      category: category ?? this.category,
      brand: brand ?? this.brand,
      status: clearStatus ? null : (status ?? this.status),
      sort: sort ?? this.sort,
    );
  }
}

class ProductsFilterNotifier extends Notifier<ProductsFilter> {
  @override
  ProductsFilter build() => const ProductsFilter();

  void setQuery(String q) => state = state.copyWith(query: q);
  void setCategory(String c) => state = state.copyWith(category: c);
  void setBrand(String b) => state = state.copyWith(brand: b);
  void setStatus(ProductStatus? s) =>
      state = state.copyWith(status: s, clearStatus: s == null);
  void setSort(ProductSort s) => state = state.copyWith(sort: s);
  void reset() => state = const ProductsFilter();
}

final productsFilterProvider =
    NotifierProvider<ProductsFilterNotifier, ProductsFilter>(
        ProductsFilterNotifier.new);

final filteredProductsProvider = Provider<List<Product>>((ref) {
  final all = ref.watch(productsProvider);
  final f = ref.watch(productsFilterProvider);

  final filtered = all.where((p) {
    if (f.query.isNotEmpty) {
      final q = f.query.toLowerCase();
      if (!p.name.toLowerCase().contains(q) &&
          !p.sku.toLowerCase().contains(q)) {
        return false;
      }
    }
    if (f.category != 'Toutes' && p.categoryName != f.category) return false;
    if (f.brand != 'Toutes' && p.brandName != f.brand) return false;
    if (f.status != null && p.status != f.status) return false;
    return true;
  }).toList();

  switch (f.sort) {
    case ProductSort.dateDesc:
      filtered.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    case ProductSort.dateAsc:
      filtered.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    case ProductSort.nameAsc:
      filtered.sort((a, b) =>
          a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    case ProductSort.nameDesc:
      filtered.sort((a, b) =>
          b.name.toLowerCase().compareTo(a.name.toLowerCase()));
    case ProductSort.stockDesc:
      filtered.sort((a, b) => b.stock.compareTo(a.stock));
    case ProductSort.stockAsc:
      filtered.sort((a, b) => a.stock.compareTo(b.stock));
    case ProductSort.priceDesc:
      filtered.sort((a, b) => b.price.compareTo(a.price));
    case ProductSort.priceAsc:
      filtered.sort((a, b) => a.price.compareTo(b.price));
  }
  return filtered;
});

final productByIdProvider = Provider.family<Product?, String>((ref, id) {
  final all = ref.watch(productsProvider);
  try {
    return all.firstWhere((p) => p.id == id);
  } catch (_) {
    return null;
  }
});

// ───────────────────────────────────────────────────────────────────────────
// Agrégats de stock (utilisés aussi par le module Comptabilité)
// ───────────────────────────────────────────────────────────────────────────

/// Nombre total d'unités en stock, tous produits confondus.
final totalStockUnitsProvider = Provider<int>((ref) {
  return ref
      .watch(productsProvider)
      .fold<int>(0, (a, p) => a + p.stock);
});

/// Valeur totale du stock au prix d'achat (coût). Considéré comme actif
/// de l'entreprise dans la vue Comptabilité.
final totalStockValueProvider = Provider<double>((ref) {
  return ref
      .watch(productsProvider)
      .fold<double>(0, (a, p) => a + p.stock * p.cost);
});

/// Valeur totale du stock au prix de vente (potentiel de chiffre d'affaires).
final potentialRevenueProvider = Provider<double>((ref) {
  return ref
      .watch(productsProvider)
      .fold<double>(0, (a, p) => a + p.stock * p.price);
});
