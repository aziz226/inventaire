import '../widgets/cards/status_chip.dart';

enum ProductStatus {
  inStock('En stock', StatusChipKind.success),
  lowStock('Stock faible', StatusChipKind.warning),
  outOfStock('Rupture', StatusChipKind.danger);

  const ProductStatus(this.label, this.chipKind);
  final String label;
  final StatusChipKind chipKind;

  static ProductStatus fromStock(int stock) {
    if (stock == 0) return outOfStock;
    if (stock < 30) return lowStock;
    return inStock;
  }
}

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.categoryId,
    required this.categoryName,
    required this.brandId,
    required this.brandName,
    required this.price,
    required this.cost,
    required this.stock,
    required this.description,
    required this.createdAt,
    this.imageUrl,
    this.userId,
  });

  final String id;
  final String? userId;
  final String name;
  final String sku;
  final String? categoryId;
  final String categoryName;    // snapshot pour l'affichage (jointure déballée)
  final String? brandId;
  final String brandName;        // snapshot pour l'affichage
  final double price;
  final double cost;
  final int stock;
  final String description;
  final DateTime createdAt;
  final String? imageUrl;

  ProductStatus get status => ProductStatus.fromStock(stock);

  /// Champs sérialisés vers Supabase (sans les noms joints).
  Map<String, dynamic> toInsert() => {
        'name': name,
        'sku': sku,
        'category_id': categoryId,
        'brand_id': brandId,
        'price': price,
        'cost': cost,
        'stock': stock,
        'description': description,
        'image_url': imageUrl,
      };

  /// Hydratation depuis une ligne Supabase. Les noms catégorie/marque sont
  /// résolus en amont côté provider (on ne fait pas de jointure automatique).
  factory Product.fromRow(
    Map<String, dynamic> row, {
    String categoryName = '',
    String brandName = '',
  }) {
    return Product(
      id: row['id'] as String,
      userId: row['user_id'] as String?,
      name: row['name'] as String,
      sku: row['sku'] as String,
      categoryId: row['category_id'] as String?,
      categoryName: categoryName,
      brandId: row['brand_id'] as String?,
      brandName: brandName,
      price: (row['price'] as num).toDouble(),
      cost: (row['cost'] as num).toDouble(),
      stock: (row['stock'] as num).toInt(),
      description: (row['description'] as String?) ?? '',
      imageUrl: row['image_url'] as String?,
      createdAt: DateTime.parse(row['created_at'] as String),
    );
  }

  Product copyWith({
    String? name,
    String? sku,
    String? categoryId,
    String? categoryName,
    String? brandId,
    String? brandName,
    double? price,
    double? cost,
    int? stock,
    String? description,
    String? imageUrl,
    bool clearImage = false,
  }) {
    return Product(
      id: id,
      userId: userId,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      brandId: brandId ?? this.brandId,
      brandName: brandName ?? this.brandName,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      stock: stock ?? this.stock,
      description: description ?? this.description,
      imageUrl: clearImage ? null : (imageUrl ?? this.imageUrl),
      createdAt: createdAt,
    );
  }
}
