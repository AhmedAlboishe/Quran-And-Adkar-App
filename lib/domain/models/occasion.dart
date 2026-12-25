enum OccasionKind {
  newYear('بداية السنة الهجرية', 1, 1),
  ramadan('رمضان', 9, 1),
  eidAlFitr('عيد الفطر', 10, 1),
  arafah('يوم عرفة', 12, 9),
  eidAlAdha('عيد الأضحى', 12, 10);

  const OccasionKind(this.title, this.hijriMonth, this.hijriDay);

  final String title;
  final int hijriMonth;
  final int hijriDay;
}

class Occasion {
  const Occasion({
    required this.kind,
    required this.hijriYear,
    required this.date,
    required this.daysUntil,
  });

  final OccasionKind kind;
  final int hijriYear;
  final DateTime date;

  /// سالب إذا مضت المناسبة.
  final int daysUntil;

  bool get isPast => daysUntil < 0;
}

class HijriDay {
  const HijriDay({required this.year, required this.month, required this.day});

  final int year;
  final int month;
  final int day;
}
