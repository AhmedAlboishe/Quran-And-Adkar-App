import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:quran_library/quran.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/ayah_mark.dart';
import '../../domain/models/reading_position.dart';
import '../../domain/models/reading_ribbon.dart';
import '../../domain/models/surah.dart';
import '../../domain/models/surah_intro.dart';
import '../../utils/annotated_text.dart';
import '../content/mushaf_index.dart' as index;
import '../services/key_value_store.dart';

/// يغلّف quran_library: موضع القراءة ونص الصفحات والعلامات.
class QuranRepository extends ChangeNotifier {
  QuranRepository(this._store);

  static const pageCount = 604;

  /// المفتاح الذي تحفظ فيه quran_library آخر صفحة.
  static const _lastPageKey = 'last_page';

  final KeyValueStore _store;

  final _whenReady = <VoidCallback>[];

  bool _isReady = false;

  /// هل اكتمل تحميل نص المصحف؟ الفهرس متاح قبله.
  bool get isReady => _isReady;

  List<Surah> get surahs => index.surahs;

  ql.QuranCtrl get _controller => ql.QuranLibrary.quranCtrl;

  Future<void> initialize() async {
    try {
      await ql.QuranLibrary.init();
      _isReady = true;
      for (final callback in _whenReady) {
        callback();
      }
      _whenReady.clear();
      notifyListeners();
    } catch (error, stackTrace) {
      log('تعذّر تحميل المصحف', error: error, stackTrace: stackTrace);
    }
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
        surah: index.surahs.lastWhere(
          (s) => s.startPage < page || (s.startPage == page && s.opensPage),
        ),
        juz: index.juzStartPages.lastIndexWhere((start) => start <= page) + 1,
      );

  /// مواضع بدايات الأجزاء الثلاثين.
  List<ReadingPosition> get juzStarts =>
      index.juzStartPages.map(positionAt).toList();

  /// أول [count] كلمة من الصفحة، أو نص فارغ قبل اكتمال التحميل.
  String openingWords(int page, {int count = 8}) {
    if (!_isReady) return '';
    return _controller
        .getPageAyahsByIndex(page - 1)
        .expand((ayah) => ayah.text.trim().split(RegExp(r'\s+')))
        .take(count)
        .join(' ');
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

  bool get isTajweedColored => _isReady && ql.QuranLibrary().isTajweedEnabled;

  void setTajweedColored(bool value) {
    ql.QuranLibrary().setTajweedEnabled(value);
    notifyListeners();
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
