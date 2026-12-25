import 'package:hijri/hijri_calendar.dart';

import '../../domain/models/occasion.dart';

/// المناسبات الهجرية بتقويم أم القرى.
class OccasionsRepository {
  HijriDay hijriDay(DateTime date) {
    final hijri = HijriCalendar.fromDate(date);
    return HijriDay(year: hijri.hYear, month: hijri.hMonth, day: hijri.hDay);
  }

  /// مناسبات سنة [today] الهجرية والتي تليها، بترتيب وقوعها.
  List<Occasion> around(DateTime today) {
    final year = hijriDay(today).year;
    return [
      for (final hijriYear in [year, year + 1])
        for (final kind in OccasionKind.values)
          _occasion(kind, hijriYear, today),
    ];
  }

  Occasion next(DateTime today) => around(today).firstWhere((o) => !o.isPast);

  Occasion _occasion(OccasionKind kind, int hijriYear, DateTime today) {
    final date = HijriCalendar()
        .hijriToGregorian(hijriYear, kind.hijriMonth, kind.hijriDay);
    return Occasion(
      kind: kind,
      hijriYear: hijriYear,
      date: date,
      daysUntil: _dayNumber(date) - _dayNumber(today),
    );
  }

  // عبر UTC كي لا يُنقص التوقيت الصيفي أو ساعة اليوم من عدد الأيام.
  static int _dayNumber(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
      Duration.millisecondsPerDay;
}
