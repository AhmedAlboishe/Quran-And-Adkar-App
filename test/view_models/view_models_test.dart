import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/content/ayah_quotes.dart';
import 'package:quran/data/repositories/occasions_repository.dart';
import 'package:quran/data/repositories/reflections_repository.dart';
import 'package:quran/data/repositories/settings_repository.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/domain/models/occasion.dart';
import 'package:quran/domain/models/surah.dart';
import 'package:quran/ui/features/dhikr/view_models/dhikr_categories_view_model.dart';
import 'package:quran/ui/features/home/view_models/home_view_model.dart';
import 'package:quran/ui/features/occasions/view_models/occasions_view_model.dart';
import 'package:quran/ui/features/quran/view_models/reader_view_model.dart';
import 'package:quran/ui/features/settings/view_models/settings_view_model.dart';
import 'package:quran/utils/clock.dart';

import '../support/fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('الرئيسية', () {
    late FakeSharing sharing;

    HomeViewModel home(Clock clock) => HomeViewModel(
          dhikr: dhikrRepository(),
          quran: FakeQuran(FakeStore()),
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
    late ReaderViewModel reader;

    setUp(() {
      quran = FakeQuran(FakeStore({'last_page': 51}));
      sharing = FakeSharing();
      reader = ReaderViewModel(quran: quran, sharing: sharing);
    });

    test('يبدأ من آخر صفحة ويحفظ الانتقال', () {
      expect(reader.position.surah.name, 'آل عمران');
      reader.pageChanged(292);
      expect(reader.position.page, 293);
      expect(quran.lastPage, 293);

      final Surah kahf = reader.surahs[17];
      reader.jumpTo(kahf);
      expect(quran.lastPage, kahf.startPage);
    });

    test('الضغط يلغي التحديد أولاً ثم يُظهر الأدوات', () async {
      reader.select(ayahModel(surah: 18, number: 24));
      expect(reader.selectedTitle, 'الكهف، الآية ٢٤');
      await reader.copySelected();
      expect(sharing.copied, '{نص}\n[الكهف، الآية ٢٤]');

      reader.pagePressed();
      expect(reader.selectedAyah, isNull);
      expect((quran.clearedSelections, quran.controlToggles), (1, 0));
      reader.pagePressed();
      expect(quran.controlToggles, 1);
    });
  });

  group('الإعدادات والمناسبات', () {
    test('الوضع الليلي يُحفظ بمفتاحه القديم', () {
      final store = FakeStore();
      final viewModel = SettingsViewModel(
        settings: SettingsRepository(store),
        occasions: OccasionsRepository(),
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
      expect(SettingsViewModel.appVersion, version);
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
