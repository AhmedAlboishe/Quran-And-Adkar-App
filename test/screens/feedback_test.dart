import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/app/routes.dart';
import 'package:quran/data/services/feedback_api.dart';
import 'package:quran/ui/features/shell/view_models/shell_view_model.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _text = 'أقترح إضافة تنبيه يومي بموعد أذكار الصباح والمساء، مع اختيار '
    'الوقت من الإعدادات';

void main() {
  setUpAll(loadAppFonts);

  Future<void> write(WidgetTester tester) async {
    await tester.tap(find.text('اكتب ملاحظة'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText).first, _text);
    await tester.ensureVisible(find.text('إرسال'));
    await tester.tap(find.text('إرسال'));
    await tester.pumpAndSettle();
  }

  for (final (name, size, dark) in const [
    ('هاتف صغير', Size(320, 568), true),
    ('هاتف', Size(393, 852), false),
    ('أفقي', Size(852, 393), false),
  ]) {
    testWidgets('إرسال ملاحظة والرد عليها: $name', (tester) async {
      final api = FakeFeedbackApi();
      await pumpApp(
        tester,
        size: size,
        dark: dark,
        textScale: 1.3,
        feedbackApi: api,
      );
      AppRoutes.openFeedback();
      await tester.pumpAndSettle();
      await write(tester);
      expect(find.text('ملاحظة جديدة'), findsNothing);
      expect(find.text('أُرسلت، جزاك الله خيراً'), findsOneWidget);
      expect(find.text('مُخطّط'), findsOneWidget);

      // التنبيه يحجب أسفل الشاشة إلى أن يختفي.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      api.adminReplies(api.stored.keys.single, 'فكرة طيبة، نعمل عليها');
      await tester.tap(find.text(_text));
      await tester.pumpAndSettle();
      expect(find.text('فكرة طيبة، نعمل عليها'), findsOneWidget);

      await tester.enterText(find.byType(EditableText).last, 'بارك الله فيكم');
      await tester.pump();
      await tester.tap(find.byTooltip('إرسال'));
      await tester.pumpAndSettle();
      expect(api.stored.values.single.replies, hasLength(2));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('دون اتصال تظهر منتظرةً ويمكن حذفها', (tester) async {
    final api = FakeFeedbackApi()..failure = const FeedbackApiException(null);
    await pumpApp(tester, feedbackApi: api);
    AppRoutes.openFeedback();
    await tester.pumpAndSettle();
    await write(tester);
    expect(find.text('تنتظر الاتصال'), findsOneWidget);

    await tester.tap(find.text(_text));
    await tester.pumpAndSettle();
    expect(find.byTooltip('إرسال'), findsNothing);
    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsNothing);
    expect(find.text('اكتب ملاحظة'), findsOneWidget);
  });

  testWidgets('المسودة تبقى إن أُغلقت الورقة أو رُفض إرسالها', (tester) async {
    final api = FakeFeedbackApi()..failure = const FeedbackApiException(400);
    await pumpApp(tester, feedbackApi: api);
    AppRoutes.openFeedback();
    await tester.pumpAndSettle();
    await write(tester);
    expect(find.textContaining('لم يقبل الخادم'), findsOneWidget);

    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    await tester.tap(find.text('اكتب ملاحظة'));
    await tester.pumpAndSettle();
    expect(find.text(_text), findsOneWidget);
  });

  testWidgets('الإعدادات تخبر بالرد الجديد', (tester) async {
    await pumpApp(
      tester,
      stored: {
        'feedback_notes': [
          {
            'feedback': {
              'id': '1',
              'token': 't',
              'message': _text,
              'status': 'complete',
              'created_at': '2026-12-20 08:00:00',
            },
            'replies': [
              {
                'id': '2',
                'author_role': 'admin',
                'body': 'أضفناها في هذا الإصدار',
                'created_at': '2026-12-21 08:00:00',
              },
            ],
          },
        ],
      },
    );
    await openTab(tester, AppTab.settings);
    expect(find.text('وصلك ردّ جديد'), findsOneWidget);
    await tester.tap(find.text('الملاحظات'));
    await tester.pumpAndSettle();
    expect(find.text('ردّ جديد'), findsOneWidget);
  });
}
