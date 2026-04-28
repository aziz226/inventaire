enum TaxonomyKind { category, brand }

class Taxonomy {
  const Taxonomy({
    required this.id,
    required this.kind,
    required this.name,
    required this.description,
    required this.productCount,
    required this.createdAt,
    this.parentId,
  });

  final String id;
  final TaxonomyKind kind;
  final String name;
  final String description;
  final int productCount;
  final DateTime createdAt;

  /// `null` for root items. For categories, points to the parent category id
  /// when this item is a sub-category. Brands don't use hierarchy.
  final String? parentId;

  bool get isRoot => parentId == null;
  bool get isSubCategory => parentId != null && kind == TaxonomyKind.category;

  Taxonomy copyWith({
    String? name,
    String? description,
    String? parentId,
    bool clearParent = false,
  }) {
    return Taxonomy(
      id: id,
      kind: kind,
      name: name ?? this.name,
      description: description ?? this.description,
      productCount: productCount,
      createdAt: createdAt,
      parentId: clearParent ? null : (parentId ?? this.parentId),
    );
  }
}
