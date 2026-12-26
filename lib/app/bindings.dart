import 'package:get/get.dart';

import '../data/repositories/auto_scroll_repository.dart';
import '../data/repositories/dhikr_repository.dart';
import '../data/repositories/feedback_repository.dart';
import '../data/repositories/occasions_repository.dart';
import '../data/repositories/quran_repository.dart';
import '../data/repositories/recitation_repository.dart';
import '../data/repositories/reflections_repository.dart';
import '../data/repositories/riwayah_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/surah_recitation_repository.dart';
import '../data/repositories/tafsir_repository.dart';
import '../data/repositories/tasmee_repository.dart';
import '../data/repositories/word_info_repository.dart';
import '../data/services/app_update_service.dart';
import '../data/services/attachment_service.dart';
import '../data/services/database_service.dart';
import '../data/services/feedback_api.dart';
import '../data/services/haptics_service.dart';
import '../data/services/key_value_store.dart';
import '../data/services/network_status.dart';
import '../data/services/sharing_service.dart';
import '../ui/features/dhikr/view_models/dhikr_categories_view_model.dart';
import '../ui/features/home/view_models/home_view_model.dart';
import '../ui/features/listening/view_models/listening_view_model.dart';
import '../ui/features/quran/view_models/surahs_view_model.dart';
import '../ui/features/settings/view_models/settings_view_model.dart';
import '../ui/features/shell/view_models/shell_view_model.dart';

/// يركّب طبقات التطبيق: الخدمات، ثم المستودعات، ثم نماذج عرض التبويبات.
/// نماذج عرض الصفحات الفرعية تُنشأ مع مساراتها في routes.dart.
class AppBindings extends Bindings {
  @override
  void dependencies() {
    final store = Get.put(KeyValueStore(), permanent: true);
    Get
      ..put(HapticsService(), permanent: true)
      ..put(SharingService(), permanent: true)
      ..put(DhikrRepository(DatabaseService(), store), permanent: true)
      ..put(SettingsRepository(store), permanent: true)
      ..put(QuranRepository(store)..initialize(), permanent: true)
      ..put(RiwayahRepository(Get.find()), permanent: true)
      ..put(RecitationRepository(Get.find()), permanent: true)
      ..put(SurahRecitationRepository(Get.find()), permanent: true)
      ..put(AutoScrollRepository(Get.find()), permanent: true)
      ..put(TasmeeRepository(Get.find()), permanent: true)
      ..put(TafsirRepository(Get.find(), store), permanent: true)
      ..put(WordInfoRepository(Get.find()), permanent: true)
      ..put(ReflectionsRepository(), permanent: true)
      ..put(OccasionsRepository(), permanent: true)
      ..put(AttachmentService(), permanent: true)
      ..put(
        FeedbackRepository(
          store: store,
          api: FeedbackApi(),
          attachments: Get.find(),
        )..start(const NetworkStatus().connected),
        permanent: true,
      )
      ..put(ShellViewModel(updates: AppUpdateService()), permanent: true)
      ..put(
        HomeViewModel(
          dhikr: Get.find(),
          quran: Get.find(),
          reflections: Get.find(),
          occasions: Get.find(),
          sharing: Get.find(),
          haptics: Get.find(),
        ),
        permanent: true,
      )
      ..put(SurahsViewModel(Get.find()), permanent: true)
      ..put(ListeningViewModel(Get.find()), permanent: true)
      ..put(DhikrCategoriesViewModel(Get.find()), permanent: true)
      ..put(
        SettingsViewModel(
          settings: Get.find(),
          quran: Get.find(),
          occasions: Get.find(),
          feedback: Get.find(),
        ),
        permanent: true,
      );
  }
}
