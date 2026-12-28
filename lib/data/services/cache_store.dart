import 'package:hive_ce/hive_ce.dart';

/// Keeps API responses on the device for offline use.
abstract interface class CacheStore {
  Future<String?> read(String key);

  Future<void> write(String key, String value);
}

class HiveCacheStore implements CacheStore {
  HiveCacheStore(this._box);

  final LazyBox<String> _box;

  @override
  Future<String?> read(String key) => _box.get(key);

  @override
  Future<void> write(String key, String value) => _box.put(key, value);
}
