import 'package:flutter_test/flutter_test.dart';
import 'package:product_explorer/data/models/product.dart';

import '../helpers.dart';

void main() {
  test('parses a product with integer price and reviews', () {
    final product = Product.fromJson(productJson(1));

    expect(product.price, 10.0);
    expect(product.brand, 'Acme');
    expect(product.reviews.single.reviewerName, 'Sam');
    expect(product.reviews.single.date?.year, 2025);
  });

  test('tolerates missing optional fields', () {
    final product = Product.fromJson({'id': 1, 'title': 'Apple', 'price': 2});

    expect(product.brand, isNull);
    expect(product.dimensions, isNull);
    expect(product.images, isEmpty);
    expect(product.reviews, isEmpty);
  });
}
