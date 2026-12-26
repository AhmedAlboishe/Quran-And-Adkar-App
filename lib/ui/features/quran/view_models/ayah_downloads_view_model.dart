import 'package:get/get.dart';

import '../../../../data/repositories/quran_repository.dart';
import '../../../../data/repositories/recitation_repository.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/surah.dart';

/// تنزيل آيات السور بصوت القارئ المختار.
class AyahDownloadsViewModel extends GetxController {
  AyahDownloadsViewModel({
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

  List<Surah> get surahs => _quran.surahs;
  Surah get openSurah => _quran.lastPosition.surah;
  String get reciterName => _recitation.reciterName;
  int? get downloading => _recitation.downloadingSurah;

  double shareOf(Surah surah) => _recitation.downloadedShare(surah.number);

  Future<MediaOutcome> download(Surah surah) =>
      _recitation.downloadSurah(surah.number);

  void cancel() => _recitation.cancelDownload();

  Future<void> delete(Surah surah) async {
    await _recitation.deleteSurah(surah.number);
    update();
  }
}
