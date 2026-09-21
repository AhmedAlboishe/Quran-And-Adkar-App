import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:quran_library/quran.dart';

import '../../theme.dart';
import 'controllers/last_read_services.dart';

class QuranScreen extends StatelessWidget {
  QuranScreen({
    super.key,
  });
  final QuranController lastReadService = Get.find();
  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(useMaterial3: false),
      child: QuranLibraryScreen(
        parentContext: context,
        onPageChanged: (pageNumber) {
          lastReadService.updateLastPageWidget();
        },
        isDark: Get.isDarkMode,
        downloadFontsDialogStyle: DownloadFontsDialogStyle(
          dividerColor: c3,
          linearProgressBackgroundColor: c3.withValues(alpha: .2),
          linearProgressColor: c2,
          downloadButtonBackgroundColor: Get.isDarkMode ? c2 : c3,
          iconColor: Get.isDarkMode ? c2 : c3,
        ),
      ),
    );
  }
}
