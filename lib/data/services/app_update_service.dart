import 'dart:developer';

import 'package:flutter/foundation.dart';
import 'package:in_app_update/in_app_update.dart';

/// تحديث متجر Google Play من داخل التطبيق، ولا نظير له في iOS.
class AppUpdateService {
  Future<void> checkForUpdate() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.flexibleUpdateAllowed) {
        await InAppUpdate.startFlexibleUpdate();
      }
    } catch (error, stackTrace) {
      // يفشل الفحص طبيعياً دون إنترنت أو خارج المتجر، فلا يُزعج به المستخدم.
      log('تعذّر فحص التحديث', error: error, stackTrace: stackTrace);
    }
  }
}
