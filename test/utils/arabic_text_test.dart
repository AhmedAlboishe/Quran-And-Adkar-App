import 'package:flutter_test/flutter_test.dart';
import 'package:quran/utils/arabic_text.dart';

void main() {
  test('الأرقام العربية وفواصل الآلاف', () {
    expect(0.toArabic(), '٠');
    expect(1240.toArabic(), '١٢٤٠');
    expect(1240.toArabic(grouped: true), '١٬٢٤٠');
    expect(1234567.toArabic(grouped: true), '١٬٢٣٤٬٥٦٧');
    expect(999.toArabic(grouped: true), '٩٩٩');
    expect('1.6.0'.toArabicDigits(), '١.٦.٠');
  });

  test('المعدود يوافق عدده', () {
    const cases = {
      1: 'ذكر واحد',
      2: 'ذكران',
      3: '٣ أذكار',
      10: '١٠ أذكار',
      11: '١١ ذكراً',
      99: '٩٩ ذكراً',
      100: '١٠٠ ذكر',
      102: '١٠٢ ذكر',
      103: '١٠٣ أذكار',
      111: '١١١ ذكراً',
    };
    for (final MapEntry(:key, :value) in cases.entries) {
      expect(ArabicNoun.dhikr.count(key), value);
    }
    expect(ArabicNoun.ayah.count(286), '٢٨٦ آية');
    expect(ArabicNoun.ayah.count(206), '٢٠٦ آيات');
  });

  test('المدة الباقية', () {
    expect(daysUntilPhrase(0), 'اليوم');
    expect(daysUntilPhrase(1), 'غداً');
    expect(daysUntilPhrase(2), 'بعد يومين');
    expect(daysUntilPhrase(7), 'بعد ٧ أيام');
    expect(daysUntilPhrase(46), 'بعد ٤٦ يوماً');
  });

  test('التاريخ الميلادي واليوم', () {
    final date = DateTime(2027, 2, 8);
    expect(date.arabicDate, '٨ فبراير ٢٠٢٧');
    expect(date.arabicWeekday, 'الاثنين');
  });

  test('يُحذف التطويل الزخرفي ويبقى الحامل للعلامات', () {
    expect('العـــزيز'.withoutTatweel, 'العزيز');
    expect('مـٰلك'.withoutTatweel, 'مـٰلك');
  });
}
