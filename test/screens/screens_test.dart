import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran/app/routes.dart';
import 'package:quran/data/content/ayah_quotes.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/ui/features/shell/view_models/shell_view_model.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _sizes = {
  'هاتف صغير': Size(320, 568),
  'هاتف': Size(393, 852),
  'لوحي': Size(834, 1194),
  'أفقي': Size(852, 393),
};

void main() {
  setUpAll(loadAppFonts);

  // أي تجاوز للحدود أو خطأ رسم يُفشل الاختبار من تلقاء نفسه.
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    for (final dark in [false, true]) {
      testWidgets('كل الشاشات: $name، ${dark ? 'ليلي' : 'نهاري'}',
          (tester) async {
        await pumpApp(
          tester,
          size: size,
          dark: dark,
          textScale: 1.3,
          lastPage: 555, // «المنافقون» من أطول الأسماء
        );
        await _scrollThrough(tester);
        for (final tab in AppTab.values.skip(1)) {
          await openTab(tester, tab);
          await _scrollThrough(tester);
        }

        AppRoutes.openOccasions();
        await tester.pumpAndSettle();
        expect(find.text('رمضان'), findsWidgets);
        await _scrollThrough(tester);

        AppRoutes.openFeedback();
        await tester.pumpAndSettle();
        await tester.tap(find.text('اكتب ملاحظة'));
        await tester.pumpAndSettle();
        expect(find.text('ملاحظة جديدة'), findsOneWidget);
        await _scrollThrough(tester);
        Get.back<void>();
        await tester.pumpAndSettle();

        AppRoutes.openDhikr(DhikrCategory.waking);
        await tester.pumpAndSettle();
        await tester.tap(find.text('إضافة'));
        await tester.pumpAndSettle();
        expect(find.text('حفظ'), findsOneWidget);
      });
    }
  }

  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('بطاقة الجمعة: $name', (tester) async {
      await pumpApp(tester, size: size, textScale: 1.3, clock: fridayMorning);
      await tester.scrollUntilVisible(
        find.textContaining('الكهف'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      _expectWholeWords(tester);
    });
  }

  testWidgets('كل آيات الصفحة الرئيسية تسعها أصغر شاشة', (tester) async {
    for (var i = 0; i < ayahQuotes.length; i++) {
      await pumpApp(
        tester,
        size: const Size(320, 568),
        textScale: 1.3,
        contentIndex: i,
      );
      final paragraph = tester.renderObject<RenderParagraph>(
        find.textContaining(ayahQuotes[i].text.split(' ').first).first,
      );
      expect(paragraph.didExceedMaxLines, isFalse, reason: 'الآية $i');
      await tester.pumpWidget(const SizedBox());
    }
  });
}

/// الكلمة العربية لا تُكسر بين سطرين مهما ضاقت الشاشة.
void _expectWholeWords(WidgetTester tester) {
  for (final paragraph
      in tester.allRenderObjects.whereType<RenderParagraph>()) {
    final text = paragraph.text.toPlainText();
    for (final word in RegExp(r'[^\s\uFFFC]+').allMatches(text)) {
      final boxes = paragraph.getBoxesForSelection(
        TextSelection(baseOffset: word.start, extentOffset: word.end),
      );
      if (boxes.isEmpty) continue;
      expect(
        boxes.every((box) => box.top < boxes.first.bottom),
        isTrue,
        reason: 'انكسرت «${word[0]}» في «$text»',
      );
    }
  }
}

Future<void> _scrollThrough(WidgetTester tester) async {
  _expectWholeWords(tester);
  final scrollable = find.byType(Scrollable).hitTestable();
  if (scrollable.evaluate().isEmpty) return;
  for (var i = 0; i < 6; i++) {
    await tester.drag(scrollable.first, const Offset(0, -300));
    await tester.pump(const Duration(milliseconds: 400));
    _expectWholeWords(tester);
  }
  await tester.pumpAndSettle();
}
