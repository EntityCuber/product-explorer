import 'package:dio/dio.dart';

import '../../constants/endpoints.dart';
import '../models/products_filter.dart';

class ProductsApi {
  ProductsApi({required this._dio});

  final Dio _dio;

  Future<String> fetchProducts({
    required int limit,
    required int skip,
    ProductsFilter filter = const ProductsFilter(),
  }) {
    final path = filter.query.isNotEmpty
        ? Endpoints.search
        : filter.category.isNotEmpty
        ? Endpoints.category(filter.category)
        : Endpoints.products;

    return _get(path, {
      if (filter.query.isNotEmpty) 'q': filter.query,
      'sortBy': ?filter.sort.sortBy,
      'order': ?filter.sort.order,
      'limit': limit,
      'skip': skip,
    });
  }

  Future<String> fetchCategories() => _get(Endpoints.categories);

  Future<String> _get(String path, [Map<String, Object>? query]) async {
    final response = await _dio.get<String>(
      path,
      queryParameters: query,
      options: Options(responseType: ResponseType.plain),
    );

    return response.data ?? '';
  }
}
