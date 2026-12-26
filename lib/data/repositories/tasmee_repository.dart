import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/tasmee.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// تسميع صفحة من المصحف: يستمع محرّك quran_library على الجهاز ويصحّح.
class TasmeeRepository extends ChangeNotifier {
  TasmeeRepository(this._quran, {NetworkStatus network = const NetworkStatus()})
      : _network = network {
    _quran.whenReady(_attach);
  }

  /// حجم نموذج التعرّف الذي يُنزَّل مرة واحدة.
  static const modelMegabytes = 73;

  final QuranRepository _quran;
  final NetworkStatus _network;
  bool _isAttached = false;

  ql.TasmeeCtrl get _tasmee => ql.TasmeeCtrl.instance;
  ql.TasmeeState get _state => _tasmee.state;

  void _attach() {
    _isAttached = true;
    _tasmee.addListenerId(ql.TasmeeUpdateIds.control, notifyListeners);
    everAll(
      [
        _state.isTasmeeMode,
        _state.sessionState,
        _state.completedWords,
        _state.totalWords,
        _state.activeWordCorrection,
        _state.wordRetryOutcome,
        _state.isWordRetryListening,
        _state.isAwaitingStart,
        _state.isModelReady,
      ],
      (_) => notifyListeners(),
    );
  }

  bool get isOn => _isAttached && _state.isTasmeeMode.value;

  TasmeePhase get phase {
    if (_state.isPreparingEngine.value) return TasmeePhase.preparing;
    return switch (_state.sessionState.value) {
      ql.RecitationState.connecting => TasmeePhase.preparing,
      ql.RecitationState.recording => TasmeePhase.listening,
      ql.RecitationState.paused => TasmeePhase.paused,
      ql.RecitationState.processing => TasmeePhase.reviewing,
      ql.RecitationState.idle ||
      ql.RecitationState.error ||
      ql.RecitationState.finished =>
        TasmeePhase.idle,
    };
  }

  /// بدأ الاستماع ولم تُسمع أول كلمة بعد.
  bool get isAwaitingVoice => _state.isAwaitingStart.value;

  int get readWords => _state.completedWords.value;
  int get totalWords => _state.totalWords.value;

  Future<void> enter() => _tasmee.enterTasmeeMode();
  void exit() => _tasmee.exitTasmeeMode();
  Future<void> start() => _tasmee.startRecording();
  Future<void> stop() => _tasmee.stopRecording();
  Future<void> restart() => _tasmee.retryTasmee();

  bool get areWordsShown => _state.showAllWords.value;
  void toggleWords() => _tasmee.toggleShowAllWords();

  TasmeeStyleMode get mode => TasmeeStyleMode.values[_state.mode.value.index];

  Future<void> setMode(TasmeeStyleMode mode) =>
      _tasmee.setMode(ql.TasmeeMode.values[mode.index]);

  TasmeeRigor get rigor =>
      TasmeeRigor.values.byName(_state.strictness.value.name);

  void setRigor(TasmeeRigor rigor) {
    _state.strictness.value = ql.TasmeeStrictness.values.byName(rigor.name);
    notifyListeners();
  }

  /// في وضع التصحيح: يلوّن الخطأ ويمضي دون توقف.
  bool get keepsGoing => _state.nonBlockingCorrector.value;

  void setKeepsGoing(bool value) {
    _state.nonBlockingCorrector.value = value;
    notifyListeners();
  }

  bool get isOnline => _network.isOnline;
  bool get isModelReady => _state.isModelReady.value;
  bool get isDownloadingModel => _state.isDownloadingModel.value;
  double get modelFraction => _state.modelDownloadProgress.value.clamp(0, 1);
  Future<bool> downloadModel() => _tasmee.downloadModelIfNeeded();

  /// آيات الصفحة، وتُقرأ في وضع المعلّم آية آية.
  List<Ayah> get ayahs => [
        for (var i = 0; i < _tasmee.rangeAyahCount; i++)
          _quran.ayahById(_tasmee.rangeAyahUQ(i)),
      ];

  Future<void> startAyah(int index) => _tasmee.startAyahRecording(index);

  static MistakeKind _kindOf(String type) => switch (type) {
        'tajweed' => MistakeKind.tajweed,
        'tashkeel' => MistakeKind.vowels,
        _ => MistakeKind.pronunciation,
      };

  /// سبب آخر تعذّر، بلا تفاصيل تقنية.
  String? get problem {
    final error = _state.lastError.value;
    if (error.isEmpty) return null;
    if (error.contains('ميكروفون') ||
        error.toLowerCase().contains('permission')) {
      return 'لا يستطيع التطبيق سماعك. اسمح له باستخدام الميكروفون من '
          'إعدادات الجهاز.';
    }
    if (error.contains('تنزيل')) {
      return 'لم يكتمل تنزيل نموذج التسميع. تحقّق من الاتصال ثم أعد المحاولة.';
    }
    // رسائل المحرّك التي تتبعها نقطتان تحمل نص الاستثناء.
    return error.split(':').first.trim();
  }

  TasmeeReport? get report {
    final result = _state.lastResult.value;
    if (result == null) return null;
    if (!result.hasMatch) {
      return TasmeeReport(
        message: problem ?? 'لم تتّضح التلاوة. اقترب من الجهاز وأعد القراءة.',
      );
    }
    return TasmeeReport(
      message: result.isFullyCorrect ? 'قراءة صحيحة، بلا أخطاء' : '',
      mistakes: [
        for (final error in result.errors)
          TasmeeMistake(
            kind: _kindOf(error.errorType),
            word: error.wordText ?? '',
            description: error.description,
            place: switch ((error.suraIdx, error.ayaIdx)) {
              (final surah?, final ayah?) when surah <= 114 => Ayah(
                  id: 0,
                  surah: _quran.surahs[surah - 1],
                  number: ayah,
                  page: 0,
                  text: '',
                ).title,
              _ => '',
            },
          ),
      ],
    );
  }

  WordCorrection? get correction {
    final active = _state.activeWordCorrection.value;
    if (active == null) return null;
    return WordCorrection(
      ayah: _quran.ayahById(_tasmee.rangeAyahUQ(active.verseIdx)),
      number: active.wordNumber,
      word: active.wordText,
      previousWord: active.contextWordText,
      kind: _kindOf(active.errorKind.name),
      expected: active.expectedSymbol,
      heard: active.predictedSymbol,
    );
  }

  bool get isHearingWord => _state.isWordRetryListening.value;

  /// نتيجة آخر إعادة للكلمة، أو null قبل أي إعادة.
  bool? get isWordRight => switch (_state.wordRetryOutcome.value) {
        ql.TasmeeWordRetryOutcome.correct => true,
        ql.TasmeeWordRetryOutcome.incorrect => false,
        null => null,
      };

  Future<void> retryWord() => _tasmee.startWordRetry();

  Future<void> closeCorrection({required bool isRight}) =>
      _tasmee.resolveWordCorrection(accepted: isRight);
}
