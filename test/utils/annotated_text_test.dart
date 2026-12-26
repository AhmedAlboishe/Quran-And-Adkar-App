import 'package:flutter_test/flutter_test.dart';
import 'package:quran/utils/annotated_text.dart';

void main() {
  test('يميّز الآيات والمصطلحات ويسقط علاماتها', () {
    expect(parseAnnotated('أي: { رب العالمين } و@الرب/المالك'), const [
      TextSegment('أي: '),
      TextSegment('﴿رب العالمين﴾', TextRole.ayah),
      TextSegment(' و'),
      TextSegment('الرب', TextRole.emphasis),
      TextSegment(' المالك'),
    ]);
  });

  test('يسقط حركة شاردة في آخر الآية', () {
    expect(
      parseAnnotated('{ شَعَائِرَ اللَّهِ \u0652}'),
      const [TextSegment('﴿شَعَائِرَ اللَّهِ﴾', TextRole.ayah)],
    );
  });

  test('يفك وسوم HTML ورموزه', () {
    expect(
      parseAnnotated(
        '<p>قال &quot;نعم&quot;<br/>ثم <span class="c5">الحمد لله</span>'
        '</p><div>تم</div>',
      ),
      const [
        TextSegment('قال "نعم"\nثم '),
        TextSegment('الحمد لله', TextRole.ayah),
        TextSegment('\nتم'),
      ],
    );
  });

  test('يهيّئ تعريف السورة ومصدره', () {
    expect(
      tidyIntro('[سورة الكهف]مكية .وقال:هي كذا. ثم (4/211).'),
      'مكية.\nوقال: هي كذا. ثم (4/211).',
    );
    expect(tidySource('كتاب فتح القدير [الشوكاني]'), 'فتح القدير، الشوكاني');
    expect(tidySource('موسوعة التفسير | الدرر'), 'موسوعة التفسير، الدرر');
  });

  test('لا يفقد نصاً فيه قوس مفتوح أو شرطة', () {
    const text = 'سنة 1/2 ثم { لم يُغلق';
    expect(parseAnnotated(text), const [TextSegment(text)]);
    expect(parseAnnotated(''), isEmpty);
  });

  test('اتجاه النص من غالب حروفه', () {
    expect(isArabicText('قال (Allah) في كتابه'), isTrue);
    expect(isArabicText('All praise is due to Allah الله'), isFalse);
  });
}
