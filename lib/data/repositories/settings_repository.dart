import 'package:flutter/foundation.dart';

import '../services/key_value_store.dart';

class SettingsRepository extends ChangeNotifier {
  SettingsRepository(this._store);

  static const _darkModeKey = 'isDarkMode';

  final KeyValueStore _store;

  bool get isDarkMode => _store.read<bool>(_darkModeKey) ?? false;

  Future<void> setDarkMode(bool value) async {
    if (value == isDarkMode) return;
    final saving = _store.write(_darkModeKey, value);
    notifyListeners();
    await saving;
  }
}
