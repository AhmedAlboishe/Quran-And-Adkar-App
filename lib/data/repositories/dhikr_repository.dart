import 'package:flutter/foundation.dart';

import '../../domain/models/dhikr.dart';
import '../../domain/models/dhikr_category.dart';
import '../services/database_service.dart';
import '../services/key_value_store.dart';

/// المصدر الوحيد للأذكار ولمجموع ما قرأه المستخدم.
class DhikrRepository extends ChangeNotifier {
  DhikrRepository(this._database, this._store);

  static const _table = 'adkar';
  static const _totalKey = 'totalAdkar';

  final DatabaseService _database;
  final KeyValueStore _store;

  int get totalRead => _store.read<int>(_totalKey) ?? 0;

  Future<void> addToTotal(int amount) async {
    final saving = _store.write(_totalKey, totalRead + amount);
    notifyListeners();
    await saving;
  }

  Future<List<Dhikr>> byCategory(DhikrCategory category) async {
    final rows = await _database.query(
      _table,
      where: 'category = ?',
      whereArgs: [category.storageKey],
    );
    return [for (final row in rows) Dhikr.fromRow(category, row)];
  }

  Future<Map<DhikrCategory, int>> countByCategory() async {
    final rows = await _database.query(
      _table,
      columns: ['category', 'COUNT(*) AS total'],
      groupBy: 'category',
    );
    return {
      for (final row in rows)
        if (DhikrCategory.fromStorage(row['category']) case final category?)
          category: row['total']! as int,
    };
  }

  Future<Dhikr> add({
    required DhikrCategory category,
    required String text,
    required int repetition,
  }) async {
    final id = await _database.insert(_table, {
      'category': category.storageKey,
      'deker': text,
      'repetition': repetition,
    });
    notifyListeners();
    return Dhikr(
      id: id,
      category: category,
      text: text,
      repetition: repetition,
    );
  }

  Future<void> update(Dhikr dhikr) async {
    await _database.update(
      _table,
      {'deker': dhikr.text, 'repetition': dhikr.repetition},
      dhikr.id,
    );
    notifyListeners();
  }

  Future<void> delete(Dhikr dhikr) async {
    await _database.delete(_table, dhikr.id);
    notifyListeners();
  }
}
