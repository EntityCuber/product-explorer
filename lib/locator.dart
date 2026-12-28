import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import 'constants/endpoints.dart';
import 'data/repositories/products_repository.dart';
import 'data/services/cache_store.dart';
import 'data/services/products_api.dart';

final locator = GetIt.instance;

Future<void> setupLocator() async {
  await Hive.initFlutter();
  final cacheBox = await Hive.openLazyBox<String>('api_cache');

  locator
    ..registerLazySingleton(
      () => Dio(
        BaseOptions(
          baseUrl: Endpoints.baseUrl,
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      ),
    )
    ..registerLazySingleton(() => ProductsApi(dio: locator()))
    ..registerLazySingleton<CacheStore>(() => HiveCacheStore(cacheBox))
    ..registerLazySingleton(
      () => ProductsRepository(api: locator(), cache: locator()),
    );
}
