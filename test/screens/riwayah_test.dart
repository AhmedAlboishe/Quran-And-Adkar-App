import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran/app/routes.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/repositories/riwayah_repository.dart';
import 'package:quran/domain/models/playback.dart';
import 'package:quran/domain/models/riwayah.dart';
import 'package:quran/ui/core/material.dart';
import 'package:quran/ui/core/widgets/app_sheet.dart';
import 'package:quran/ui/core/widgets/controls.dart';
import 'package:quran/ui/features/quran/widgets/ayah_star_menu.dart';
import 'package:quran/ui/features/quran/widgets/reader_settings_sheet.dart';
import 'package:quran/ui/features/quran/widgets/tafsir_sheet.dart';
import 'package:quran/ui/features/shell/view_models/shell_view_model.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadAppFonts);

  for (final (name, size) in const [
    ('هاتف صغير', Size(320, 568)),
    ('هاتف', Size(393, 852)),
    ('أفقي', Size(852, 393)),
  ]) {
    testWidgets('ميزات حفص تختفي مع غيرها وتعود: $name', (tester) async {
      await pumpApp(tester, size: size, textScale: 1.3);
      final quran = Get.find<QuranRepository>() as FakeQuran;
      AppRoutes.openReader();
      await _settle(tester);

      void expectHafsTools(Matcher matcher) {
        for (final tool in ['ألوان التجويد', 'التسميع']) {
          expect(find.byTooltip(tool), matcher);
        }
      }

      Future<void> inSheet(
        Future<void> Function(BuildContext) open,
        String hafsOnly,
        Matcher matcher,
      ) async {
        open(Get.context!);
        await _settle(tester);
        expect(find.text(hafsOnly), matcher);
        Get.back<void>();
        await _settle(tester);
      }

      Future<void> check(Riwayah riwayah, Matcher matcher) async {
        quran.show(riwayah);
        await _settle(tester);
        expectHafsTools(matcher);
        expect(find.byTooltip('التمرير التلقائي'), findsOneWidget);
        await inSheet(showReaderSettings, 'تلوين أحكام التجويد', matcher);
        await inSheet(
          (context) => showTafsir(context, ayah()),
          'أحكام التجويد',
          matcher,
        );
        await inSheet(
          (context) => showAppSheet(
            context,
            heightFactor: .92,
            builder: (_) => AyahStarMenu(
              ayah: ayah(riwayah: riwayah),
              pressedAt: Offset.zero,
              ribbons: const {},
              onRibbon: (_) {},
              onListen: () {},
              onListenOnwards: () {},
              onTafsir: () {},
              onWords: () {},
              onCopy: () {},
              onDismiss: () {},
            ),
          ),
          'الكلمات',
          matcher,
        );
      }

      for (final riwayah in Riwayah.values.where((r) => !r.isHafs)) {
        await check(riwayah, findsNothing);
      }
      await check(Riwayah.hafs, findsOneWidget);
    });
  }

  testWidgets('اختيار الرواية: تنزيل وإيقاف وتبديل وحذف', (tester) async {
    await pumpApp(tester, size: const Size(320, 568), textScale: 1.3);
    final riwayahs = Get.find<RiwayahRepository>() as FakeRiwayahs;
    await openTab(tester, AppTab.settings);

    Future<void> open() async {
      await tester.ensureVisible(find.text('رواية المصحف'));
      await tester.tap(find.text('رواية المصحف'));
      await tester.pumpAndSettle();
    }

    Finder tool(Riwayah riwayah, String tooltip) => find.descendant(
          of: find.widgetWithText(ChoiceRow, riwayah.label),
          matching: find.byTooltip(tooltip),
        );
    final others = Riwayah.values.where((r) => !r.isHafs).length;

    await open();
    expect(find.textContaining('٦٠ ميغابايت'), findsNWidgets(others));

    riwayahs.outcome = MediaOutcome.offline;
    await tester.tap(find.text('ورش عن نافع'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
    expect(riwayahs.current, Riwayah.hafs);
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    riwayahs.startDownload(Riwayah.warsh);
    await tester.pumpAndSettle();
    expect(find.text('تُنزَّل ٤٥٪'), findsOneWidget);
    // لا تُنزَّل روايتان معاً.
    expect(find.byTooltip('تنزيل'), findsNothing);
    await tester.tap(find.text(Riwayah.shubah.label));
    await tester.pumpAndSettle();
    expect(riwayahs.current, Riwayah.hafs);
    await tester.tap(find.byTooltip('إيقاف التنزيل'));
    await tester.pumpAndSettle();
    expect(riwayahs.downloading, isNull);
    expect(find.byTooltip('تنزيل'), findsNWidgets(others));

    riwayahs.outcome = MediaOutcome.done;
    await tester.tap(tool(Riwayah.warsh, 'تنزيل'));
    await tester.pumpAndSettle();
    expect(riwayahs.current, Riwayah.warsh);
    // تُغلق الورقة، ويظهر الاختيار في الإعدادات.
    expect(find.text('حفص عن عاصم'), findsNothing);
    expect(find.text('ورش عن نافع'), findsOneWidget);

    await open();
    expect(find.byTooltip('حذف من الجهاز'), findsNothing);
    await tester.tap(find.text('حفص عن عاصم').last);
    await tester.pumpAndSettle();
    await open();
    await tester.ensureVisible(find.byTooltip('حذف من الجهاز'));
    await tester.tap(find.byTooltip('حذف من الجهاز'));
    await tester.pumpAndSettle();
    expect(riwayahs.isStored(Riwayah.warsh), isFalse);
    expect(tool(Riwayah.warsh, 'تنزيل'), findsOneWidget);
  });

  testWidgets('قسم الاستماع يذكر رواية قارئه', (tester) async {
    await pumpApp(tester);
    await openTab(tester, AppTab.listening);
    expect(find.textContaining('ورش'), findsNothing);
    (Get.find<QuranRepository>() as FakeQuran).show(Riwayah.warsh);
    await tester.pumpAndSettle();
    expect(find.textContaining('ورش عن نافع'), findsOneWidget);
  });
}
