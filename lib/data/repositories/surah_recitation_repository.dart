import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../../domain/models/playback.dart';
import '../../domain/models/riwayah.dart';
import '../../domain/models/surah.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// الاستماع إلى السور كاملة، بقرّائها وتنزيلها.
class SurahRecitationRepository extends ChangeNotifier {
  SurahRecitationRepository(
    this._quran, {
    NetworkStatus network = const NetworkStatus(),
  }) : _network = network {
    _quran.whenReady(_attach);
  }

  final QuranRepository _quran;
  final NetworkStatus _network;

  int? _downloading;
  bool _isReady = false;
  late Riwayah _riwayah;

  /// قبل هذا لا يُقرأ من التلاوة إلا فهرس السور.
  bool get isReady => _isReady;

  ql.AudioCtrl get _audio => ql.AudioCtrl.instance;
  ql.SurahState get _state => _audio.state;

  void _attach() {
    _audio.loadLastSurahAndPosition();
    _isReady = true;
    _riwayah = _quran.riwayah;
    _quran.addListener(_followRiwayah);
    everAll(
      [
        _state.isPlaying,
        _state.selectedSurahIndex,
        _state.isDownloading,
        _state.progress,
        _state.surahDownloadStatus,
      ],
      (_) => notifyListeners(),
    );
    notifyListeners();
  }

  /// يتبدّل القارئ مع الرواية، فلا يصلح موضع الاستماع السابق.
  void _followRiwayah() {
    if (_riwayah == _quran.riwayah) return;
    _riwayah = _quran.riwayah;
    _state.lastPosition.value = 0;
    _state.box.write(ql.StorageConstants.lastPosition, 0);
    notifyListeners();
  }

  Riwayah get riwayah => _quran.riwayah;

  List<Surah> get surahs => _quran.surahs;

  bool get isPlaying => _state.isPlayingSurahsMode && _state.isPlaying.value;

  /// السورة المفتوحة في المشغّل.
  Surah get current => surahs[_state.selectedSurahIndex.value];

  /// هل السورة الحالية في المشغّل، فيكمل من حيث وقف؟
  bool get isLoaded =>
      _state.isPlayingSurahsMode &&
      _state.audioPlayer.processingState != ql.ProcessingState.idle;

  /// موضع آخر استماع محفوظ للسورة الحالية.
  Duration get lastPosition => Duration(seconds: _state.lastPosition.value);

  Stream<PlaybackProgress> get progress =>
      _audio.positionDataStream.where((_) => _isSurahPosition).map(
            (data) => PlaybackProgress(
              position: data.position,
              duration: data.duration,
            ),
          );

  /// المشغّل واحد للسور والآيات، وتَسِم المكتبة كل مصدر باسم سورته أو بنص آيته.
  bool get _isSurahPosition {
    final tag = _state.audioPlayer.sequenceState.currentSource?.tag;
    return tag is ql.MediaItem && tag.title == _audio.mediaItem.title;
  }

  Future<MediaOutcome> play(Surah surah, {Duration? from}) async {
    if (!_reader.hasSurah(surah.number)) return MediaOutcome.unrecorded;
    if (!_network.isOnline && !isStored(surah.number)) {
      return MediaOutcome.offline;
    }
    if (_state.audioPlayer.playing && !_state.isPlayingSurahsMode) {
      await _state.stopAllAudio();
    }
    // تبني المكتبة رابط السورة من selectedSurahIndex وحده.
    final isSame = _state.selectedSurahIndex.value == surah.number - 1;
    if (!isSame) {
      await _state.stopAllAudio();
      _state.selectedSurahIndex.value = surah.number - 1;
    }
    if (from != null && from > Duration.zero) {
      // تبدأ المكتبة السورة من أولها، إلا إن وجدتها محمّلة ومتوقفة.
      _state.currentAudioListSurahNum.value = surah.number;
      await _audio.changeAudioSource();
      await seek(from);
      _state.isPlayingSurahsMode = true;
    }
    await _audio.playSurah(context: Get.context!, surahNumber: surah.number);
    return MediaOutcome.done;
  }

  Future<void> pause() => _audio.pausePlayer();

  Future<void> next() => _audio.playNextSurah();

  Future<void> previous() => _audio.playPreviousSurah();

  Future<void> seek(Duration position) => _state.audioPlayer.seek(position);

  List<Reciter> get reciters => [
        for (final reader in ql.ReadersConstants.activeSurahReaders)
          Reciter(index: reader.index, name: reader.name),
      ];

  int get reciterIndex => _state.surahReaderIndex.value;

  ql.ReaderInfo get _reader =>
      ql.ReadersConstants.activeSurahReaders[reciterIndex];

  String get reciterName => _reader.name;

  /// دالة المكتبة المقابلة تغلق نافذة من واجهتها، فنعيد خطواتها دونها.
  Future<MediaOutcome> selectReciter(int index) async {
    if (index == reciterIndex) return MediaOutcome.done;
    final wasPlaying = isPlaying;
    await _state.stopAllAudio();
    await _state.box.write(
      _riwayah.storageKey(ql.StorageConstants.surahReaderIndex),
      index,
    );
    _state.surahReaderIndex.value = index;
    await _audio.initializeSurahDownloadStatus();
    _state.lastPosition.value = 0;
    _audio.update(['change_surah_reader']);
    notifyListeners();
    return wasPlaying ? await play(current) : MediaOutcome.done;
  }

  bool isStored(int surahNumber) =>
      _state.isSurahDownloadedByNumber(surahNumber).value;

  /// السورة التي تُنزَّل الآن، أو null.
  int? get downloadingSurah => _downloading;

  double get downloadFraction => _state.progress.value.clamp(0, 1);

  /// ينزّل السورة ثم يشغّلها من الجهاز.
  Future<MediaOutcome> download(Surah surah) async {
    if (_downloading != null) return MediaOutcome.failed;
    if (!_reader.hasSurah(surah.number)) return MediaOutcome.unrecorded;
    if (!_network.isOnline) return MediaOutcome.offline;
    _downloading = surah.number;
    notifyListeners();
    // تنتظر المكتبة انتهاء التلاوة نفسها، فنكتفي باكتمال الملف.
    final stored = _state.surahDownloadStatus.stream
        .firstWhere((_) => isStored(surah.number))
        .then((_) => true);
    final finished = _audio
        .downloadSurah(surahNum: surah.number)
        .then((_) => isStored(surah.number));
    final isDone = await Future.any([stored, finished]);
    _downloading = null;
    notifyListeners();
    return isDone ? MediaOutcome.done : MediaOutcome.failed;
  }

  void cancelDownload() {
    _audio.cancelDownload();
    _downloading = null;
    notifyListeners();
  }
}
