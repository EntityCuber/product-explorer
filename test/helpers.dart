import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:product_explorer/data/repositories/products_repository.dart';
import 'package:product_explorer/data/services/cache_store.dart';
import 'package:product_explorer/data/services/products_api.dart';

typedef RequestHandler = Future<ResponseBody> Function(RequestOptions request);

/// Answers requests without using the network.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.handler, {this.categories = const []});

  final List<String> categories;

  final RequestHandler handler;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    if (options.path == '/products/categories') {
      final body = [
        for (final slug in categories)
          {'slug': slug, 'name': slug.toUpperCase()},
      ];
      return Future.value(ResponseBody.fromString(jsonEncode(body), 200));
    }
    return handler(options);
  }

  @override
  void close({bool force = false}) {}
}

class MemoryCacheStore implements CacheStore {
  final Map<String, String> entries = {};

  @override
  Future<String?> read(String key) async => entries[key];

  @override
  Future<void> write(String key, String value) async => entries[key] = value;
}

Map<String, dynamic> productJson(int id) {
  return {
    'id': id,
    'title': 'Product $id',
    'description': 'Description $id',
    'category': 'home-decoration',
    'price': 10,
    'discountPercentage': 12.5,
    'rating': 4.25,
    'stock': 7,
    'brand': 'Acme',
    'tags': ['decor'],
    'images': <String>[],
    'thumbnail': '',
    'reviews': [
      {
        'rating': 5,
        'comment': 'Great',
        'date': '2025-04-30T09:41:02.053Z',
        'reviewerName': 'Sam',
      },
    ],
  };
}

ResponseBody pageResponse(List<int> ids, {int? total}) {
  return ResponseBody.fromString(
    jsonEncode({
      'products': ids.map(productJson).toList(),
      'total': total ?? ids.length,
    }),
    200,
  );
}

ProductsRepository buildRepository(
  RequestHandler handler, {
  CacheStore? cache,
  int pageSize = 2,
  List<String> categories = const [],
}) {
  return ProductsRepository(
    api: ProductsApi(
      dio: Dio(BaseOptions(baseUrl: 'https://dummyjson.com'))
        ..httpClientAdapter = FakeHttpAdapter(handler, categories: categories),
    ),
    cache: cache ?? MemoryCacheStore(),
    pageSize: pageSize,
  );
}
