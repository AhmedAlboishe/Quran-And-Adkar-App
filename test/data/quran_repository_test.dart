import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/content/ayah_quotes.dart';
import 'package:quran/data/content/divine_names.dart';
import 'package:quran/data/content/mushaf_index.dart';
import 'package:quran/data/content/supplications.dart';
import 'package:quran/data/content/tasbih_phrases.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/domain/models/riwayah.dart';

import '../support/fakes.dart';

void main() {
  FakeQuran repository([int? lastPage]) =>
      FakeQuran(FakeStore({if (lastPage != null) 'last_page': lastPage}));

  test('الفهرس كامل: 114 سورة و30 جزءاً و6236 آية', () {
    expect(surahs.map((s) => s.number), List.generate(114, (i) => i + 1));
    expect(surahs.fold(0, (sum, s) => sum + s.ayahCount), 6236);
    expect(juzStartPages, hasLength(30));
    for (var i = 1; i < surahs.length; i++) {
      expect(
          surahs[i].startPage, greaterThanOrEqualTo(surahs[i - 1].startPage));
    }
  });

  test('موضع الصفحة: السورة التي تبدأ بها والجزء', () {
    (String, int) at(int page) {
      final position = repository().positionAt(page);
      return (position.surah.name, position.juz);
    }

    expect(at(1), ('الفاتحة', 1));
    expect(at(2), ('البقرة', 1));
    expect(at(22), ('البقرة', 2));
    expect(at(51), ('آل عمران', 3));
    // المائدة تبدأ وسط صفحة 106، فالصفحة تفتتح بالنساء.
    expect(at(106), ('النساء', 6));
    expect(at(107), ('المائدة', 6));
    expect(at(604).$2, 30);
  });

  test('كل جزء يفتح على الصفحة التي فيها أوله', () {
    // تبدأ هذه الأجزاء وسط الصفحة، فأول آياتها ليس أول الصفحة.
    expect(juzStartPages[3], 62);
    expect(juzStartPages[6], 121);
    expect(juzStartPages[10], 201);
    expect(juzStartPages[25], 502);
  });

  test('درجات حجم الخط: أولها صفحة المصحف وآخرها أكبر تكبير', () {
    expect(QuranRepository.textPercentAt(0), 100);
    // أول درجة تتجاوز الحد الذي تبقى دونه صفحة المصحف.
    expect(QuranRepository.textPercentAt(1), 140);
    expect(QuranRepository.textPercentAt(QuranRepository.textSizeSteps), 390);
  });

  test('الرواية تُقرأ من التخزين قبل تحميل المصحف', () {
    QuranRepository stored(Map<String, Object> values) =>
        QuranRepository(FakeStore(values));
    expect(stored({}).riwayah, Riwayah.hafs);
    for (final riwayah in Riwayah.values) {
      final index = riwayah.inLibrary.recitationIndex;
      expect(stored({'fontsSelected2': index}).riwayah, riwayah);
    }
    expect(stored({}).ayahCount, 6236);
  });

  test('لكل رواية قارئها المحفوظ', () {
    expect(Riwayah.hafs.storageKey('reader'), 'reader');
    expect(Riwayah.warsh.storageKey('reader'), 'reader_warsh');
    expect(
      {for (final riwayah in Riwayah.values) riwayah.storageKey('reader')},
      hasLength(Riwayah.values.length),
    );
  });

  test('آخر صفحة محفوظة، وبحدود المصحف', () {
    expect(repository().lastPage, 1);
    expect(repository(293).lastPage, 293);
    expect(repository(0).lastPage, 1);
    expect(repository(900).lastPage, 604);
  });

  test('محتوى الصفحة الرئيسية كامل', () {
    expect(ayahQuotes, hasLength(16));
    expect(divineNames, hasLength(94));
    expect(supplications, hasLength(44));
    expect(tasbihPhrases, hasLength(17));
    for (final quote in ayahQuotes) {
      expect(
        quote.ayahNumber,
        inInclusiveRange(1, surahs[quote.surahNumber - 1].ayahCount),
      );
    }
  });
}
