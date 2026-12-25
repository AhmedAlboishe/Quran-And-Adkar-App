import 'package:get/get.dart';

import '../../../../data/repositories/occasions_repository.dart';
import '../../../../data/repositories/settings_repository.dart';
import '../../../../utils/arabic_text.dart';
import '../../../../utils/clock.dart';

class SettingsViewModel extends GetxController {
  SettingsViewModel({
    required SettingsRepository settings,
    required OccasionsRepository occasions,
    Clock clock = DateTime.now,
  })  : _settings = settings,
        _occasions = occasions,
        _clock = clock;

  /// يطابق رقم الإصدار في pubspec.yaml، ويتحقق اختبار من ذلك.
  static const appVersion = '1.6.0';

  final SettingsRepository _settings;
  final OccasionsRepository _occasions;
  final Clock _clock;

  bool get isDarkMode => _settings.isDarkMode;

  /// «رمضان بعد ٤٦ يوماً»
  String get nextOccasion {
    final next = _occasions.next(_clock());
    return '${next.kind.title} ${daysUntilPhrase(next.daysUntil)}';
  }

  String get version => appVersion.toArabicDigits();

  @override
  void onInit() {
    super.onInit();
    _settings.addListener(update);
  }

  @override
  void onClose() {
    _settings.removeListener(update);
    super.onClose();
  }

  void setDarkMode(bool value) => _settings.setDarkMode(value);
}
