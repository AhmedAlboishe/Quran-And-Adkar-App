import 'package:quran/ui/core/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran/app/routes.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/repositories/recitation_repository.dart';
import 'package:quran/data/repositories/tasmee_repository.dart';
import 'package:quran/data/services/sharing_service.dart';
import 'package:quran/domain/models/ayah_mark.dart';
import 'package:quran/domain/models/playback.dart';
import 'package:quran/domain/models/reading_ribbon.dart';
import 'package:quran/domain/models/surah_intro.dart';
import 'package:quran/domain/models/tasmee.dart';
import 'package:quran/ui/core/widgets/app_sheet.dart';
import 'package:quran/ui/features/quran/view_models/reader_view_model.dart';
import 'package:quran/ui/features/quran/widgets/auto_scroll_panel.dart';
import 'package:quran/ui/features/quran/widgets/ayah_downloads_sheet.dart';
import 'package:quran/ui/features/quran/widgets/ayah_star_menu.dart';
import 'package:quran/ui/features/quran/widgets/player_panel.dart';
import 'package:quran/ui/features/quran/widgets/quran_index_sheet.dart';
import 'package:quran/ui/features/quran/widgets/reader_settings_sheet.dart';
import 'package:quran/ui/features/quran/widgets/surah_intro_sheet.dart';
import 'package:quran/ui/features/quran/widgets/tafsir_sheet.dart';
import 'package:quran/ui/features/quran/widgets/tasmee_sheets.dart';
import 'package:quran/ui/features/quran/widgets/words_sheet.dart';
import 'package:quran/ui/features/shell/view_models/shell_view_model.dart';

import '../support/app_harness.dart';
import '../support/fakes.dart';

const _sizes = {
  'هاتف صغير': Size(320, 568),
  'هاتف': Size(393, 852),
  'أفقي': Size(852, 393),
};

BuildContext get _context => Get.context!;

/// يفتح القارئ. المصحف غير محمّل في الاختبار، فمؤشر التحميل لا يستقر.
Future<void> _openReader(WidgetTester tester) async {
  AppRoutes.openReader();
  await tester.pump();
  await tester.pump(const Duration(seconds: 1));
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _close(WidgetTester tester) async {
  Get.back<void>();
  await _settle(tester);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text).hitTestable().last);
  await _settle(tester);
}

