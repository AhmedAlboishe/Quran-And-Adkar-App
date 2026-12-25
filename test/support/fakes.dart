import 'dart:math';

import 'package:quran/data/repositories/dhikr_repository.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/services/app_update_service.dart';
import 'package:quran/data/services/database_service.dart';
import 'package:quran/data/services/haptics_service.dart';
import 'package:quran/data/services/key_value_store.dart';
import 'package:quran/data/services/sharing_service.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran_library/quran.dart' show AyahModel;
import 'dart:ui';

/// الخميس 24 ديسمبر 2026، الموافق 15 رجب 1448، صباحاً.
DateTime thursdayMorning() => DateTime(2026, 12, 24, 8);
DateTime thursdayEvening() => DateTime(2026, 12, 24, 17, 30);
DateTime fridayMorning() => DateTime(2026, 12, 25, 8);

class FakeStore implements KeyValueStore {
  FakeStore([Map<String, Object>? values]) : values = values ?? {};

  final Map<String, Object> values;

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write(String key, Object value) async => values[key] = value;
}

/// جدول الأذكار في الذاكرة، بالاستعلامين اللذين يحتاجهما المستودع.
class FakeDatabase implements DatabaseService {
  FakeDatabase([Map<DhikrCategory, List<(String, int)>> seed = const {}]) {
    for (final MapEntry(:key, :value) in seed.entries) {
      for (final (text, repetition) in value) {
        rows.add({
          'id': ++_lastId,
          'category': key.storageKey,
          'deker': text,
          'repetition': repetition,
        });
      }
    }
  }

  final List<Map<String, Object?>> rows = [];
  int _lastId = 0;

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
  }) async {
    if (groupBy != null) {
      final totals = <Object?, int>{};
      for (final row in rows) {
        totals.update(row[groupBy], (n) => n + 1, ifAbsent: () => 1);
      }
      return [
        for (final MapEntry(:key, :value) in totals.entries)
          {groupBy: key, 'total': value},
      ];
    }
    return [
      for (final row in rows)
        if (row['category'] == whereArgs!.single) {...row},
    ];
  }

  @override
  Future<int> insert(String table, Map<String, Object?> values) async {
    rows.add({'id': ++_lastId, ...values});
    return _lastId;
  }

  @override
  Future<int> update(String table, Map<String, Object?> values, int id) async {
    rows.firstWhere((row) => row['id'] == id).addAll(values);
    return 1;
  }

  @override
  Future<int> delete(String table, int id) async {
    rows.removeWhere((row) => row['id'] == id);
    return 1;
  }
}

class FakeHaptics implements HapticsService {
  int ticks = 0;

  @override
  Future<void> tick() async => ticks++;
}

class FakeSharing implements SharingService {
  String? copied;
  String? shared;

  @override
  Future<void> copy(String text) async => copied = text;

  @override
  Future<void> share(String text, {Rect? origin}) async => shared = text;
}

class FakeUpdates implements AppUpdateService {
  @override
  Future<void> checkForUpdate() async {}
}

/// فهرس المصحف حقيقي، وما يلمس quran_library مسجَّل فقط.
class FakeQuran extends QuranRepository {
  FakeQuran(this.store) : super(store);

  final FakeStore store;
  int controlToggles = 0;
  int clearedSelections = 0;

  @override
  void goTo(int page) => markRead(page);

  @override
  void markRead(int page) {
    store.values['last_page'] = page;
    notifyListeners();
  }

  @override
  void toggleControls() => controlToggles++;

  @override
  void clearSelection() => clearedSelections++;
}

AyahModel ayahModel({required int surah, required int number}) => AyahModel(
      ayahUQNumber: number,
      ayahNumber: number,
      text: 'نص',
      ayaTextEmlaey: 'نص',
      juz: 1,
      page: 1,
      surahNumber: surah,
    );

const wakingSeed = {
  DhikrCategory.waking: [('ذكر أول', 1), ('ذكر ثان', 2)],
};

DhikrRepository dhikrRepository({
  Map<DhikrCategory, List<(String, int)>> seed = wakingSeed,
  FakeStore? store,
  FakeDatabase? database,
}) =>
    DhikrRepository(database ?? FakeDatabase(seed), store ?? FakeStore());

/// يعيد دائماً العنصر ذا الترتيب [index].
class FixedRandom implements Random {
  const FixedRandom(this.index);

  final int index;

  @override
  int nextInt(int max) => index % max;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}
