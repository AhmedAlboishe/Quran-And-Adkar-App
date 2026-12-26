import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/content/ayah_quotes.dart';
import 'package:quran/data/repositories/feedback_repository.dart';
import 'package:quran/data/repositories/occasions_repository.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/repositories/reflections_repository.dart';
import 'package:quran/data/repositories/settings_repository.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/domain/models/occasion.dart';
import 'package:quran/domain/models/playback.dart';
import 'package:quran/domain/models/riwayah.dart';
import 'package:quran/domain/models/tasmee.dart';
import 'package:quran/ui/features/dhikr/view_models/dhikr_categories_view_model.dart';
import 'package:quran/ui/features/home/view_models/home_view_model.dart';
import 'package:quran/ui/features/listening/view_models/listening_view_model.dart';
import 'package:quran/ui/features/occasions/view_models/occasions_view_model.dart';
import 'package:quran/ui/features/quran/view_models/quran_index_view_model.dart';
import 'package:quran/ui/features/quran/view_models/reader_view_model.dart';
import 'package:quran/ui/features/quran/view_models/tafsir_view_model.dart';
import 'package:quran/ui/features/quran/view_models/tasmee_view_model.dart';
import 'package:quran/ui/features/settings/view_models/settings_view_model.dart';
import 'package:quran/utils/app_info.dart';
import 'package:quran/utils/arabic_text.dart';
import 'package:quran/utils/clock.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('الرئيسية', () {
    late FakeSharing sharing;

    HomeViewModel home(Clock clock, {FakeQuran? quran}) => HomeViewModel(
          dhikr: dhikrRepository(),
          quran: quran ?? FakeQuran(FakeStore()),
          reflections: ReflectionsRepository(const FixedRandom(0)),
          occasions: OccasionsRepository(),
          sharing: sharing = FakeSharing(),
          haptics: FakeHaptics(),
          clock: clock,
        );

    test('الوقت يحدد التحية والأذكار الحالية', () {
      final morning = home(thursdayMorning);
      expect(morning.period.greeting, 'صبّحك الله بالخير');
      expect(morning.currentAdhkar, DhikrCategory.morning);
      expect(morning.otherAdhkar, DhikrCategory.evening);

      final evening = home(thursdayEvening);
      expect(evening.currentAdhkar, DhikrCategory.evening);
      expect(evening.otherAdhkar, DhikrCategory.morning);
      expect(evening.hijriDate, 'الخميس، ١٥ رجب ١٤٤٨\u00A0هـ');
    });

    test('تذكير الجمعة في يومها فقط', () {
      expect(home(thursdayMorning).isFriday, isFalse);
      expect(home(fridayMorning).isFriday, isTrue);
    });

    test('التسبيح يبدأ من جديد بعد الثالثة', () {
      final viewModel = home(thursdayMorning);
      final counts = [
        for (var i = 0; i < 4; i++) (viewModel..tapTasbih()).tasbihCount,
      ];
      expect(counts, [1, 2, 3, 1]);
      expect((viewModel..resetTasbih()).tasbihCount, 0);
    });

    testWidgets('خط المصحف لا يُعرض قبل تجهيز صفحة الآية', (tester) async {
      final quran = _ReadyQuran();
      final viewModel = home(thursdayMorning, quran: quran);
      expect(viewModel.isAyahReady, isFalse);
      viewModel.onInit();
      await tester.pump();
      expect(
        quran.preparedAyahs.single,
        (viewModel.ayah.surahNumber, viewModel.ayah.ayahNumber),
      );
      expect(viewModel.isAyahReady, isTrue);
      viewModel.onClose();
    });

    test('أرقام كل مقطع تطابق آخر الآيات في نصه', () {
      for (final quote in ayahQuotes) {
        final inText = RegExp('[٠-٩]+')
            .allMatches(quote.text)
            .map((match) => match[0])
            .toList();
        expect(
          inText,
          quote.ayahNumbers.map((number) => number.toArabic()).toList(),
        );
      }
    });

    test('نسخ الآية مع مرجعها', () async {
      final viewModel = home(thursdayMorning);
      await viewModel.copyAyah();
      expect(sharing.copied, contains(ayahQuotes.first.text));
      expect(sharing.copied, endsWith('[${viewModel.ayahReference}]'));
    });
  });

  test('عناوين الأذكار تتبع قاعدة البيانات والوقت', () async {
    final repository = dhikrRepository();
    final viewModel =
        DhikrCategoriesViewModel(repository, clock: thursdayMorning)..onStart();
    await pumpEventQueue();
    expect(viewModel.subtitleOf(DhikrCategory.waking), 'ذكران');
    expect(viewModel.subtitleOf(DhikrCategory.morning), 'وقتها الآن');

    await repository.add(
      category: DhikrCategory.waking,
      text: 'ثالث',
      repetition: 1,
    );
    await pumpEventQueue();
    expect(viewModel.subtitleOf(DhikrCategory.waking), '٣ أذكار');
  });

  group('القارئ', () {
    late FakeQuran quran;
    late FakeSharing sharing;
    late FakeRecitation recitation;
    late FakeAutoScroll scroll;
    late FakeTasmee tasmee;
    late ReaderViewModel reader;

    setUp(() {
      quran = FakeQuran(FakeStore({'last_page': 51}));
      sharing = FakeSharing();
      recitation = FakeRecitation(quran);
      scroll = FakeAutoScroll(quran);
      tasmee = FakeTasmee(quran);
      reader = ReaderViewModel(
        quran: quran,
        recitation: recitation,
        autoScroll: scroll,
        tasmee: tasmee,
        sharing: sharing,
      )..onInit();
    });

    test('يبدأ من آخر صفحة ويحفظ الانتقال', () {
      expect(reader.position.surah.name, 'آل عمران');
      reader.pageChanged(292);
      expect(reader.position.page, 293);
      expect(quran.lastPage, 293);

      reader.openPage(quran.surahs[17].startPage);
      expect(quran.lastPage, 293);
      reader.openAyah(ayah(page: 555));
      expect(reader.position.page, 555);
    });

    test('صفحة ورش توصف بنصها لقارئ الشاشة، وتُقلَّب من دون لمس', () {
      quran.pageAyahs = [ayah(number: 13, riwayah: Riwayah.warsh)];
      expect(reader.spokenPage, isNull);
      quran.show(Riwayah.warsh);
      expect(
        reader.spokenPage,
        'سورة آل عمران، صفحة ٥١\n${quran.pageAyahs.first.text} ١٣',
      );

      reader.turnPage(1);
      expect(quran.lastPage, 52);
      reader
        ..openPage(1)
        ..turnPage(-1);
      expect(quran.lastPage, 1);
      reader
        ..openPage(QuranRepository.pageCount)
        ..turnPage(1);
      expect(quran.lastPage, QuranRepository.pageCount);
    });

    test('الضغط يلغي التحديد أولاً ثم يبدّل الأدوات', () async {
      expect(reader.areControlsVisible, isTrue);
      reader.ayahPressed(ayahModel(surah: 18, number: 24), Offset.zero);
      expect(reader.areControlsVisible, isFalse);
      expect(reader.panel, ReaderPanel.none);
      expect(reader.selectedAyah!.title, 'الكهف، الآية ٢٤');
      await reader.copySelected();
      expect(sharing.copied, '{نص}\n[الكهف، الآية ٢٤]');

      reader.pagePressed();
      expect(reader.selectedAyah, isNull);
      expect(quran.clearedSelections, 1);
      expect(reader.areControlsVisible, isTrue);
      reader.pagePressed();
      expect(reader.areControlsVisible, isFalse);
    });

    test('تقليب الصفحة يخفي الأدوات إلا أثناء التلاوة', () {
      recitation.isPlaying = true;
      reader.pageChanged(52);
      expect(reader.areControlsVisible, isTrue);
      recitation.isPlaying = false;
      reader.pageChanged(53);
      expect(reader.areControlsVisible, isFalse);
    });

    test('الاستماع يبدأ من الآية المحددة ويعيد سبب التعذّر', () async {
      reader.ayahPressed(ayahModel(surah: 18, number: 24), Offset.zero);
      expect(await reader.listen(single: false), MediaOutcome.done);
      expect(recitation.played, [(24, false)]);
      expect(reader.selectedAyah, isNull);
      expect(reader.areControlsVisible, isTrue);

      recitation.outcome = MediaOutcome.offline;
      reader.ayahPressed(ayahModel(surah: 18, number: 25), Offset.zero);
      expect(await reader.listen(single: true), MediaOutcome.offline);
    });

    test('الرجوع ينهي التمرير ثم التسميع قبل الخروج', () async {
      await reader.startAutoScroll();
      expect(reader.panel, ReaderPanel.none);
      expect(reader.canLeave, isFalse);
      scroll.togglePause();
      expect(reader.panel, ReaderPanel.autoScroll);
      reader.leaveMode();
      expect(reader.canLeave, isTrue);

      await recitation.play(1, single: false);
      await reader.startTasmee();
      expect(recitation.isOpen, isFalse);
      expect(reader.panel, ReaderPanel.tasmee);
      expect(reader.areControlsVisible, isFalse);
      reader.leaveMode();
      expect(tasmee.isOn, isFalse);
    });

    test('مغادرة القارئ توقف التمرير والتسميع', () async {
      await reader.startAutoScroll();
      await reader.startTasmee();
      reader.onClose();
      expect((scroll.isActive, tasmee.isOn), (false, false));
    });
  });

  group('أدوات القارئ', () {
    final quran = FakeQuran(FakeStore());

    test('البحث يجد السورة بلا همزة ولا تشكيل', () {
      final index = QuranIndexViewModel(quran)..search('ال عمران');
      expect(index.foundSurahs.single.number, 3);
      index.search('ربنا');
      expect(index.foundAyahs, hasLength(12));
      index.search('ر');
      expect(index.foundAyahs, isEmpty);
      index.search('');
      expect(index.foundSurahs, isEmpty);
    });

    test('الفهرس يعرف بدايات الأجزاء كلها', () {
      final juzs = QuranIndexViewModel(quran).juzs;
      expect(juzs.map((p) => p.juz), List.generate(30, (i) => i + 1));
      expect(juzs.last.surah.name, 'النبأ');
    });

    test('التفسير يتجاهل نصاً تأخر عن آيته', () async {
      final slow = Completer<String?>();
      final tafsir = FakeTafsir(quran, FakeStore())
        ..source =
            (ayah) => ayah.number == 1 ? slow.future : Future.value('الثانية');
      final model = TafsirViewModel(quran: quran, tafsir: tafsir, ayah: ayah())
        ..onInit()
        ..step(1);
      await pumpEventQueue();
      slow.complete('الأولى');
      await pumpEventQueue();
      expect(model.ayah.id, 2);
      expect(model.text, 'الثانية');
      expect(model.isLoading, isFalse);
    });

    test('حجم خط التفسير يقف عند حدّيه', () {
      final tafsir = FakeTafsir(quran, FakeStore());
      final model = TafsirViewModel(quran: quran, tafsir: tafsir, ayah: ayah());
      for (var i = 0; i < 20; i++) {
        model.resize(2);
      }
      expect((model.fontSize, model.canGrow), (34, false));
    });

    test('أول تشغيل للسورة يُستأنف من موضعه وحده', () async {
      final audio = FakeSurahRecitation(quran);
      final model = ListeningViewModel(audio)..onInit();
      await model.toggle();
      await model.toggle();
      await model.play(quran.surahs[0]);
      expect(audio.played, [(63, const Duration(seconds: 90)), (1, null)]);
    });

    test('تلاوة آية في الأثناء لا تضيّع موضع السورة', () async {
      final audio = FakeSurahRecitation(quran);
      final model = ListeningViewModel(audio)..onInit();
      await model.toggle();
      expect(model.resumeFrom, Duration.zero);
      audio
        ..isPlaying = false
        ..isLoaded = false;
      await model.toggle();
      expect(audio.played.last, (63, const Duration(seconds: 90)));
    });

    test('المعلّم يسجّل الآية المختارة، والتقرير يُعرض مرة', () async {
      final repository = FakeTasmee(quran)..mode = TasmeeStyleMode.teacher;
      final recitation = FakeRecitation(quran);
      final model = TasmeeViewModel(
        tasmee: repository,
        recitation: recitation,
        words: FakeWords(quran),
      )..onInit();
      model.stepAyah(1);
      await model.toggleReciter();
      expect(recitation.played, [(2, true)]);
      await model.toggle();
      expect(recitation.isOpen, isFalse);
      expect(repository.recordedAyahs, [1]);
      await model.toggle();
      expect(model.phase, TasmeePhase.idle);

      repository.report = const TasmeeReport(message: 'تم');
      expect(model.takeNewReport(), isNotNull);
      expect(model.takeNewReport(), isNull);
      repository.report = null;
      expect(model.takeNewReport(), isNull);
      repository.report = const TasmeeReport(message: 'تم');
      expect(model.takeNewReport(), isNotNull);
    });
  });

  group('الإعدادات والمناسبات', () {
    test('الوضع الليلي يُحفظ بمفتاحه القديم', () {
      final store = FakeStore();
      final viewModel = SettingsViewModel(
        quran: FakeQuran(FakeStore()),
        settings: SettingsRepository(store),
        occasions: OccasionsRepository(),
        feedback: FeedbackRepository(
          store: store,
          api: FakeFeedbackApi(),
          attachments: FakeAttachments(),
        ),
        clock: thursdayMorning,
      );
      expect(viewModel.isDarkMode, isFalse);
      viewModel.setDarkMode(true);
      expect(viewModel.isDarkMode, isTrue);
      expect(store.values, {'isDarkMode': true});
      expect(viewModel.nextOccasion, 'رمضان بعد ٤٦ يوماً');
    });

    test('رقم الإصدار المعروض هو رقم pubspec', () {
      final version = RegExp(r'^version: ([\d.]+)', multiLine: true)
          .firstMatch(File('pubspec.yaml').readAsStringSync())![1];
      expect(appVersion, version);
    });

    test('المناسبة القادمة لا تتكرر في القائمة', () {
      final viewModel = OccasionsViewModel(
        repository: OccasionsRepository(),
        clock: thursdayMorning,
      );
      expect(viewModel.next.kind, OccasionKind.ramadan);
      expect(viewModel.currentMonth, 7);
      expect(
        [
          for (final year in viewModel.years)
            (year.hijriYear, year.occasions.length)
        ],
        [(1448, 4), (1449, 5)],
      );
    });
  });
}

class _ReadyQuran extends FakeQuran {
  _ReadyQuran() : super(FakeStore());

  @override
  void whenReady(void Function() callback) => callback();
}
