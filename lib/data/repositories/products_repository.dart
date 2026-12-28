import 'dart:convert';

import '../models/category.dart';
import '../models/product_page.dart';
import '../models/products_filter.dart';
import '../services/cache_store.dart';
import '../services/products_api.dart';

class ProductsRepository {
  ProductsRepository({
    required this._api,
    required this._cache,
    this.pageSize = 20,
  });

  final ProductsApi _api;
  final CacheStore _cache;
  final int pageSize;

  Future<ProductPage> getProducts({
    int skip = 0,
    ProductsFilter filter = const ProductsFilter(),
  }) {
    final suffix = filter.isEmpty
        ? ''
        : '_${base64Url.encode(utf8.encode('${filter.query}|${filter.category}|${filter.sort.name}'))}';

    return _networkFirst(
      key: 'products_${pageSize}_$skip$suffix',
      fetch: () =>
          _api.fetchProducts(limit: pageSize, skip: skip, filter: filter),
      parse: (body, fromCache) => ProductPage.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
        fromCache: fromCache,
      ),
    );
  }

  Future<List<Category>> getCategories() {
    return _networkFirst(
      key: 'categories',
      fetch: _api.fetchCategories,
      parse: (body, _) => (jsonDecode(body) as List)
          .map((item) => Category.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }

  /// Tries the network, then the saved copy if that fails.
  Future<T> _networkFirst<T>({
    required String key,
    required Future<String> Function() fetch,
    required T Function(String body, bool fromCache) parse,
  }) async {
    try {
      final body = await fetch();
      final result = parse(body, false);
      await _save(key, body);
      return result;
    } catch (_) {
      try {
        final cached = await _cache.read(key);
        if (cached != null) return parse(cached, true);
      } catch (_) {}
      rethrow;
    }
  }

  Future<void> _save(String key, String body) async {
    try {
      await _cache.write(key, body);
    } catch (_) {
      return;
    }
  }
}
