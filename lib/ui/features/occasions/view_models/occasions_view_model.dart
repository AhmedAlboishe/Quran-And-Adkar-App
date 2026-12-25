import 'package:get/get.dart';

import '../../../../data/repositories/occasions_repository.dart';
import '../../../../domain/models/occasion.dart';
import '../../../../utils/clock.dart';

typedef OccasionYear = ({int hijriYear, List<Occasion> occasions});

class OccasionsViewModel extends GetxController {
  OccasionsViewModel({
    required OccasionsRepository repository,
    Clock clock = DateTime.now,
  }) : this._(repository, clock());

  OccasionsViewModel._(OccasionsRepository repository, DateTime today)
      : currentMonth = repository.hijriDay(today).month,
        next = repository.next(today),
        _all = repository.around(today);

  final int currentMonth;
  final Occasion next;
  final List<Occasion> _all;

  /// المناسبة القادمة في ترويسة الصفحة، فلا تتكرر في القائمة.
  List<OccasionYear> get years {
    final rest = _all.where((o) => o.date != next.date);
    return [
      for (final year in {for (final o in _all) o.hijriYear})
        (
          hijriYear: year,
          occasions: rest.where((o) => o.hijriYear == year).toList(),
        ),
    ];
  }
}
