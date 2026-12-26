import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart' as ql;

import '../data/repositories/settings_repository.dart';
import '../ui/core/material.dart';
import '../ui/core/theme/app_theme.dart';
import 'routes.dart';

class TadabburApp extends StatelessWidget {
  const TadabburApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Get.find<SettingsRepository>();
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => GetMaterialApp(
        title: 'تدبّر',
        debugShowCheckedModeBanner: false,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: materialLocalizations,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
        initialRoute: AppRoutes.shell,
        getPages: AppRoutes.pages,
        builder: (context, child) => MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.3,
          // تنبيهات التطبيق تكفي عن تنبيهات المكتبة.
          child: ql.SnackBarTheme(
            style: const ql.SnackBarStyle(enabled: false),
            child: child!,
          ),
        ),
      ),
    );
  }
}
