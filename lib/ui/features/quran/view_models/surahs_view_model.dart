import 'package:get/get.dart';

import '../../../../data/repositories/quran_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../domain/models/surah.dart';

class SurahsViewModel extends GetxController {
  SurahsViewModel(this._quran);

  final QuranRepository _quran;

  List<Surah> get surahs => _quran.surahs;
  ReadingPosition get lastPosition => _quran.lastPosition;
  Ayah? get openingAyah => _quran.openingAyah(lastPosition.page);
  String get openingWords => _quran.openingWords(lastPosition.page);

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

  void prepareLastReading() => _quran.goTo(lastPosition.page);

  void prepare(Surah surah) => _quran.goTo(surah.startPage);
}
