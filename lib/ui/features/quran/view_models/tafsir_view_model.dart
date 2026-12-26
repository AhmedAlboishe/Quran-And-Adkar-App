import 'package:get/get.dart';

import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/repositories/tafsir_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/tafsir_book.dart';

enum TafsirTab {
  tafsir('التفسير'),
  tajweed('أحكام التجويد');

  const TafsirTab(this.label);

  final String label;
}

class TafsirViewModel extends GetxController {
  TafsirViewModel({
    required QuranRepository quran,
    required TafsirRepository tafsir,
    required Ayah ayah,
  })  : _quran = quran,
        _tafsir = tafsir,
        _ayah = ayah;

  final QuranRepository _quran;
  final TafsirRepository _tafsir;

  Ayah _ayah;
  TafsirTab _tab = TafsirTab.tafsir;
  String? _text;
  bool _isLoading = true;
  int _request = 0;

  Ayah get ayah => _ayah;
  TafsirTab get tab => _tab;

  /// أحكام التجويد مكتوبة على رواية حفص.
  List<TafsirTab> get tabs =>
      _quran.riwayah.isHafs ? TafsirTab.values : const [TafsirTab.tafsir];
  bool get isLoading => _isLoading;

  /// نص التبويب المفتوح، أو null إن خلا المصدر من بيان لهذه الآية.
  String? get text => _text;

  double get fontSize => _tafsir.fontSize;
  TafsirBook get book => _tafsir.selected;
  List<TafsirBook> get books => _tafsir.books;
  int? get downloadingBook => _tafsir.downloadingBook;
  double get downloadFraction => _tafsir.downloadFraction;
  bool get hasTajweedNotes => _tafsir.hasTajweedNotes;
  double? get tajweedDownload => _tafsir.tajweedDownload;

  bool get hasNext => _ayah.id < _quran.ayahCount;
  bool get hasPrevious => _ayah.id > 1;

  @override
  void onInit() {
    super.onInit();
    _tafsir.addListener(update);
    _load();
  }

  @override
  void onClose() {
    _tafsir.removeListener(update);
    super.onClose();
  }

  Future<void> _load() async {
    final request = ++_request;
    _isLoading = true;
    update();
    final text = switch (_tab) {
      TafsirTab.tafsir => await _tafsir.textOf(_ayah),
      TafsirTab.tajweed =>
        hasTajweedNotes ? await _tafsir.tajweedNoteOf(_ayah) : null,
    };
    // فتح القارئ آية أخرى أثناء التحميل.
    if (request != _request || isClosed) return;
    _text = text == null || text.trim().isEmpty ? null : text;
    _isLoading = false;
    update();
  }

  void openTab(TafsirTab tab) {
    if (_tab == tab) return;
    _tab = tab;
    _load();
  }

  void step(int by) {
    _ayah = _quran.ayahById(_ayah.id + by);
    _load();
  }

  void resize(double by) => _tafsir.setFontSize(fontSize + by);

  bool get canGrow => fontSize < TafsirRepository.maxFontSize;
  bool get canShrink => fontSize > TafsirRepository.minFontSize;

  Future<MediaOutcome> selectBook(TafsirBook book) async {
    final outcome = await _tafsir.select(book);
    await _load();
    return outcome;
  }

  Future<void> deleteBook(TafsirBook book) async {
    await _tafsir.delete(book);
    await _load();
  }

  Future<MediaOutcome> downloadTajweedNotes() async {
    final outcome = await _tafsir.downloadTajweedNotes();
    await _load();
    return outcome;
  }
}
