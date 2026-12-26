import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/playback.dart';
import '../../domain/models/word_info.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// معاني الكلمات وإعرابها وتصريفها وقراءاتها، ونطقها.
class WordInfoRepository extends ChangeNotifier {
  WordInfoRepository(
    QuranRepository quran, {
    NetworkStatus network = const NetworkStatus(),
  }) : _network = network {
    quran.whenReady(() {
      _words.addListenerId('word_info_download', notifyListeners);
      ql.WordAudioService.instance.currentPlayingRef
          .listen((_) => notifyListeners());
    });
  }

  final NetworkStatus _network;

  ql.WordInfoCtrl get _words => ql.WordInfoCtrl.instance;

  static ql.WordInfoKind _kindOf(WordTopic topic) => switch (topic) {
        WordTopic.meaning => ql.WordInfoKind.meaning,
        WordTopic.grammar => ql.WordInfoKind.eerab,
        WordTopic.morphology => ql.WordInfoKind.tasreef,
        WordTopic.readings => ql.WordInfoKind.recitations,
      };

  bool isStored(WordTopic topic) => _words.isKindAvailable(_kindOf(topic));

  /// نسبة التنزيل بين 0 و1، أو null إن لم يكن هذا الباب قيد التنزيل.
  double? downloadOf(WordTopic topic) =>
      _words.downloadingKind.value == _kindOf(topic)
          ? (_words.downloadProgress.value / 100).clamp(0, 1)
          : null;

  Future<MediaOutcome> download(WordTopic topic) async {
    if (!_network.isOnline) return MediaOutcome.offline;
    if (_words.isDownloading.value) return MediaOutcome.failed;
    try {
      await _words.downloadKind(_kindOf(topic));
      return MediaOutcome.done;
    } catch (error, stackTrace) {
      log('تعذّر تنزيل بيانات الكلمات', error: error, stackTrace: stackTrace);
      return MediaOutcome.failed;
    }
  }

  ql.WordRef _ref(Ayah ayah, int number) => ql.WordRef(
        surahNumber: ayah.surah.number,
        ayahNumber: ayah.number,
        wordNumber: number,
      );

  /// كلمات الآية بترتيبها، والقيمة null لما لا بيان له في هذا الباب.
  Future<List<WordInfo?>> wordsOf(Ayah ayah, WordTopic topic) async {
    final count = ql.WordAudioService.instance
        .getAyahWordCount(ayah.surah.number, ayah.number);
    return Future.wait([
      for (var number = 1; number <= count; number++)
        _words.getWordInfo(kind: _kindOf(topic), ref: _ref(ayah, number)).then(
              (info) => info == null
                  ? null
                  : WordInfo(word: info.word, content: info.content),
            ),
    ]);
  }

  /// ترتيب الكلمة المسموعة الآن في [ayah]، أو null.
  int? playingWord(Ayah ayah) {
    final ref = ql.WordAudioService.instance.currentPlayingRef.value;
    return ref != null &&
            ref.surahNumber == ayah.surah.number &&
            ref.ayahNumber == ayah.number
        ? ref.wordNumber
        : null;
  }

  Future<MediaOutcome> pronounce(Ayah ayah, int number) async {
    if (!_network.isOnline) return MediaOutcome.offline;
    await _words.playWordAudio(_ref(ayah, number));
    return MediaOutcome.done;
  }

  Future<void> stopPronouncing() => _words.stopWordAudio();
}
