import 'dart:math';

import '../../domain/models/ayah_quote.dart';
import '../../domain/models/divine_name.dart';
import '../content/ayah_quotes.dart';
import '../content/divine_names.dart';
import '../content/supplications.dart';
import '../content/tasbih_phrases.dart';

/// مختارات الصفحة الرئيسية، تتجدّد مع كل تشغيل.
class ReflectionsRepository {
  ReflectionsRepository([Random? random]) : _random = random ?? Random();

  final Random _random;

  AyahQuote randomAyah() => _pick(ayahQuotes);
  DivineName randomName() => _pick(divineNames);
  String randomSupplication() => _pick(supplications);
  String randomTasbih() => _pick(tasbihPhrases);

  T _pick<T>(List<T> items) => items[_random.nextInt(items.length)];
}
