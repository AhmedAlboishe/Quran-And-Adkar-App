import 'package:get/get.dart';

import '../../../../data/repositories/recitation_repository.dart';
import '../../../../data/repositories/tasmee_repository.dart';
import '../../../../data/repositories/word_info_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/tasmee.dart';

class TasmeeViewModel extends GetxController {
  TasmeeViewModel({
    required TasmeeRepository tasmee,
    required RecitationRepository recitation,
    required WordInfoRepository words,
  })  : _tasmee = tasmee,
        _recitation = recitation,
        _words = words;

  final TasmeeRepository _tasmee;
  final RecitationRepository _recitation;
  final WordInfoRepository _words;

  int _ayahIndex = 0;
  TasmeeReport? _seenReport;

  @override
  void onInit() {
    super.onInit();
    _tasmee.addListener(_onChanged);
    _recitation.addListener(update);
  }

  @override
  void onClose() {
    _tasmee.removeListener(_onChanged);
    _recitation.removeListener(update);
    super.onClose();
  }

  void _onChanged() {
    if (!_tasmee.isOn) _ayahIndex = 0;
    update();
  }

  TasmeePhase get phase => _tasmee.phase;
  bool get isAwaitingVoice => _tasmee.isAwaitingVoice;
  int get readWords => _tasmee.readWords;
  int get totalWords => _tasmee.totalWords;
  TasmeeStyleMode get mode => _tasmee.mode;
  TasmeeRigor get rigor => _tasmee.rigor;
  bool get areWordsShown => _tasmee.areWordsShown;
  bool get keepsGoing => _tasmee.keepsGoing;
  bool get isModelReady => _tasmee.isModelReady;
  bool get isDownloadingModel => _tasmee.isDownloadingModel;
  double get modelFraction => _tasmee.modelFraction;
  String? get problem => _tasmee.problem;
  TasmeeReport? get report => _tasmee.report;
  WordCorrection? get correction => _tasmee.correction;
  bool get isHearingWord => _tasmee.isHearingWord;
  bool? get isWordRight => _tasmee.isWordRight;

  /// تقرير لم يُعرض بعد. يُعيده مرة واحدة.
  TasmeeReport? takeNewReport() {
    final report = this.report;
    final isNew = report != null && _seenReport == null;
    _seenReport = report;
    return isNew ? report : null;
  }

  List<Ayah> get _ayahs => _tasmee.ayahs;

  /// الآية المطلوبة في وضع المعلّم.
  Ayah? get lessonAyah {
    final ayahs = _ayahs;
    return ayahs.isEmpty ? null : ayahs[_ayahIndex.clamp(0, ayahs.length - 1)];
  }

  bool get hasNextAyah => _ayahIndex < _ayahs.length - 1;
  bool get hasPreviousAyah => _ayahIndex > 0;

  void stepAyah(int by) {
    _ayahIndex = (_ayahIndex + by).clamp(0, _ayahs.length - 1);
    update();
  }

  bool get isReciterPlaying => _recitation.isPlaying;

  Future<MediaOutcome> toggleReciter() async {
    if (isReciterPlaying) {
      await _recitation.close();
      return MediaOutcome.done;
    }
    final ayah = lessonAyah;
    if (ayah == null) return MediaOutcome.failed;
    return _recitation.play(ayah.id, single: true);
  }

  /// يبدأ الاستماع إلى القارئ أو ينهيه.
  Future<void> toggle() async {
    if (phase == TasmeePhase.listening) return _tasmee.stop();
    if (_recitation.isOpen) await _recitation.close();
    if (mode == TasmeeStyleMode.teacher) {
      await _tasmee.startAyah(_ayahIndex);
    } else {
      await _tasmee.start();
    }
  }

  Future<MediaOutcome> downloadModel() async {
    if (!_tasmee.isOnline) return MediaOutcome.offline;
    return await _tasmee.downloadModel()
        ? MediaOutcome.done
        : MediaOutcome.failed;
  }

  Future<void> restart() => _tasmee.restart();
  void toggleWords() => _tasmee.toggleWords();
  void exit() => _tasmee.exit();
  Future<void> setMode(TasmeeStyleMode mode) => _tasmee.setMode(mode);
  void setRigor(TasmeeRigor rigor) => _tasmee.setRigor(rigor);
  void setKeepsGoing(bool value) => _tasmee.setKeepsGoing(value);
  Future<void> retryWord() => _tasmee.retryWord();

  /// يُسمعه النطق الصحيح للكلمة التي أخطأ فيها.
  Future<MediaOutcome> pronounceWord() async {
    final correction = this.correction;
    if (correction == null) return MediaOutcome.failed;
    return _words.pronounce(correction.ayah, correction.number);
  }

  Future<void> closeCorrection({required bool isRight}) =>
      _tasmee.closeCorrection(isRight: isRight);
}
