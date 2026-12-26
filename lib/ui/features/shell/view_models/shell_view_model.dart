import 'package:get/get.dart';

import '../../../../data/services/app_update_service.dart';

enum AppTab {
  today('اليوم', 'home'),
  mushaf('المصحف', 'mushaf'),
  listening('الاستماع', 'headphones'),
  adhkar('الأذكار', 'beads'),
  settings('الإعدادات', 'settings');

  const AppTab(this.label, this.icon);

  final String label;
  final String icon;
}

class ShellViewModel extends GetxController {
  ShellViewModel({required AppUpdateService updates}) : _updates = updates;

  final AppUpdateService _updates;

  AppTab _tab = AppTab.today;
  AppTab get tab => _tab;

  @override
  void onReady() {
    super.onReady();
    _updates.checkForUpdate();
  }

  void select(AppTab tab) {
    if (tab == _tab) return;
    _tab = tab;
    update();
  }
}