void main() {
  setUpAll(loadAppFonts);

  // أي تجاوز للحدود يُفشل الاختبار من تلقاء نفسه.
  for (final MapEntry(key: name, value: size) in _sizes.entries) {
    testWidgets('أدوات القارئ كلها: $name', (tester) async {
      await pumpApp(
        tester,
        size: size,
        textScale: 1.3,
        dark: size.width == 393,
        lastPage: 555,
      );
      final quran = Get.find<QuranRepository>() as FakeQuran;
      quran.marked.add(
        AyahMark(id: 1, ribbon: ReadingRibbon.values.first, ayah: ayah()),
      );
      await _openReader(tester);
      expect(find.byTooltip('الفهرس والبحث').hitTestable(), findsOneWidget);

      showQuranIndex(_context);
      await _settle(tester);
      for (final tab in ['الأجزاء', 'العلامات', 'البحث']) {
        await _tapText(tester, tab);
      }
      await tester.enterText(find.byType(TextField), 'ربنا');
      await tester.pump(const Duration(milliseconds: 300));
      await _settle(tester);
      expect(find.textContaining('المنافقون، الآية'), findsWidgets);
      await _close(tester);

      showTafsir(_context, ayah());
      await _settle(tester);
      expect(find.text('المنافقون، الآية ١'), findsOneWidget);
      await tester.tap(find.byTooltip('الآية التالية').hitTestable());
      await _settle(tester);
      expect(find.text('المنافقون، الآية ٢'), findsOneWidget);
      await _tapText(tester, 'أحكام التجويد');
      expect(find.text('تنزيل الأحكام'), findsOneWidget);
      await _tapText(tester, 'التفسير');
      await _tapText(tester, 'تيسير الكريم الرحمن في تفسير كلام المنان');
      expect(find.text('كتب التفسير'), findsOneWidget);
      await _close(tester);
      await _close(tester);

      showSurahIntro(
        _context,
        quran.surahs[17],
        SurahIntro(
          names: 'سورة الكهف. ' * 60,
          namesSource: 'الإتقان',
          about: 'مكية في قول الجميع. ' * 60,
          aboutSource: 'فتح القدير',
        ),
      );
      await _settle(tester);
      expect(find.text('المصدر: الإتقان'), findsOneWidget);
      await _tapText(tester, 'عن السورة');
      expect(find.text('المصدر: فتح القدير'), findsOneWidget);
      await _close(tester);

      showWords(_context, ayah());
      await _settle(tester);
      expect(find.text('حَسَنَةٗ'), findsOneWidget);
      await _tapText(tester, 'الإعراب');
      await _tapText(tester, 'تنزيل');
      expect(find.text('حَسَنَةٗ'), findsOneWidget);
      await _close(tester);

      for (final open in [
        showReaderSettings,
        showTajweedColors,
        showAyahDownloads,
        showTasmeeSettings,
      ]) {
        open(_context);
        await _settle(tester);
        await tester.drag(
          find.byType(Scrollable).hitTestable().last,
          const Offset(0, -900),
        );
        await _settle(tester);
        await _close(tester);
      }

      showTasmeeReport(
        _context,
        const TasmeeReport(
          message: '',
          mistakes: [
            TasmeeMistake(
              kind: MistakeKind.vowels,
              word: 'ٱلۡمُنَٰفِقُونَ',
              description: 'ضمة بدل فتحة',
              place: 'المنافقون، الآية ١',
            ),
          ],
        ),
      );
      await _settle(tester);
      expect(find.text('تشكيل: ١'), findsOneWidget);
      await _close(tester);
    });

    testWidgets('ألواح القارئ: $name', (tester) async {
      await pumpApp(tester, size: size, textScale: 1.3, lastPage: 555);
      final recitation = Get.find<RecitationRepository>() as FakeRecitation;
      final tasmee = Get.find<TasmeeRepository>() as FakeTasmee;
      await _openReader(tester);

      Future<void> panel(Widget child) async {
        showAppSheet<void>(_context, builder: (_) => child);
        await _settle(tester);
      }

      await panel(const PlayerPanel());
      expect(find.text('الاستماع إلى الصفحة'), findsOneWidget);
      await recitation.play(1, single: false);
      await _settle(tester);
      expect(find.text('المنافقون، الآية ١'), findsOneWidget);
      expect(find.text('١:٠٥'), findsOneWidget);
      await tester.tap(find.byTooltip('إنهاء الاستماع'));
      await _settle(tester);
      expect(recitation.isOpen, isFalse);
      await _close(tester);

      await panel(const AutoScrollPanel());
      await _close(tester);

      tasmee.changed(() {
        tasmee
          ..isOn = true
          ..isModelReady = false;
      });
      await _settle(tester);
      expect(find.textContaining('٧٣ ميغابايت'), findsOneWidget);
      tasmee.changed(() => tasmee.isDownloadingModel = true);
      await _settle(tester);
      tasmee.changed(() {
        tasmee
          ..isDownloadingModel = false
          ..isModelReady = true
          ..mode = TasmeeStyleMode.teacher;
      });
      await _settle(tester);
      await _tapText(tester, 'اقرأها الآن');
      expect(find.text('إنهاء ومراجعة'), findsOneWidget);

      tasmee.changed(() {
        tasmee
          ..phase = TasmeePhase.paused
          ..correction = WordCorrection(
            ayah: ayah(),
            number: 1,
            word: 'حَسَنَةٗ',
            previousWord: 'ٱلدُّنۡيَا',
            kind: MistakeKind.vowels,
            expected: 'فتحة',
            heard: 'ضمة',
          );
      });
      await _settle(tester);
      expect(find.text('تجاوز الكلمة'), findsOneWidget);
      tasmee.changed(() => tasmee.isWordRight = true);
      await tester.pump(const Duration(seconds: 1));
      await _settle(tester);
      expect(find.text('تجاوز الكلمة'), findsNothing);
      expect(tasmee.correction, isNull);

      tasmee.changed(() {
        tasmee
          ..phase = TasmeePhase.idle
          ..report = const TasmeeReport(message: 'قراءة صحيحة، بلا أخطاء');
      });
      await _settle(tester);
      expect(find.text('نتيجة التسميع'), findsOneWidget);
    });

    testWidgets('قائمة الآية: $name', (tester) async {
      await pumpApp(
        tester,
        size: size,
        textScale: 1.3,
        dark: size.width == 393,
        lastPage: 555,
      );
      final quran = Get.find<QuranRepository>() as FakeQuran;
      final recitation = Get.find<RecitationRepository>() as FakeRecitation;
      final sharing = Get.find<SharingService>() as FakeSharing;
      await _openReader(tester);
      final reader = Get.find<ReaderViewModel>();
      final menu = find.byType(AyahStarMenu);

      Future<void> press(Offset at) async {
        reader.ayahPressed(ayahModel(surah: 18, number: 24), at);
        await _settle(tester);
        expect(menu, findsOneWidget);
      }

      // يبقى الخاتم داخل الشاشة ولا يغطي موضع الإصبع.
      for (final at in [
        const Offset(10, 70),
        size.center(Offset.zero),
        size.bottomRight(const Offset(-10, -40)),
      ]) {
        await press(at);
        final star = tester.getRect(find.byKey(AyahStarMenu.starKey));
        expect((Offset.zero & size).expandToInclude(star), Offset.zero & size);
        if (at != size.center(Offset.zero)) expect(star.contains(at), isFalse);
        reader.clearSelection();
        await _settle(tester);
        expect(menu, findsNothing);
      }

      await press(const Offset(10, 70));
      await tester.tap(find.byTooltip('علامة خضراء'));
      await _settle(tester);
      expect(reader.ribbons, {ReadingRibbon.green});
      expect(quran.marked, hasLength(1));

      await _tapText(tester, 'استماع');
      expect(recitation.played.last, (24, true));
      expect(menu, findsNothing);

      await press(const Offset(10, 70));
      await _tapText(tester, 'متتابع');
      expect(recitation.played.last, (24, false));

      await press(const Offset(10, 70));
      await _tapText(tester, 'نسخ');
      expect(sharing.copied, contains('الكهف، الآية ٢٤'));
      expect(menu, findsNothing);

      await press(const Offset(10, 70));
      await _tapText(tester, 'الكلمات');
      expect(menu, findsNothing);
      expect(find.text('الإعراب'), findsOneWidget);
      await _close(tester);

      await press(const Offset(10, 70));
      await _tapText(tester, 'تفسير');
      expect(find.text('الكهف، الآية ٢٤'), findsOneWidget);
      await _close(tester);

      // لمس ما حول الخاتم يغلقه.
      await press(const Offset(10, 70));
      await tester.tapAt(size.bottomLeft(const Offset(2, -2)));
      await _settle(tester);
      expect(menu, findsNothing);
      expect(reader.selectedAyah, isNull);
    });

    testWidgets('قسم الاستماع: $name', (tester) async {
      await pumpApp(tester, size: size, textScale: 1.3);
      await openTab(tester, AppTab.listening);
      expect(find.text('١:٣٠'), findsOneWidget);
      await tester.tap(find.byTooltip('تشغيل').first);
      await tester.pumpAndSettle();
      expect(find.byTooltip('إيقاف مؤقت'), findsOneWidget);
    });
  }

  testWidgets('سلايدر حجم الخط في إعدادات القراءة', (tester) async {
    await pumpApp(tester);
    final quran = Get.find<QuranRepository>() as FakeQuran;
    await _openReader(tester);
    showReaderSettings(_context);
    await _settle(tester);

    final slider = find.bySemanticsLabel('حجم الخط').last;
    expect(find.text('صفحة المصحف'), findsOneWidget);

    // أكبر الخط في اليسار، والاختيار يُحفظ عند رفع الإصبع.
    await tester.drag(slider, const Offset(-600, 0));
    await _settle(tester);
    expect(quran.textSizeStep, QuranRepository.textSizeSteps);
    expect(quran.savedTextSize, QuranRepository.textSizeSteps);
    expect(find.text('٣٩٠٪'), findsOneWidget);

    await tester.drag(slider, const Offset(600, 0));
    await _settle(tester);
    expect(quran.savedTextSize, 0);
    expect(find.text('صفحة المصحف'), findsOneWidget);
  });

  testWidgets('السورة غير المسجلة عند القارئ يُنبَّه إليها', (tester) async {
    await pumpApp(tester);
    await _openReader(tester);
    (Get.find<QuranRepository>() as FakeQuran).pageAyahs = [ayah()];
    (Get.find<RecitationRepository>() as FakeRecitation).outcome =
        MediaOutcome.unrecorded;
    showAppSheet<void>(_context, builder: (_) => const PlayerPanel());
    await _settle(tester);
    await tester.tap(find.byTooltip('تشغيل').hitTestable());
    await _settle(tester);
    expect(find.text('لا تسجيل لهذه السورة بصوت هذا القارئ'), findsOneWidget);
  });

  testWidgets('تعذّر الشبكة يُقال بالعربية', (tester) async {
    await pumpApp(tester);
    await _openReader(tester);
    showWords(_context, ayah());
    await _settle(tester);
    await tester.tap(find.byTooltip('نطق الكلمة').first);
    await _settle(tester);
    expect(find.text('لا يوجد اتصال بالإنترنت'), findsOneWidget);
  });
}
