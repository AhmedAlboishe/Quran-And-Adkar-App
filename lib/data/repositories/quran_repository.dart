import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:get/get.dart' show ever;
import 'package:quran_library/quran.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_mark.dart';
import '../../domain/models/ayah_quote.dart';
import '../../domain/models/reading_position.dart';
import '../../domain/models/reading_ribbon.dart';
import '../../domain/models/riwayah.dart';
import '../../domain/models/surah.dart';
import '../../domain/models/surah_intro.dart';
import '../../utils/annotated_text.dart';
import '../content/mushaf_index.dart' as index;
import '../services/key_value_store.dart';

/// الرواية بين نموذجنا ونموذج المكتبة.
extension RiwayahInLibrary on Riwayah {
  ql.QuranRecitation get inLibrary => switch (this) {
        Riwayah.hafs => ql.QuranRecitation.hafsMushafTajweed,
        Riwayah.shubah => ql.QuranRecitation.shubah,
        Riwayah.warsh => ql.QuranRecitation.warsh,
        Riwayah.qalun => ql.QuranRecitation.qalun,
        Riwayah.douri => ql.QuranRecitation.douri,
      };

  /// لكل رواية قراؤها، وبهذا المفتاح تحفظ المكتبة قارئ كل منها.
  String storageKey(String key) => isHafs ? key : '${key}_${inLibrary.name}';
}

extension RiwayahOfLibrary on ql.QuranRecitation {
  Riwayah get riwayah =>
      Riwayah.values.firstWhere((riwayah) => riwayah.inLibrary == this);
}

/// يغلّف quran_library: موضع القراءة ونص الصفحات والعلامات.
class QuranRepository extends ChangeNotifier {
  QuranRepository(this._store);

  static const pageCount = 604;

  /// المفتاح الذي تحفظ فيه quran_library آخر صفحة.
  static const _lastPageKey = 'last_page';

  /// والمفتاح الذي تحفظ فيه الرواية المختارة.
  static const _riwayahKey = 'fontsSelected2';

  final KeyValueStore _store;

  final _whenReady = <VoidCallback>[];

  bool _isReady = false;
  List<Surah> _surahs = index.surahs;
  List<int> _juzStartPages = index.juzStartPages;

  /// هل اكتمل تحميل نص المصحف؟ الفهرس متاح قبله.
  bool get isReady => _isReady;

  /// السور بعدد آياتها في الرواية المعروضة.
  List<Surah> get surahs => _surahs;

  /// الرواية المعروضة. تُقرأ من التخزين قبل اكتمال التحميل.
  Riwayah get riwayah => (_isReady
          ? _controller.currentRecitation
          : ql.QuranRecitation.fromIndex(_store.read<int>(_riwayahKey) ?? 0))
      .riwayah;

  /// عدد آيات المصحف في الرواية المعروضة.
  int get ayahCount =>
      _surahs.fold(0, (total, surah) => total + surah.ayahCount);

  ql.QuranCtrl get _controller => ql.QuranLibrary.quranCtrl;

  Future<void> initialize() async {
    try {
      await ql.QuranLibrary.init(
        appIconPathForPlayAudioInBackground: 'assets/launcher/icon.png',
      );
      _isReady = true;
      _followRiwayah();
      // تتبدّل الرواية قبل أن تكمل المكتبة ضبط الصفحة والعلامات عليها.
      ever(_controller.state.fontsSelected, (_) {
        Future.microtask(() {
          _followRiwayah();
          notifyListeners();
        });
      });
      for (final callback in _whenReady) {
        callback();
      }
      _whenReady.clear();
      notifyListeners();
    } catch (error, stackTrace) {
      log('تعذّر تحميل المصحف', error: error, stackTrace: stackTrace);
    }
  }

  /// يختلف بين الروايات عدّ الآيات، وموضع الجزء الحادي عشر عند الدوري.
  void _followRiwayah() {
    if (riwayah.isHafs) {
      _surahs = index.surahs;
      _juzStartPages = index.juzStartPages;
      return;
    }
    final loaded = _controller.surahs;
    _surahs = [
      for (final surah in index.surahs)
        surah.withAyahCount(loaded[surah.number - 1].ayahs.length),
    ];
    final starts = <int, int>{};
    for (final ayah in loaded.expand((surah) => surah.ayahs)) {
      starts.putIfAbsent(ayah.juz, () => ayah.page);
    }
    _juzStartPages = starts.values.toList();
  }

  /// متحكّمات quran_library لا تُستدعى قبل اكتمال تهيئتها، فتنتظرها
  /// بقية المستودعات من هنا.
  void whenReady(VoidCallback callback) =>
      _isReady ? callback() : _whenReady.add(callback);

