import 'package:get/get.dart';

import '../domain/models/dhikr_category.dart';
import '../ui/features/dhikr/view_models/dhikr_session_view_model.dart';
import '../ui/features/dhikr/views/dhikr_session_screen.dart';
import '../ui/features/feedback/view_models/feedback_note_view_model.dart';
import '../ui/features/feedback/view_models/feedback_view_model.dart';
import '../ui/features/feedback/views/feedback_note_screen.dart';
import '../ui/features/feedback/views/feedback_screen.dart';
import '../ui/features/occasions/view_models/occasions_view_model.dart';
import '../ui/features/occasions/views/occasions_screen.dart';
import '../ui/features/quran/view_models/auto_scroll_view_model.dart';
import '../ui/features/quran/view_models/player_view_model.dart';
import '../ui/features/quran/view_models/reader_view_model.dart';
import '../ui/features/quran/view_models/tasmee_view_model.dart';
import '../ui/features/quran/views/reader_screen.dart';
import '../ui/features/shell/views/shell_screen.dart';

abstract final class AppRoutes {
  static const shell = '/';
  static const reader = '/reader';
  static const dhikr = '/dhikr';
  static const occasions = '/occasions';
  static const feedback = '/feedback';
  static const feedbackNote = '/feedback/note';

  static final pages = [
    GetPage<void>(name: shell, page: () => const ShellScreen()),
    GetPage<void>(
      name: reader,
      page: () => const ReaderScreen(),
      binding: BindingsBuilder(() {
        Get
          ..put(
            ReaderViewModel(
              quran: Get.find(),
              recitation: Get.find(),
              autoScroll: Get.find(),
              tasmee: Get.find(),
              sharing: Get.find(),
            ),
          )
          ..put(PlayerViewModel(quran: Get.find(), recitation: Get.find()))
          ..put(AutoScrollViewModel(Get.find()))
          ..put(
            TasmeeViewModel(
              tasmee: Get.find(),
              recitation: Get.find(),
              words: Get.find(),
            ),
          );
      }),
    ),
    GetPage<void>(
      name: dhikr,
      page: () => const DhikrSessionScreen(),
      binding: BindingsBuilder.put(
        () => DhikrSessionViewModel(
          category: Get.arguments as DhikrCategory,
          repository: Get.find(),
          haptics: Get.find(),
        ),
      ),
    ),
    GetPage<void>(
      name: occasions,
      page: () => const OccasionsScreen(),
      binding: BindingsBuilder.put(
        () => OccasionsViewModel(repository: Get.find()),
      ),
    ),
    GetPage<void>(
      name: feedback,
      page: () => const FeedbackScreen(),
      binding: BindingsBuilder.put(
        () => FeedbackViewModel(
          repository: Get.find(),
          attachments: Get.find(),
        ),
      ),
    ),
    GetPage<void>(
      name: feedbackNote,
      page: () => const FeedbackNoteScreen(),
      binding: BindingsBuilder.put(
        () => FeedbackNoteViewModel(
          repository: Get.find(),
          token: Get.arguments as String,
        ),
      ),
    ),
  ];

  static Future<void>? openReader() => Get.toNamed<void>(reader);

  static Future<void>? openDhikr(DhikrCategory category) =>
      Get.toNamed<void>(dhikr, arguments: category);

  static Future<void>? openOccasions() => Get.toNamed<void>(occasions);

  static Future<void>? openFeedback() => Get.toNamed<void>(feedback);

  static Future<void>? openFeedbackNote(String token) =>
      Get.toNamed<void>(feedbackNote, arguments: token);
}
