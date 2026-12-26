import 'package:get/get.dart';

import '../../../../data/repositories/quran_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/ayah_mark.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../domain/models/surah.dart';
import '../../../../utils/arabic_text.dart';

enum QuranIndexTab {
  surahs('السور'),
  juzs('الأجزاء'),
  search('البحث'),
  marks('العلامات');

  const QuranIndexTab(this.label);

  final String label;
}

/// فهرس المصحف: سوره وأجزاؤه، والبحث فيه، وعلامات المستخدم.
class QuranIndexViewModel extends GetxController {
  QuranIndexViewModel(this._quran);

  final QuranRepository _quran;

  QuranIndexTab _tab = QuranIndexTab.surahs;
  String _query = '';
  List<Surah> _foundSurahs = const [];
  List<Ayah> _foundAyahs = const [];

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

  QuranIndexTab get tab => _tab;
  List<Surah> get surahs => _quran.surahs;
  ReadingPosition get position => _quran.lastPosition;
  List<ReadingPosition> get juzs => _quran.juzStarts;
  List<AyahMark> get marks => _quran.marks;
  String get query => _query;
  List<Surah> get foundSurahs => _foundSurahs;
  List<Ayah> get foundAyahs => _foundAyahs;

  void openTab(QuranIndexTab tab) {
    _tab = tab;
    update();
  }

  void search(String query) {
    _query = query.trim();
    final plain = _query.simplified;
    _foundSurahs = plain.isEmpty
        ? const []
        : [
            for (final surah in surahs)
              if (surah.name.simplified.contains(plain)) surah,
          ];
    _foundAyahs = plain.length < 2 ? const [] : _quran.searchAyahs(_query);
    update();
  }

  void removeMark(AyahMark mark) => _quran.removeMark(mark);
}