  /// يُقرأ من التخزين مباشرة ليظهر قبل اكتمال تحميل المصحف.
  int get lastPage => (_store.read<int>(_lastPageKey) ?? 1).clamp(1, pageCount);

  ReadingPosition get lastPosition => positionAt(lastPage);

  ReadingPosition positionAt(int page) => ReadingPosition(
        page: page,
        surah: surahs.lastWhere(
          (s) => s.startPage < page || (s.startPage == page && s.opensPage),
        ),
        juz: _juzStartPages.lastIndexWhere((start) => start <= page) + 1,
      );

  /// مواضع بدايات الأجزاء الثلاثين.
  List<ReadingPosition> get juzStarts =>
      _juzStartPages.map(positionAt).toList();

  /// أول [count] كلمة من الصفحة، أو نص فارغ قبل اكتمال التحميل.
  ///
  /// لا ترسم خطوط التطبيق ضبط غير حفص، فتُعرض مكانها [openingAyah].
  String openingWords(int page, {int count = 8}) {
    if (!_isReady || !riwayah.isHafs) return '';
    return _controller
        .getPageAyahsByIndex(page - 1)
        .expand((ayah) => ayah.text.trim().split(RegExp(r'\s+')))
        .take(count)
        .join(' ');
  }

  /// أول آية تبدأ في الصفحة، في غير رواية حفص.
  Ayah? openingAyah(int page) =>
      riwayah.isHafs ? null : ayahsOfPage(page).firstOrNull;

  /// الآيات نفسها بترقيم الرواية المعروضة. قد تجمع الآية فيها آيتين من حفص،
  /// أو تكون جزءاً من آية.
  AyahQuote quoteInRiwayah(AyahQuote quote) {
    if (!_isReady || riwayah.isHafs) return quote;
    final first = ql.HafsNumbering.uqOf(quote.surahNumber, quote.ayahNumber);
    final last = ql.HafsNumbering.uqOf(quote.surahNumber, quote.lastAyahNumber);
    final ayahs = _controller.surahs[quote.surahNumber - 1].ayahs
        .where((ayah) => ayah.hafsLastUQ >= first && ayah.hafsFirstUQ <= last)
        .toList();
    if (ayahs.isEmpty) return quote;
    return AyahQuote(
      surahNumber: quote.surahNumber,
      ayahNumber: ayahs.first.ayahNumber,
      lastAyahNumber: ayahs.last.ayahNumber,
      text: ayahs.map((ayah) => ayah.text).join(' '),
    );
  }

  /// يحمّل خط صفحة الآية وتخطيطها. من دونهما تُرسم الآية مربعات فارغة.
  Future<void> prepareAyah(int surahNumber, int ayahNumber) async {
    final page = _controller.getPageNumberByAyahAndSurahNumber(
      ayahNumber,
      surahNumber,
    );
    await Future.wait([
      _controller.prewarmQpcV4Pages(page - 1),
      ql.QuranFontsService.ensurePagesLoaded(page, radius: 0),
    ]);
  }

  /// يضبط الصفحة التي سيفتح عليها المصحف ويحفظها.
  void goTo(int page) {
    _controller.jumpToPage(page - 1);
    markRead(page);
  }

  void markRead(int page) {
    if (lastPage != page) _controller.saveLastPage(page);
    notifyListeners();
  }

  void clearSelection() => _controller.clearSelection();

  Ayah ayahOf(ql.AyahModel ayah) {
    final number = ayah.surahNumber ??
        _controller.getSurahDataByAyahUQ(ayah.ayahUQNumber).surahNumber;
    return Ayah(
      id: ayah.ayahUQNumber,
      surah: surahs[number - 1],
      number: ayah.ayahNumber,
      page: ayah.page,
      text: ayah.text,
      riwayah: riwayah,
    );
  }

  /// الآية بترتيبها في المصحف كله.
  Ayah ayahById(int id) => ayahOf(_controller.getAyahByUq(id));

  List<Ayah> ayahsOfPage(int page) => _isReady
      ? _controller.getPageAyahsByIndex(page - 1).map(ayahOf).toList()
      : const [];

  /// بحث في نص الآيات دون اعتبار التشكيل.
  List<Ayah> searchAyahs(String query) => !_isReady || query.trim().isEmpty
      ? const []
      : _controller.search(query.trim()).map(ayahOf).toList();

