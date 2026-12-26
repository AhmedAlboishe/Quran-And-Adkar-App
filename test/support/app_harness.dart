import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:quran/app/app.dart';
import 'package:quran/data/repositories/auto_scroll_repository.dart';
import 'package:quran/data/repositories/dhikr_repository.dart';
import 'package:quran/data/repositories/feedback_repository.dart';
import 'package:quran/data/repositories/recitation_repository.dart';
import 'package:quran/data/services/attachment_service.dart';
import 'package:quran/data/repositories/surah_recitation_repository.dart';
import 'package:quran/data/repositories/tafsir_repository.dart';
import 'package:quran/data/repositories/tasmee_repository.dart';
import 'package:quran/data/repositories/word_info_repository.dart';
import 'package:quran/data/repositories/occasions_repository.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/repositories/reflections_repository.dart';
import 'package:quran/data/repositories/riwayah_repository.dart';
import 'package:quran/data/repositories/settings_repository.dart';
import 'package:quran/data/services/haptics_service.dart';
import 'package:quran/data/services/sharing_service.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/ui/features/dhikr/view_models/dhikr_categories_view_model.dart';
import 'package:quran/ui/features/home/view_models/home_view_model.dart';
import 'package:quran/ui/features/listening/view_models/listening_view_model.dart';
import 'package:quran/ui/features/quran/view_models/surahs_view_model.dart';
import 'package:quran/ui/features/settings/view_models/settings_view_model.dart';
import 'package:quran/ui/features/shell/view_models/shell_view_model.dart';
import 'package:quran/utils/clock.dart';

import 'fakes.dart';

/// خطوط التطبيق الحقيقية، فقياس النص في الاختبار يطابق الجهاز.
Future<void> loadAppFonts() async {
  const fonts = {
    'ReemKufi': 'ReemKufi.ttf',
    'Ibmp': 'IBMPlexSansArabic-Regular.ttf',
    'Amiri': 'Amiri-Regular.ttf',
    'Uthmani': 'uthmanic_hafs_v22.ttf',
    'SuraNames': 'sura_juza_names.ttf',
    'AllahNames': 'AllahNames3-4BZn9.ttf',
  };
  for (final MapEntry(key: family, value: file) in fonts.entries) {
    final bytes = File('assets/fonts/$file').readAsBytes();
    await (FontLoader(family)..addFont(bytes.then(ByteData.sublistView)))
        .load();
  }
}

/// يشغّل التطبيق كاملاً فوق خدمات بديلة.
Future<void> pumpApp(
  WidgetTester tester, {
  Size size = const Size(393, 852),
  double textScale = 1,
  bool dark = false,
  int contentIndex = 0,
  int lastPage = 293,
  Clock clock = thursdayMorning,
  FakeFeedbackApi? feedbackApi,
  Map<String, Object> stored = const {},
  Map<DhikrCategory, List<(String, int)>> seed = wakingSeed,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3
    ..padding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3)
    ..viewPadding = const FakeViewPadding(top: 59 * 3, bottom: 34 * 3);
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final store = FakeStore({
    'isDarkMode': dark,
    'last_page': lastPage,
    ...stored,
  });
  final attachments = FakeAttachments();
  final feedback = FeedbackRepository(
    store: store,
    api: feedbackApi ?? FakeFeedbackApi(),
    attachments: attachments,
    clock: clock,
  );
  final occasions = OccasionsRepository();
  final dhikr = dhikrRepository(seed: seed, store: store);
  final settings = SettingsRepository(store);
  final quran = FakeQuran(store);
  final sharing = FakeSharing();
  final haptics = FakeHaptics();

  Get
    ..reset()
    ..put<DhikrRepository>(dhikr)
    ..put<SettingsRepository>(settings)
    ..put<QuranRepository>(quran)
    ..put<RiwayahRepository>(FakeRiwayahs(quran))
    ..put<RecitationRepository>(FakeRecitation(quran))
    ..put<SurahRecitationRepository>(FakeSurahRecitation(quran))
    ..put<AutoScrollRepository>(FakeAutoScroll(quran))
    ..put<TasmeeRepository>(FakeTasmee(quran))
    ..put<TafsirRepository>(FakeTafsir(quran, store))
    ..put<WordInfoRepository>(FakeWords(quran))
    ..put<OccasionsRepository>(occasions)
    ..put<AttachmentService>(attachments)
    ..put<FeedbackRepository>(feedback)
    ..put<SharingService>(sharing)
    ..put<HapticsService>(haptics)
    ..put(ShellViewModel(updates: FakeUpdates()))
    ..put(
      HomeViewModel(
        dhikr: dhikr,
        quran: quran,
        reflections: ReflectionsRepository(FixedRandom(contentIndex)),
        occasions: occasions,
        sharing: sharing,
        haptics: haptics,
        clock: clock,
      ),
    )
    ..put(SurahsViewModel(quran))
    ..put(ListeningViewModel(Get.find()))
    ..put(DhikrCategoriesViewModel(dhikr, clock: clock))
    ..put(
      SettingsViewModel(
        settings: settings,
        quran: quran,
        occasions: occasions,
        feedback: feedback,
        clock: clock,
      ),
    );
  await tester.pumpWidget(const TadabburApp());
  await tester.pumpAndSettle();
}

Future<void> openTab(WidgetTester tester, AppTab tab) async {
  await tester.tap(find.text(tab.label).last);
  await tester.pumpAndSettle();
}
