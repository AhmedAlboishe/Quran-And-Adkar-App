import 'package:get/get.dart';

import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/repositories/recitation_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/playback.dart';

/// مشغّل التلاوة أسفل صفحة القراءة، وإعداداته.
class PlayerViewModel extends GetxController {
  PlayerViewModel({
    required QuranRepository quran,
    required RecitationRepository recitation,
  })  : _quran = quran,
        _recitation = recitation;

  final QuranRepository _quran;
  final RecitationRepository _recitation;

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

  bool get isOpen => _recitation.isOpen;
  bool get isPlaying => _recitation.isPlaying;
  bool get isPreparing => _recitation.isPreparing;
  Ayah get current => _recitation.current;
  String get reciterName => _recitation.reciterName;
  int get reciterIndex => _recitation.reciterIndex;
  List<Reciter> get reciters => _recitation.reciters;
  Stream<PlaybackProgress> get progress => _recitation.progress;
  bool get keepsPlayed => _recitation.keepsPlayed;
  bool get keepsOnMobileData => _recitation.keepsOnMobileData;

  /// يشغّل ويوقف. إن لم يبدأ استماع، بدأ من أول الصفحة المفتوحة.
  Future<MediaOutcome> toggle() async {
    if (isPlaying) {
      await _recitation.pause();
      return MediaOutcome.done;
    }
    if (isOpen) return _recitation.resume();
    final ayahs = _quran.ayahsOfPage(_quran.lastPage);
    if (ayahs.isEmpty) return MediaOutcome.failed;
    return _recitation.play(ayahs.first.id, single: false);
  }

  Future<MediaOutcome> next() => _recitation.next();
  Future<MediaOutcome> previous() => _recitation.previous();
  Future<void> seek(Duration position) => _recitation.seek(position);
  Future<void> close() => _recitation.close();
  Future<MediaOutcome> selectReciter(int index) =>
      _recitation.selectReciter(index);
  void setKeepsPlayed(bool value) => _recitation.setKeepsPlayed(value);
  void setKeepsOnMobileData(bool value) =>
      _recitation.setKeepsOnMobileData(value);
}
