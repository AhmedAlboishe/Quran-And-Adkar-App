import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../../domain/models/ayah.dart';
import '../../domain/models/playback.dart';
import '../../domain/models/riwayah.dart';
import '../services/network_status.dart';
import 'quran_repository.dart';

/// تلاوة الآيات من صفحة القراءة: تشغيلها، وقارئها، وتنزيل سورها.
class RecitationRepository extends ChangeNotifier {
  RecitationRepository(this._quran,
      {NetworkStatus network = const NetworkStatus()})
      : _network = network {
    _quran.whenReady(_attach);
  }

  final QuranRepository _quran;
  final NetworkStatus _network;

  bool _isAttached = false;
  bool _isOpen = false;
  late Riwayah _riwayah;

  ql.AudioCtrl get _audio => ql.AudioCtrl.instance;
  ql.SurahState get _state => _audio.state;

  void _attach() {
    _isAttached = true;
    // النمط الافتراضي للمكتبة يفتح نافذة تنزيل من واجهتها قبل التشغيل.
    _audio.configureAyahPlayback(
      defaultMode: ql.AyahPlaybackMode.streamAndSave,
    );
    if (_state.ayahPlaybackMode.value == ql.AyahPlaybackMode.downloadFirst) {
      _audio.setAyahPlaybackMode(ql.AyahPlaybackMode.streamAndSave);
    }
    everAll(
      [
        _state.isPlaying,
        _state.isAudioPreparing,
        _state.currentAyahUniqueNumber,
        _state.isDownloading,
      ],
      (_) => notifyListeners(),
    );
    _audio.addListenerId('ayahDownloadManager', notifyListeners);
    _riwayah = _quran.riwayah;
    _quran.addListener(_followRiwayah);
    notifyListeners();
  }

  /// توقف المكتبة تلاوة الرواية السابقة وتنتقل إلى قراء الجديدة.
  void _followRiwayah() {
    if (_riwayah == _quran.riwayah) return;
    _riwayah = _quran.riwayah;
    _isOpen = false;
    notifyListeners();
  }

  /// هل بدأ المستخدم استماعاً لم يغلقه؟
  bool get isOpen => _isOpen && !_state.isPlayingSurahsMode;

  bool get isPlaying => isOpen && _state.isPlaying.value;

  bool get isPreparing => isOpen && _state.isAudioPreparing.value;

  /// آية واحدة، أو تلاوة متتابعة.
  bool get isSingle => _state.playSingleAyahOnly;

  Ayah get current => _quran.ayahById(_state.currentAyahUniqueNumber.value);

  Stream<PlaybackProgress> get progress => _audio.positionDataStream.map(
        (data) => PlaybackProgress(
          position: data.position,
          duration: data.duration,
        ),
      );

  Future<MediaOutcome> play(int ayahId, {required bool single}) async {
    if (!_reader.hasSurah(_quran.ayahById(ayahId).surah.number)) {
      return MediaOutcome.unrecorded;
    }
    _state
      ..isPlayingSurahsMode = false
      // يفحص validateBeforePlayAyah ملف الآية الحالية.
      ..currentAyahUniqueNumber.value = ayahId;
    if (!await _audio.validateBeforePlayAyah) return MediaOutcome.offline;
    _audio
      ..disableSurahAutoNextListener()
      ..disableSurahPositionSaving();
    _isOpen = true;
    notifyListeners();
    await _audio.playAyah(Get.context!, ayahId, playSingleAyah: single);
    return MediaOutcome.done;
  }

  Future<void> pause() => _audio.pausePlayer();

  Future<MediaOutcome> resume() =>
      play(_state.currentAyahUniqueNumber.value, single: isSingle);

  Future<MediaOutcome> next() => _skip(1);

  Future<MediaOutcome> previous() => _skip(-1);

