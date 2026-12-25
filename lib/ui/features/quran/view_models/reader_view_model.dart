import 'package:get/get.dart';
import 'package:quran_library/quran.dart' show AyahModel;

import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/services/sharing_service.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../domain/models/reading_ribbon.dart';
import '../../../../domain/models/surah.dart';
import '../../../../utils/arabic_text.dart';

class ReaderViewModel extends GetxController {
  ReaderViewModel({
    required QuranRepository quran,
    required SharingService sharing,
  })  : _quran = quran,
        _sharing = sharing;

  final QuranRepository _quran;
  final SharingService _sharing;

  late ReadingPosition _position = _quran.lastPosition;
  AyahModel? _selected;

  bool get isReady => _quran.isReady;
  List<Surah> get surahs => _quran.surahs;
  ReadingPosition get position => _position;
  AyahModel? get selectedAyah => _selected;

  /// «الكهف، الآية ٢٤»
  String get selectedTitle => switch (_selected) {
        final ayah? => '${_surahOf(ayah).name}، '
            'الآية ${ayah.ayahNumber.toArabic()}',
        null => '',
      };

  Set<ReadingRibbon> get ribbons => switch (_selected) {
        final ayah? => _quran.ribbonsOf(ayah),
        null => const {},
      };

  Surah _surahOf(AyahModel ayah) {
    final number = ayah.surahNumber;
    return number == null ? _position.surah : surahs[number - 1];
  }

  @override
  void onInit() {
    super.onInit();
    _quran.addListener(update);
  }

  @override
  void onClose() {
    _quran.removeListener(update);
    super.onClose();
  }

  void pageChanged(int pageIndex) {
    _position = _quran.positionAt(pageIndex + 1);
    _selected = null;
    _quran.markRead(_position.page);
  }

  void jumpTo(Surah surah) {
    clearSelection();
    _position = _quran.positionAt(surah.startPage);
    _quran.goTo(surah.startPage);
  }

  // تتولى المكتبة تظليل الآية بعد هذا النداء.
  void select(AyahModel ayah) {
    _selected = ayah;
    update();
  }

  void clearSelection() {
    if (_selected == null) return;
    _selected = null;
    _quran.clearSelection();
    update();
  }

  void pagePressed() =>
      _selected == null ? _quran.toggleControls() : clearSelection();

  void toggleRibbon(ReadingRibbon ribbon) {
    if (_selected case final ayah?) _quran.toggleRibbon(ayah, ribbon);
  }

  Future<void> copySelected() async {
    if (_selected case final ayah?) {
      await _sharing.copy('{${ayah.text}}\n[$selectedTitle]');
    }
  }
}
