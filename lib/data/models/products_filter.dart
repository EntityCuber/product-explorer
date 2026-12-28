enum ProductSort {
  none('Sort'),
  priceLow('Price: low to high', sortBy: 'price', order: 'asc'),
  priceHigh('Price: high to low', sortBy: 'price', order: 'desc'),
  topRated('Top rated', sortBy: 'rating', order: 'desc'),
  name('Name', sortBy: 'title', order: 'asc');

  const ProductSort(this.label, {this.sortBy, this.order});

  final String label;
  final String? sortBy;
  final String? order;
}

/// The API can't search inside a category, so only one of them is set.
class ProductsFilter {
  const ProductsFilter({
    this.query = '',
    this.category = '',
    this.sort = ProductSort.none,
  });

  final String query;
  final String category;
  final ProductSort sort;

  bool get isEmpty =>
      query.isEmpty && category.isEmpty && sort == ProductSort.none;

  @override
  bool operator ==(Object other) =>
      other is ProductsFilter &&
      other.query == query &&
      other.category == category &&
      other.sort == sort;

  @override
  int get hashCode => Object.hash(query, category, sort);
}
