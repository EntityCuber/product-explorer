part of 'products_bloc.dart';

enum ProductsStatus { loading, success, failure }

class ProductsState {
  const ProductsState({
    this.status = ProductsStatus.loading,
    this.filter = const ProductsFilter(),
    this.products = const [],
    this.total = 0,
    this.isOffline = false,
    this.loadMoreFailed = false,
  });

  final ProductsStatus status;
  final ProductsFilter filter;
  final List<Product> products;
  final int total;
  final bool isOffline;
  final bool loadMoreFailed;

  bool get hasMore => products.length < total;

  ProductsState copyWith({
    List<Product>? products,
    int? total,
    bool? isOffline,
    bool? loadMoreFailed,
  }) {
    return ProductsState(
      status: status,
      filter: filter,
      products: products ?? this.products,
      total: total ?? this.total,
      isOffline: isOffline ?? this.isOffline,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}
