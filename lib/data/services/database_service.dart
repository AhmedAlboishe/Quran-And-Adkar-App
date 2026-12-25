import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// يفتح قاعدة الأذكار، وينسخها من الأصول في أول تشغيل فقط
/// كي لا تضيع أذكار المستخدم المضافة.
class DatabaseService {
  static const _fileName = 'tadabrApp.db';

  Future<Database>? _opening;

  Future<Database> get _database => _opening ??= _open();

  Future<Database> _open() async {
    try {
      final path = p.join(await getDatabasesPath(), _fileName);
      if (!await databaseExists(path)) await _copyFromAssets(path);
      return await openDatabase(path, version: 1);
    } catch (_) {
      _opening = null;
      rethrow;
    }
  }

  Future<void> _copyFromAssets(String path) async {
    await Directory(p.dirname(path)).create(recursive: true);
    final data = await rootBundle.load('assets/data/$_fileName');
    await File(path).writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
  }

  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
  }) async =>
      (await _database).query(
        table,
        columns: columns,
        where: where,
        whereArgs: whereArgs,
        groupBy: groupBy,
      );

  Future<int> insert(String table, Map<String, Object?> values) async =>
      (await _database).insert(table, values);

  Future<int> update(String table, Map<String, Object?> values, int id) async =>
      (await _database).update(table, values, where: 'id = ?', whereArgs: [id]);

  Future<int> delete(String table, int id) async =>
      (await _database).delete(table, where: 'id = ?', whereArgs: [id]);
}
