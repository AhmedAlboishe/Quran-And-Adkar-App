import 'package:get/get.dart';

import '../../../../data/repositories/surah_recitation_repository.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/surah.dart';

/// الاستماع إلى السور كاملة.
class ListeningViewModel extends GetxController {
  ListeningViewModel(this._recitation);

  final SurahRecitationRepository _recitation;

  @override
  void onInit() {
    super.onInit();
    _recitation.addListener(update);
  }

  @override
  void onClose() {
    _recitation.removeListener(update);
    super.onClose();
  }

  /// تنتظر التلاوة تهيئة المصحف، وفهرس السور متاح قبلها.
  bool get isReady => _recitation.isReady;

  /// موضع آخر استماع، يُستأنف منه ما لم تكن السورة محمّلة في المشغّل.
  Duration get resumeFrom =>
      _recitation.isLoaded ? Duration.zero : _recitation.lastPosition;

  List<Surah> get surahs => _recitation.surahs;
  Surah get current => _recitation.current;
  bool get isPlaying => _recitation.isPlaying;
  Stream<PlaybackProgress> get progress => _recitation.progress;
  List<Reciter> get reciters => _recitation.reciters;
  int get reciterIndex => _recitation.reciterIndex;

  /// اسم القارئ، ومعه الرواية إن كانت غير حفص.
  String get reciterName => _recitation.riwayah.isHafs
      ? _recitation.reciterName
      : '${_recitation.reciterName}، ${_recitation.riwayah.label}';

  int? get downloading => _recitation.downloadingSurah;
  double get downloadFraction => _recitation.downloadFraction;
  bool isStored(Surah surah) => _recitation.isStored(surah.number);

  Future<MediaOutcome> toggle() async {
    if (isPlaying) {
      await _recitation.pause();
      return MediaOutcome.done;
    }
    return _recitation.play(current, from: resumeFrom);
  }

  Future<MediaOutcome> play(Surah surah) =>
      surah.number == current.number ? toggle() : _recitation.play(surah);

  Future<void> next() => _recitation.next();
  Future<void> previous() => _recitation.previous();

  Future<void> seek(Duration position) => _recitation.seek(position);
  Future<MediaOutcome> selectReciter(int index) =>
      _recitation.selectReciter(index);

  Future<MediaOutcome> download(Surah surah) => _recitation.download(surah);
  void cancelDownload() => _recitation.cancelDownload();
}
