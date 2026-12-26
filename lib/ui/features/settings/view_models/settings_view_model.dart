import 'package:get/get.dart';

import '../../../../data/repositories/feedback_repository.dart';
import '../../../../data/repositories/occasions_repository.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../utils/app_info.dart';
import '../../../../utils/arabic_text.dart';
import '../../../../utils/clock.dart';

class SettingsViewModel extends GetxController {
  SettingsViewModel({
    required SettingsRepository settings,
    required OccasionsRepository occasions,
    required FeedbackRepository feedback,
    Clock clock = DateTime.now,
  })  : _settings = settings,
        _occasions = occasions,
        _feedback = feedback,
        _clock = clock;

  final SettingsRepository _settings;
  final OccasionsRepository _occasions;
  final FeedbackRepository _feedback;
  final Clock _clock;

  bool get isDarkMode => _settings.isDarkMode;

  /// «رمضان بعد ٤٦ يوماً»
  String get nextOccasion {
    final next = _occasions.next(_clock());
    return '${next.kind.title} ${daysUntilPhrase(next.daysUntil)}';
  }

  bool get hasNewReply => _feedback.hasUnread;

  String get version => appVersion.toArabicDigits();

  @override
  void onInit() {
    super.onInit();
    _settings.addListener(update);
    _feedback.addListener(update);
  }

  @override
  void onClose() {
    _settings.removeListener(update);
    _feedback.removeListener(update);
    super.onClose();
  }

  void setDarkMode(bool value) => _settings.setDarkMode(value);
}
