import 'dart:ui';

import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:get/get.dart';

import '../../../../data/content/mushaf_index.dart';
import '../../../../data/repositories/dhikr_repository.dart';
import '../../../../data/repositories/occasions_repository.dart';
import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/repositories/reflections_repository.dart';
import '../../../../data/services/haptics_service.dart';
import '../../../../data/services/sharing_service.dart';
import '../../../../domain/models/ayah_quote.dart';
import '../../../../domain/models/day_period.dart';
import '../../../../domain/models/dhikr_category.dart';
import '../../../../domain/models/divine_name.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../domain/models/riwayah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../../utils/clock.dart';

class HomeViewModel extends GetxController {
  HomeViewModel({
    required DhikrRepository dhikr,
    required QuranRepository quran,
    required ReflectionsRepository reflections,
    required OccasionsRepository occasions,
    required SharingService sharing,
    required HapticsService haptics,
    Clock clock = DateTime.now,
  })  : _dhikr = dhikr,
        _quran = quran,
        _occasions = occasions,
        _sharing = sharing,
        _haptics = haptics,
        _clock = clock,
        _quote = reflections.randomAyah(),
        divineName = reflections.randomName(),
        supplication = reflections.randomSupplication(),
        tasbih = reflections.randomTasbih();

  static const tasbihGoal = 3;
  static const fridayReminder =
      'من قرأ سورةَ الكهفِ في يومِ الجمعةِ ، أضاء له من النورِ ما بين الجمُعتَينِ';

  final DhikrRepository _dhikr;
  final QuranRepository _quran;
  final OccasionsRepository _occasions;
  final SharingService _sharing;
  final HapticsService _haptics;
  final Clock _clock;

  /// آية اليوم بترقيم حفص.
  final AyahQuote _quote;
  final DivineName divineName;
  final String supplication;
  final String tasbih;

  late final AppLifecycleListener _lifecycle;
  Map<DhikrCategory, int> _counts = const {};
  int _tasbihCount = 0;
  late AyahQuote _ayah = _quote;
  late Riwayah _riwayah = _quran.riwayah;
  bool _isAyahReady = false;

  int get tasbihCount => _tasbihCount;

  DayPeriod get period => DayPeriod.at(_clock());

  /// أذكار الوقت الحالي أولاً.
  DhikrCategory get currentAdhkar => period.adhkar;
  DhikrCategory get otherAdhkar => period == DayPeriod.morning
      ? DhikrCategory.evening
      : DhikrCategory.morning;

  bool get isFriday => _clock().weekday == DateTime.friday;

  String get hijriDate {
    final now = _clock();
    final hijri = _occasions.hijriDay(now);
    return '${now.arabicWeekday}، ${hijri.day.toArabic()} '
        '${hijriMonthNames[hijri.month - 1]} ${hijri.year.toArabic()}\u00A0هـ';
  }

  /// آية اليوم في الرواية المعروضة.
  AyahQuote get ayah => _ayah;

  Riwayah get riwayah => _quran.riwayah;

  String get ayahReference {
    final numbers = ayah.ayahNumbers.map((number) => number.toArabic());
    final noun = switch (numbers.length) {
      1 => 'الآية',
      2 => 'الآيتان',
      _ => 'الآيات',
    };
    return 'سورة ${surahs[ayah.surahNumber - 1].name}، '
        '$noun ${numbers.join(' و')}';
  }

  /// هل جُهّز خط المصحف لآية اليوم؟
  bool get isAyahReady => _isAyahReady;

  bool get isTajweedColored => _quran.isTajweedColored;

  ReadingPosition get lastPosition => _quran.lastPosition;

  /// «٣١ ذكراً»، أو null قبل اكتمال التحميل.
  String? countLabel(DhikrCategory category) => switch (_counts[category]) {
        final count? => ArabicNoun.dhikr.count(count),
        null => null,
      };

  @override
  void onInit() {
    super.onInit();
    _dhikr.addListener(_loadCounts);
    _quran
      ..addListener(_onQuranChanged)
      ..whenReady(_prepareAyah);
    // قد يعود المستخدم إلى التطبيق وقد تغيّر الوقت أو اليوم.
    _lifecycle = AppLifecycleListener(onResume: update);
    _loadCounts();
  }

  @override
  void onClose() {
    _dhikr.removeListener(_loadCounts);
    _quran.removeListener(_onQuranChanged);
    _lifecycle.dispose();
    super.onClose();
  }

  void _onQuranChanged() {
    if (_quran.isReady && _riwayah != _quran.riwayah) _prepareAyah();
    update();
  }

  Future<void> _prepareAyah() async {
    final riwayah = _riwayah = _quran.riwayah;
    _isAyahReady = false;
    _ayah = _quran.quoteInRiwayah(_quote);
    await _quran.prepareAyah(ayah.surahNumber, ayah.ayahNumber);
    if (riwayah != _riwayah) return;
    _isAyahReady = true;
    update();
  }

  Future<void> _loadCounts() async {
    _counts = await _dhikr.countByCategory();
    update();
  }

  void tapTasbih() {
    _tasbihCount = _tasbihCount >= tasbihGoal ? 1 : _tasbihCount + 1;
    _haptics.tick();
    update();
  }

  void resetTasbih() {
    _tasbihCount = 0;
    update();
  }

  void prepareLastReading() => _quran.goTo(lastPosition.page);

  String get _ayahWithReference => '{${ayah.text}}\n[$ayahReference]';

  Future<void> copyAyah() => _sharing.copy(_ayahWithReference);
  Future<void> shareAyah(Rect? origin) =>
      _sharing.share(_ayahWithReference, origin: origin);

  Future<void> copySupplication() => _sharing.copy(supplication);
  Future<void> shareSupplication(Rect? origin) =>
      _sharing.share(supplication, origin: origin);

  Future<void> copyFridayReminder() => _sharing.copy(fridayReminder);
  Future<void> shareFridayReminder(Rect? origin) =>
      _sharing.share(fridayReminder, origin: origin);

  Future<void> copyDivineName() =>
      _sharing.copy('${divineName.name}: ${divineName.meaning}');
}
