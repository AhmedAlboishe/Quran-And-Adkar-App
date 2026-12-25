import 'dhikr_category.dart';

enum DayPeriod {
  morning(DhikrCategory.morning, 'صبّحك الله بالخير'),
  evening(DhikrCategory.evening, 'مسّاك الله بالخير');

  const DayPeriod(this.adhkar, this.greeting);

  final DhikrCategory adhkar;
  final String greeting;

  factory DayPeriod.at(DateTime time) => time.hour < 12 ? morning : evening;
}
