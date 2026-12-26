import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/playback.dart';
import '../../domain/models/tafsir_book.dart';
import '../services/key_value_store.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// كتب التفسير والترجمة، وبيان أحكام التجويد في الآيات.
class TafsirRepository extends ChangeNotifier {
  TafsirRepository(
    QuranRepository quran,
    this._store, {
    NetworkStatus network = const NetworkStatus(),
  }) : _network = network {
    quran.whenReady(_attach);
  }

  static const _fontSizeKey = 'tafsirFontSize';
  static const minFontSize = 16.0;
  static const maxFontSize = 34.0;

  final KeyValueStore _store;
  final NetworkStatus _network;

  int? _downloading;

  ql.TafsirCtrl get _tafsir => ql.TafsirCtrl.instance;
  ql.TajweedAyaCtrl get _tajweed => ql.TajweedAyaCtrl.instance;

  void _attach() {
    _tafsir.addListenerId('tafsirs_menu_list', notifyListeners);
    _tafsir.progress.listen((_) => notifyListeners());
    _tajweed.addListenerId('tajweed_download', notifyListeners);
  }

  double get fontSize => _store.read<double>(_fontSizeKey) ?? 20;

  void setFontSize(double size) {
    _store.write(_fontSizeKey, size.clamp(minFontSize, maxFontSize).toDouble());
    notifyListeners();
  }

  List<TafsirBook> get books => [
        for (final (index, item) in _tafsir.tafsirAndTranslationsItems.indexed)
          TafsirBook(
            index: index,
            name: item.name,
            fullName: item.bookName,
            isTranslation: item.isTranslation,
            isStored: _tafsir.tafsirDownloadIndexList.contains(index) ||
                item.databaseName == 'saadi.json.gz' ||
                index == _tafsir.translationsStartIndex,
            isRemovable: _tafsir.getIsRemovableItem(index),
          ),
      ];

  TafsirBook get selected => books[_tafsir.radioValue.value];

  int? get downloadingBook => _downloading;

  double get downloadFraction => _tafsir.progress.value.clamp(0, 1);

  /// يختار الكتاب، وينزّله أولاً إن لم يكن على الجهاز.
  Future<MediaOutcome> select(TafsirBook book) async {
    if (_downloading != null) return MediaOutcome.failed;
    if (book.isStored) {
      await _tafsir.handleRadioValueChanged(book.index);
      notifyListeners();
      return MediaOutcome.done;
    }
    if (!_network.isOnline) return MediaOutcome.offline;
    _downloading = book.index;
    notifyListeners();
    // تعدّ المكتبة التنزيل الفاشل ناجحاً، فنعرف نجاحه من وصول نصه.
    _tafsir.tafseerList.clear();
    _tafsir.translationList.clear();
    _tafsir.downloadIndex.value = book.index;
    try {
      await _tafsir.tafsirAndTranslationDownload(book.index);
    } catch (error, stackTrace) {
      log('تعذّر تنزيل التفسير', error: error, stackTrace: stackTrace);
      _tafsir.onDownloading.value = false;
      _tafsir.isPreparingDownload.value = false;
    }
    final isLoaded = book.isTranslation
        ? _tafsir.translationList.isNotEmpty
        : _tafsir.tafseerList.isNotEmpty;
    if (!isLoaded) {
      await _tafsir.deleteTafsirOrTranslation(itemIndex: book.index);
    }
    _downloading = null;
    notifyListeners();
    return isLoaded ? MediaOutcome.done : MediaOutcome.failed;
  }

  Future<void> delete(TafsirBook book) async {
    await _tafsir.deleteTafsirOrTranslation(itemIndex: book.index);
    notifyListeners();
  }

  /// نص [ayah] في الكتاب المختار، أو null إن لم يفسّرها منفردة.
  ///
  /// الكتب مرقّمة بعدّ حفص، فتقابل المكتبة آية غيره بآيته أو آياته منه.
  Future<String?> textOf(Ayah ayah) async {
    final model = ql.QuranCtrl.instance.getAyahByUq(ayah.id);
    if (selected.isTranslation) {
      if (_tafsir.translationList.isEmpty) await _tafsir.fetchTranslate();
      final item = _tafsir.translationOf(
        model,
        (surah, number) => _tafsir.translationList
            .where((item) =>
                item.surahNumber == surah && item.ayahNumber == number)
            .firstOrNull,
      );
      if (item == null) return null;
      return [
        item.cleanText,
        for (final MapEntry(:key, :value) in item.footnotes.entries)
          '($key) $value',
      ].join('\n\n');
    }
    if (_tafsir.tafseerList.isEmpty) await _tafsir.fetchData(ayah.page);
    return _tafsir.tafsirOf(model, (hafsId) {
      final (:surah, :ayah) = ql.HafsNumbering.of(hafsId);
      return _tafsir.tafseerList
          .where((item) => item.surahNum == surah && item.ayahNum == ayah)
          .firstOrNull;
    }).tafsirText;
  }

  bool get hasTajweedNotes => _tajweed.isAvailable;

  /// نسبة التنزيل بين 0 و1، أو null إن لم يبدأ.
  double? get tajweedDownload => _tajweed.isDownloading.value
      ? (_tajweed.downloadProgress.value / 100).clamp(0, 1)
      : null;

  Future<MediaOutcome> downloadTajweedNotes() async {
    if (!_network.isOnline) return MediaOutcome.offline;
    try {
      await _tajweed.download();
      return MediaOutcome.done;
    } catch (error, stackTrace) {
      log('تعذّر تنزيل الأحكام', error: error, stackTrace: stackTrace);
      return MediaOutcome.failed;
    }
  }

  Future<String?> tajweedNoteOf(Ayah ayah) async {
    final info = await _tajweed.getAyahInfo(
      surahNumber: ayah.surah.number,
      ayahNumber: ayah.number,
    );
    return info?.content;
  }
}
