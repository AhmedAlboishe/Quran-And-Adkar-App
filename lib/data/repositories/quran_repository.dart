import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:quran_library/quran.dart' as ql;

import '../../domain/models/reading_position.dart';
import '../../domain/models/reading_ribbon.dart';
import '../../domain/models/surah.dart';
import '../content/mushaf_index.dart' as index;
import '../services/key_value_store.dart';

/// يغلّف quran_library: موضع القراءة ونص الصفحات والعلامات.
class QuranRepository extends ChangeNotifier {
  QuranRepository(this._store);

  static const pageCount = 604;

  /// المفتاح الذي تحفظ فيه quran_library آخر صفحة.
  static const _lastPageKey = 'last_page';

  final KeyValueStore _store;

  bool _isReady = false;

  /// هل اكتمل تحميل نص المصحف؟ الفهرس متاح قبله.
  bool get isReady => _isReady;

  List<Surah> get surahs => index.surahs;

  ql.QuranCtrl get _controller => ql.QuranLibrary.quranCtrl;

  Future<void> initialize() async {
    try {
      await ql.QuranLibrary.init();
      _isReady = true;
      notifyListeners();
    } catch (error, stackTrace) {
      log('تعذّر تحميل المصحف', error: error, stackTrace: stackTrace);
    }
  }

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

  /// أول [count] كلمة من الصفحة، أو نص فارغ قبل اكتمال التحميل.
  String openingWords(int page, {int count = 8}) {
    if (!_isReady) return '';
    return _controller
        .getPageAyahsByIndex(page - 1)
        .expand((ayah) => ayah.text.trim().split(RegExp(r'\s+')))
        .take(count)
        .join(' ');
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

  /// يُظهر أدوات المكتبة (الصوت والبحث والعلامات) أو يخفيها.
  void toggleControls() => _controller.showControlToggle();

  void clearSelection() => _controller.clearSelection();

  Set<ReadingRibbon> ribbonsOf(ql.AyahModel ayah) => {
        for (final ribbon in ReadingRibbon.values)
          if (_bookmarks(ayah, ribbon).isNotEmpty) ribbon,
      };

  void toggleRibbon(ql.AyahModel ayah, ReadingRibbon ribbon) {
    final bookmarks = ql.BookmarksCtrl.instance;
    final existing = _bookmarks(ayah, ribbon);
    if (existing.isEmpty) {
      bookmarks.saveBookmark(
        surahName: _controller.getSurahDataByAyah(ayah).arabicName,
        ayahId: ayah.ayahUQNumber,
        ayahNumber: ayah.ayahNumber,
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
    ql.AyahModel ayah,
    ReadingRibbon ribbon,
  ) =>
      (ql.BookmarksCtrl.instance.bookmarks[ribbon.storageCode] ?? const [])
          .where((bookmark) => bookmark.ayahId == ayah.ayahUQNumber)
          .toList();
}
