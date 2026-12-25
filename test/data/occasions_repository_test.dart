import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/repositories/occasions_repository.dart';
import 'package:quran/domain/models/occasion.dart';

import '../support/fakes.dart';

void main() {
  final repository = OccasionsRepository();

  test('اليوم الهجري بتقويم أم القرى', () {
    final day = repository.hijriDay(thursdayMorning());
    expect((day.year, day.month, day.day), (1448, 7, 15));
  });

  test('تواريخ المناسبات وما بقي عليها', () {
    final expected = [
      (OccasionKind.newYear, DateTime(2026, 6, 16), -191),
      (OccasionKind.ramadan, DateTime(2027, 2, 8), 46),
      (OccasionKind.eidAlFitr, DateTime(2027, 3, 9), 75),
      (OccasionKind.arafah, DateTime(2027, 5, 15), 142),
      (OccasionKind.eidAlAdha, DateTime(2027, 5, 16), 143),
      (OccasionKind.newYear, DateTime(2027, 6, 6), 164),
      (OccasionKind.ramadan, DateTime(2028, 1, 28), 400),
      (OccasionKind.eidAlFitr, DateTime(2028, 2, 26), 429),
      (OccasionKind.arafah, DateTime(2028, 5, 4), 497),
      (OccasionKind.eidAlAdha, DateTime(2028, 5, 5), 498),
    ];
    final actual = [
      for (final o in repository.around(thursdayMorning()))
        (o.kind, DateTime(o.date.year, o.date.month, o.date.day), o.daysUntil),
    ];
    expect(actual, expected);
  });

  test('ساعة اليوم لا تغيّر عدد الأيام', () {
    for (final hour in [0, 12, 23]) {
      final next = repository.next(DateTime(2026, 12, 24, hour, 59));
      expect((next.kind, next.daysUntil), (OccasionKind.ramadan, 46));
    }
  });

  test('المناسبة في يومها هي القادمة، وفي الغد التي تليها', () {
    expect(repository.next(DateTime(2027, 5, 16)).daysUntil, 0);
    final after = repository.next(DateTime(2027, 5, 17));
    expect((after.kind, after.hijriYear), (OccasionKind.newYear, 1449));
  });
}
