class ProductItem {
  const ProductItem({
    required this.name,
    required this.category,
    required this.sold,
    required this.revenue,
  });

  final String name;
  final String category;
  final int sold;
  final double revenue;
}
