import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app/routes.dart';
import 'package:quran/domain/models/dhikr_category.dart';

import '../support/app_harness.dart';

void main() {
  setUpAll(loadAppFonts);

  Future<void> openWaking(WidgetTester tester) async {
    await pumpApp(tester);
    AppRoutes.openDhikr(DhikrCategory.waking);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('القراءة حتى الإتمام ثم العودة', (tester) async {
    await openWaking(tester);
    expect(find.text('٠ من ٢'), findsWidgets);
    await tapText(tester, 'ذكر أول');
    expect(find.text('ذكر أول'), findsNothing);
    expect(find.text('١ من ٢'), findsOneWidget);
    await tapText(tester, 'ذكر ثان');
    await tapText(tester, 'ذكر ثان');
    expect(find.text('أتممت أذكار الاستيقاظ'), findsOneWidget);
    await tapText(tester, 'العودة إلى الأذكار');
    expect(find.text('أتممت أذكار الاستيقاظ'), findsNothing);
  });

  testWidgets('الرجوع المبكر يعرض ما قُرئ ثم يخرج وحده', (tester) async {
    await openWaking(tester);
    await tapText(tester, 'ذكر أول');
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('قرأت من'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.textContaining('قرأت من'), findsNothing);
    expect(find.text('إضافة'), findsNothing);
  });

  testWidgets('حفظ ذكر بعد خطأ وتغيير العدد', (tester) async {
    await openWaking(tester);
    await tapText(tester, 'إضافة');
    await tapText(tester, 'حفظ');
    expect(find.text('يرجى إدخال نص'), findsOneWidget);

    await tester.enterText(find.byType(EditableText).first, 'أستغفر الله');
    await tester.pumpAndSettle();
    expect(find.text('يرجى إدخال نص'), findsNothing);
    await tapText(tester, '+');
    await tapText(tester, 'حفظ');

    expect(find.text('أستغفر الله'), findsOneWidget);
    expect(find.text('٠ من ٢'), findsWidgets);
    expect(find.text('٠ من ٣'), findsOneWidget);
  });

  testWidgets('التعديل ثم الحذف بعد التأكيد', (tester) async {
    await openWaking(tester);
    await tapText(tester, 'تعديل');
    await tester.tap(find.text('تعديل').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, 'ذكر معدّل');
    await tapText(tester, 'حفظ');
    expect(find.text('ذكر معدّل'), findsOneWidget);
    expect(find.text('ذكر أول'), findsNothing);

    await tester.tap(find.text('حذف').first);
    await tester.pumpAndSettle();
    await tapText(tester, 'إلغاء');
    expect(find.text('ذكر معدّل'), findsOneWidget);

    await tester.tap(find.text('حذف').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف').last);
    await tester.pumpAndSettle();
    expect(find.text('ذكر معدّل'), findsNothing);
  });
}
