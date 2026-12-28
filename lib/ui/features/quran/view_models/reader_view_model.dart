import 'dart:ui' show Offset;

import 'package:get/get.dart';
import 'package:quran_library/quran.dart' show AyahModel;

import '../../../../data/repositories/auto_scroll_repository.dart';
import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/repositories/recitation_repository.dart';
import '../../../../data/repositories/tasmee_repository.dart';
import '../../../../data/services/sharing_service.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../domain/models/reading_ribbon.dart';
import '../../../../domain/models/riwayah.dart';
import '../../../../domain/models/surah.dart';
import '../../../../domain/models/surah_intro.dart';
import '../../../../utils/arabic_text.dart';

/// ما يظهر أسفل صفحة القراءة، ولا يظهر منه إلا واحد.
enum ReaderPanel { none, tasmee, autoScroll, player }

class ReaderViewModel extends GetxController {
  ReaderViewModel({
    required QuranRepository quran,
    required RecitationRepository recitation,
    required AutoScrollRepository autoScroll,
    required TasmeeRepository tasmee,
    required SharingService sharing,
  })  : _quran = quran,
        _recitation = recitation,
        _autoScroll = autoScroll,
        _tasmee = tasmee,
        _sharing = sharing;

  /// معرّف تحديث صفحة المصحف وحدها، فلا تُبنى مع كل ظهور للأدوات.
  static const pageId = 'page';

  final QuranRepository _quran;
  final RecitationRepository _recitation;
  final AutoScrollRepository _autoScroll;
  final TasmeeRepository _tasmee;
  final SharingService _sharing;

  late ReadingPosition _position = _quran.lastPosition;
  Ayah? _selected;
  Offset _pressedAt = Offset.zero;
  bool _wantsControls = true;
  bool _wasReady = false;

  bool get isReady => _quran.isReady;
  ReadingPosition get position => _position;
  Ayah? get selectedAyah => _selected;

  /// موضع الإصبع حين حُددت الآية، لتظهر قائمتها بجانبها.
  Offset get pressedAt => _pressedAt;
  Riwayah get riwayah => _quran.riwayah;
  bool get isTajweedColored => _quran.isTajweedColored;

  void setTajweedColored(bool value) => _quran.setTajweedColored(value);

  int get textSizeSteps => QuranRepository.textSizeSteps;
  int get textSizeStep => _quran.textSizeStep;

  /// الدرجة صفر هي صفحة المصحف كما طُبعت.
  String textSizeLabel(int step) => step == 0
      ? 'صفحة المصحف'
      : '${QuranRepository.textPercentAt(step).toArabic()}٪';

  void setTextSizeStep(int step) => _quran.setTextSizeStep(step);
  void saveTextSize() => _quran.saveTextSize();

  /// الشريط العلوي. يختفي أثناء تحديد آية أو تمرير تلقائي أو تسميع.
  bool get areControlsVisible =>
      _wantsControls &&
      _selected == null &&
      !_autoScroll.isActive &&
      !_tasmee.isOn;

  ReaderPanel get panel {
    if (_selected != null) return ReaderPanel.none;
    if (_tasmee.isOn) return ReaderPanel.tasmee;
    if (_autoScroll.isActive) {
      return _autoScroll.isPaused ? ReaderPanel.autoScroll : ReaderPanel.none;
    }
    return _wantsControls && isReady ? ReaderPanel.player : ReaderPanel.none;
  }

  /// هل يُغلق زر الرجوع الصفحة، أم يُنهي ما فيها أولاً؟
  bool get canLeave =>
      _selected == null && !_autoScroll.isActive && !_tasmee.isOn;

  Set<ReadingRibbon> get ribbons => switch (_selected) {
        final ayah? => _quran.ribbonsOf(ayah),
        null => const {},
      };

  @override
  void onInit() {
    super.onInit();
    _wasReady = isReady;
    _quran.addListener(_onQuranChanged);
    _autoScroll.addListener(update);
    _tasmee.addListener(update);
  }