  Future<MediaOutcome> _skip(int by) async {
    final id = _state.currentAyahUniqueNumber.value + by;
    if (id < 1 || id > _quran.ayahCount) return MediaOutcome.done;
    final target = _quran.ayahById(id);
    if (!isSingle && target.surah.number == current.surah.number) {
      by > 0
          ? await _audio.skipNextAyah(Get.context!, id - by)
          : await _audio.skipPreviousAyah(Get.context!, id - by);
      return MediaOutcome.done;
    }
    if (!_reader.hasSurah(target.surah.number)) return MediaOutcome.unrecorded;
    // لا تنتقل المكتبة بين السور، ولا تعيد تشغيل الآية المفردة.
    _quran.goTo(target.page);
    return play(id, single: isSingle);
  }

  Future<void> seek(Duration position) => _state.audioPlayer.seek(position);

  Future<void> close() async {
    _isOpen = false;
    notifyListeners();
    await _state.stopAllAudio();
    _quran.clearSelection();
  }

  List<Reciter> get reciters => [
        for (final reader in ql.ReadersConstants.activeAyahReaders)
          Reciter(index: reader.index, name: reader.name),
      ];

  int get reciterIndex => _state.ayahReaderIndex.value;

  ql.ReaderInfo get _reader =>
      ql.ReadersConstants.activeAyahReaders[reciterIndex];

  String get reciterName => _reader.name;

  /// دالة المكتبة المقابلة تغلق نافذة من واجهتها، فنكتب الاختيار مباشرة.
  Future<MediaOutcome> selectReciter(int index) async {
    if (index == reciterIndex) return MediaOutcome.done;
    final wasPlaying = isPlaying;
    if (wasPlaying) await pause();
    await _state.box.write(
      ql.StorageConstants.ayahAudioPlayerSound,
      ql.ReadersConstants.activeAyahReaders[index].readerNamePath,
    );
    await _state.box.write(
      _riwayah.storageKey(ql.StorageConstants.ayahReaderIndex),
      index,
    );
    _state.ayahReaderIndex.value = index;
    _audio.update(['change_ayah_reader']);
    notifyListeners();
    return wasPlaying ? await resume() : MediaOutcome.done;
  }

  /// هل تُحفظ الآيات المسموعة على الجهاز؟
  bool get keepsPlayed =>
      _state.ayahPlaybackMode.value == ql.AyahPlaybackMode.streamAndSave;

  void setKeepsPlayed(bool value) {
    _audio.setAyahPlaybackMode(
      value
          ? ql.AyahPlaybackMode.streamAndSave
          : ql.AyahPlaybackMode.streamOnly,
    );
    notifyListeners();
  }

  bool get keepsOnMobileData => _state.saveAyahsOnMobileData.value;

  void setKeepsOnMobileData(bool value) {
    _audio.setSaveAyahsOnMobileData(value);
    notifyListeners();
  }

  /// السورة التي تُنزَّل آياتها الآن، أو null.
  int? get downloadingSurah {
    if (!_isAttached) return null;
    final number = _state.currentDownloadingAyahSurahNumber.value;
    return number < 1 ? null : number;
  }

  double downloadedShare(int surahNumber) {
    final ayahs = ql.QuranCtrl.instance.surahs[surahNumber - 1].ayahs;
    final stored = ayahs
        .where((a) => _state.ayahsDownloadStatus[a.ayahUQNumber] ?? false)
        .length;
    return stored / ayahs.length;
  }

  Future<bool> isSurahStored(int surahNumber) =>
      _audio.isAyahSurahFullyDownloaded(surahNumber);

  Future<MediaOutcome> downloadSurah(int surahNumber) async {
    if (!_reader.hasSurah(surahNumber)) return MediaOutcome.unrecorded;
    if (!_network.isOnline) return MediaOutcome.offline;
    await _audio.startDownloadAyahSurah(surahNumber);
    return await isSurahStored(surahNumber)
        ? MediaOutcome.done
        : MediaOutcome.failed;
  }

  void cancelDownload() => _audio.cancelDownload();

  Future<void> deleteSurah(int surahNumber) =>
      _audio.deleteAyahSurahDownloads(surahNumber);
}
