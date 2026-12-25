import 'package:flutter_test/flutter_test.dart';
import 'package:quran/utils/dhikr_validator.dart';

void main() {
  test('النص مطلوب', () {
    expect(DhikrValidator.text(null), 'يرجى إدخال نص');
    expect(DhikrValidator.text('  \n'), 'يرجى إدخال نص');
    expect(DhikrValidator.text('سبحان الله'), isNull);
  });

  test('التكرار من 1 إلى 9999 بأي أرقام عربية', () {
    for (final valid in ['1', '٣٣', '٣3', ' 9999 ']) {
      expect(DhikrValidator.repetition(valid), isNull, reason: valid);
    }
    for (final invalid in [null, '', '0', '٠', 'abc', '-2']) {
      expect(DhikrValidator.repetition(invalid), 'يرجى إدخال عدد صحيح');
    }
    expect(DhikrValidator.repetition('10000'), 'يرجى إدخال أقل من 5 أرقام');
    expect(DhikrValidator.parseRepetition('٣٣'), 33);
  });
}
