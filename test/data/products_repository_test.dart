import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:product_explorer/data/services/cache_store.dart';

import '../helpers.dart';

void main() {
  test('requests the expected page', () async {
    late Uri requested;
    final repository = buildRepository((request) async {
      requested = request.uri;
      return pageResponse([3, 4], total: 10);
    });

    final page = await repository.getProducts(skip: 2);

    expect(requested.path, '/products');
    expect(requested.queryParameters, {'limit': '2', 'skip': '2'});
    expect(page.total, 10);
    expect(page.fromCache, isFalse);
  });

  test('falls back to cached data when the request fails', () async {
    var online = true;
    final repository = buildRepository((_) async {
      if (!online) throw const SocketException('offline');
      return pageResponse([1, 2]);
    });

    await repository.getProducts();
    online = false;
    final page = await repository.getProducts();

    expect(page.fromCache, isTrue);
    expect(page.products.map((product) => product.id), [1, 2]);
  });

  test('throws when the request fails and nothing is cached', () {
    final repository = buildRepository(
      (_) async => ResponseBody.fromString('', 500),
    );

    expect(repository.getProducts(), throwsA(isA<DioException>()));
  });

  test('HiveCacheStore keeps values after the box is reopened', () async {
    final directory = await Directory.systemTemp.createTemp('cache_test');
    Hive.init(directory.path);
    addTearDown(() async {
      await Hive.close();
      await directory.delete(recursive: true);
    });

    final box = await Hive.openLazyBox<String>('cache');
    await HiveCacheStore(box).write('key', 'value');
    await box.close();

    final reopened = HiveCacheStore(await Hive.openLazyBox<String>('cache'));
    expect(await reopened.read('key'), 'value');
    expect(await reopened.read('missing'), isNull);
  });
}