  /// يفتح صفحة الآية ويظللها قليلاً ليلمحها القارئ.
  Future<void> showAyah(Ayah ayah) async {
    goTo(ayah.page);
    _controller.toggleAyahSelection(ayah.id, forceAddition: true);
    await Future<void>.delayed(const Duration(seconds: 3));
    final selected = _controller.selectedAyahsByUnequeNumber;
    if (selected.length == 1 && selected.first == ayah.id) clearSelection();
  }

  SurahIntro? introOf(Surah surah) {
    final all = _controller.surahsList;
    if (all.length < surah.number) return null;
    final data = all[surah.number - 1];
    return SurahIntro(
      names: tidyIntro(data.surahNames),
      namesSource: tidySource(data.surahNamesFromBook),
      about: tidyIntro(data.surahInfo),
      aboutSource: tidySource(data.surahInfoFromBook),
    );
  }

  /// اختيار المستخدم، ولا أثر له في غير رواية حفص.
  bool get isTajweedColored => _isReady && ql.QuranLibrary().isTajweedEnabled;

  void setTajweedColored(bool value) {
    ql.QuranLibrary().setTajweedEnabled(value);
    notifyListeners();
  }

  /// درجات حجم الخط بعد صفحة المصحف.
  static final textSizeSteps = _textStepAt(ql.QuranCtrl.maxTextScale);

  /// ما تزيده كل درجة على حجم الخط.
  static const _textScaleStep = .1;

  static int _textStepAt(double scale) =>
      ((scale - ql.QuranCtrl.pageTextScaleLimit) / _textScaleStep).round();

  static double _textScaleAt(int step) =>
      step == 0 ? 1 : ql.QuranCtrl.pageTextScaleLimit + step * _textScaleStep;

  /// درجة حجم الخط، يغيّرها أيضاً التكبير بإصبعين.
  ///
  /// أسطر المصحف ثابتة فلا يكبر خطها وحده: الدرجة صفر صفحته كما طُبعت، وما
  /// بعدها نص متصل يُقرأ بالتمرير.
  int get textSizeStep {
    final scale = _isReady ? _controller.state.scaleFactor.value : 1.0;
    return scale <= ql.QuranCtrl.pageTextScaleLimit
        ? 0
        : _textStepAt(scale).clamp(1, textSizeSteps);
  }

  /// حجم الخط عند الدرجة إلى حجمه في صفحة المصحف، بالمئة.
  static int textPercentAt(int step) => (_textScaleAt(step) * 100).round();

  void setTextSizeStep(int step) {
    if (!_isReady || step == textSizeStep) return;
    _controller.setTextScale(_textScaleAt(step));
    notifyListeners();
  }

  /// يحفظ الحجم للجلسات القادمة بعد انتهاء السحب.
  void saveTextSize() {
    if (_isReady) _controller.saveTextScale();
  }

  /// علامات المستخدم كلها، الأحدث أولاً.
  List<AyahMark> get marks => !_isReady
      ? const []
      : [
          for (final ribbon in ReadingRibbon.values)
            for (final bookmark
                in ql.BookmarksCtrl.instance.bookmarks[ribbon.storageCode] ??
                    const <ql.BookmarkModel>[])
              AyahMark(
                id: bookmark.id,
                ribbon: ribbon,
                ayah: ayahById(bookmark.ayahId),
              ),
        ]
    ..sort((a, b) => b.id.compareTo(a.id));

  void removeMark(AyahMark mark) {
    ql.BookmarksCtrl.instance.removeBookmark(mark.id);
    notifyListeners();
  }

  Set<ReadingRibbon> ribbonsOf(Ayah ayah) => {
        for (final ribbon in ReadingRibbon.values)
          if (_bookmarks(ayah, ribbon).isNotEmpty) ribbon,
      };

  void toggleRibbon(Ayah ayah, ReadingRibbon ribbon) {
    final bookmarks = ql.BookmarksCtrl.instance;
    final existing = _bookmarks(ayah, ribbon);
    if (existing.isEmpty) {
      bookmarks.saveBookmark(
        surahName: _controller.getSurahDataByAyahUQ(ayah.id).arabicName,
        ayahId: ayah.id,
        ayahNumber: ayah.number,
        page: ayah.page,
        colorCode: ribbon.storageCode,
      );
    } else {
      for (final bookmark in existing) {
        bookmarks.removeBookmark(bookmark.id);
      }
    }
    notifyListeners();
  }

  List<ql.BookmarkModel> _bookmarks(
    Ayah ayah,
    ReadingRibbon ribbon,
  ) =>
      (ql.BookmarksCtrl.instance.bookmarks[ribbon.storageCode] ?? const [])
          .where((bookmark) => bookmark.ayahId == ayah.id)
          .toList();
}
