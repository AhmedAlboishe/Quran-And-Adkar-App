import 'package:get/get.dart';

import '../../../../data/repositories/dhikr_repository.dart';
import '../../../../domain/models/day_period.dart';
import '../../../../domain/models/dhikr_category.dart';
import '../../../../utils/arabic_text.dart';
import '../../../../utils/clock.dart';

class DhikrCategoriesViewModel extends GetxController {
  DhikrCategoriesViewModel(this._repository, {Clock clock = DateTime.now})
      : _clock = clock;

  final DhikrRepository _repository;
  final Clock _clock;

  Map<DhikrCategory, int> _counts = const {};

  String get totalRead => _repository.totalRead.toArabic(grouped: true);

  /// «٣١ ذكراً، وقتها الآن»
  String subtitleOf(DhikrCategory category) => [
        if (_counts[category] case final count?) ArabicNoun.dhikr.count(count),
        if (DayPeriod.at(_clock()).adhkar == category) 'وقتها الآن',
      ].join('، ');

  @override
  void onInit() {
    super.onInit();
    _repository.addListener(_load);
    _load();
  }

  @override
  void onClose() {
    _repository.removeListener(_load);
    super.onClose();
  }

  Future<void> _load() async {
    _counts = await _repository.countByCategory();
    update();
  }
}
