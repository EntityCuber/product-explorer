import 'product.dart';

class ProductPage {
  const ProductPage({
    required this.products,
    required this.total,
    this.fromCache = false,
  });

  factory ProductPage.fromJson(
    Map<String, dynamic> json, {
    bool fromCache = false,
  }) {
    return ProductPage(
      products: (json['products'] as List)
          .map((product) => Product.fromJson(product as Map<String, dynamic>))
          .toList(),
      total: json['total'] as int,
      fromCache: fromCache,
    );
  }

  final List<Product> products;
  final int total;

  /// True when the request failed and saved data was used.
  final bool fromCache;
}
