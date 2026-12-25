import 'package:get_storage/get_storage.dart';

class KeyValueStore {
  final GetStorage _box = GetStorage();

  static Future<void> initialize() => GetStorage.init();

  T? read<T>(String key) => _box.read<T>(key);

  Future<void> write(String key, Object value) => _box.write(key, value);
}
