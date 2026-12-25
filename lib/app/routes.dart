import 'package:get/get.dart';

import '../domain/models/dhikr_category.dart';
import '../ui/features/dhikr/view_models/dhikr_session_view_model.dart';
import '../ui/features/dhikr/views/dhikr_session_screen.dart';
import '../ui/features/occasions/view_models/occasions_view_model.dart';
import '../ui/features/occasions/views/occasions_screen.dart';
import '../ui/features/quran/view_models/reader_view_model.dart';
import '../ui/features/quran/views/reader_screen.dart';
import '../ui/features/shell/views/shell_screen.dart';

abstract final class AppRoutes {
  static const shell = '/';
  static const reader = '/reader';
  static const dhikr = '/dhikr';
  static const occasions = '/occasions';

  static final pages = [
    GetPage<void>(name: shell, page: () => const ShellScreen()),
    GetPage<void>(
      name: reader,
      page: () => const ReaderScreen(),
      binding: BindingsBuilder.put(
        () => ReaderViewModel(quran: Get.find(), sharing: Get.find()),
      ),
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
  ];

  static Future<void>? openReader() => Get.toNamed<void>(reader);

  static Future<void>? openDhikr(DhikrCategory category) =>
      Get.toNamed<void>(dhikr, arguments: category);

  static Future<void>? openOccasions() => Get.toNamed<void>(occasions);
}