  @override
  void onClose() {
    _quran.removeListener(_onQuranChanged);
    _autoScroll.removeListener(update);
    _tasmee.removeListener(update);
    if (_autoScroll.isActive) _autoScroll.close();
    if (_tasmee.isOn) _tasmee.exit();
    super.onClose();
  }

  void _onQuranChanged() {
    if (_wasReady != isReady) {
      _wasReady = isReady;
      update([pageId]);
    }
    update();
  }

  void pageChanged(int pageIndex) {
    _position = _quran.positionAt(pageIndex + 1);
    _selected = null;
    // قلّب الصفحة ليقرأ، إلا إن كانت التلاوة هي التي قلّبتها.
    if (!_recitation.isPlaying) _wantsControls = false;
    _quran.markRead(_position.page);
  }

  void openSurah(Surah surah) => openPage(surah.startPage);

  void openPage(int page) {
    clearSelection();
    _position = _quran.positionAt(page);
    _quran.goTo(page);
  }

  /// ما ينطقه قارئ الشاشة عن الصفحة، أو null إن كفته حروفها.
  ///
  /// حروف خطوط غير حفص رموز خاصة لا يعرفها النظام. وصفحة كلها منها تُفرغ شجرة
  /// الوصول في iOS عند فتح أي ورقة فوقها.
  String? get spokenPage => riwayah.isHafs
      ? null
      : [
          'سورة ${_position.surah.name}، صفحة ${_position.page.toArabic()}',
          for (final ayah in _quran.ayahsOfPage(_position.page))
            '${ayah.text} ${ayah.number.toArabic()}',
        ].join('\n');

  void turnPage(int by) {
    final page = _position.page + by;
    if (page >= 1 && page <= QuranRepository.pageCount) openPage(page);
  }

  void openAyah(Ayah ayah) {
    clearSelection();
    _position = _quran.positionAt(ayah.page);
    _quran.showAyah(ayah);
  }

  ({Surah surah, SurahIntro intro})? introOf(int surahNumber) {
    final surah = _quran.surahs[surahNumber - 1];
    final intro = _quran.introOf(surah);
    return intro == null ? null : (surah: surah, intro: intro);
  }

  // تتولى المكتبة تظليل الآية بعد هذا النداء.
  void ayahPressed(AyahModel ayah, Offset at) {
    _pressedAt = at;
    _selected = _quran.ayahOf(ayah);
    update();
  }

  void clearSelection() {
    if (_selected == null) return;
    _selected = null;
    _quran.clearSelection();
    update();
  }

  void pagePressed() {
    if (_selected != null) return clearSelection();
    _wantsControls = !_wantsControls;
    update();
  }

  /// ينهي الحالة المفتوحة: التحديد، ثم التسميع، ثم التمرير.
  void leaveMode() {
    if (_selected != null) {
      clearSelection();
    } else if (_tasmee.isOn) {
      _tasmee.exit();
    } else if (_autoScroll.isActive) {
      _autoScroll.close();
    }
  }

  Future<MediaOutcome> listen({required bool single}) async {
    final ayah = _selected;
    if (ayah == null) return MediaOutcome.failed;
    clearSelection();
    _wantsControls = true;
    update();
    return _recitation.play(ayah.id, single: single);
  }

  Future<void> startAutoScroll() async {
    clearSelection();
    _wantsControls = false;
    _autoScroll.start(_position.page);
  }

  Future<void> startTasmee() async {
    clearSelection();
    _wantsControls = false;
    if (_recitation.isOpen) await _recitation.close();
    await _tasmee.enter();
  }

  void toggleRibbon(ReadingRibbon ribbon) {
    if (_selected case final ayah?) _quran.toggleRibbon(ayah, ribbon);
  }

  Future<void> copySelected() async {
    if (_selected case final ayah?) {
      await _sharing.copy('{${ayah.text}}\n[${ayah.title}]');
    }
  }
}
