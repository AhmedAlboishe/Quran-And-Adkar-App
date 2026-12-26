const _digits = '٠١٢٣٤٥٦٧٨٩';

extension ArabicDigits on int {
  /// ‎1240 ← «١٢٤٠»، ومع [grouped] تصير «١٬٢٤٠».
  String toArabic({bool grouped = false}) {
    final source = abs().toString();
    final out = StringBuffer(isNegative ? '-' : '');
    for (var i = 0; i < source.length; i++) {
      if (grouped && i > 0 && (source.length - i) % 3 == 0) out.write('٬');
      out.write(_digits[source.codeUnitAt(i) - 0x30]);
    }
    return out.toString();
  }
}

/// معدود عربي يوافق عدده: ٣ أذكار، ٣١ ذكراً، ١٠٠ ذكر.
class ArabicNoun {
  const ArabicNoun({
    required this.one,
    required this.two,
    required this.plural,
    required this.accusative,
    required this.singular,
  });

  static const dhikr = ArabicNoun(
    one: 'ذكر واحد',
    two: 'ذكران',
    plural: 'أذكار',
    accusative: 'ذكراً',
    singular: 'ذكر',
  );
  static const ayah = ArabicNoun(
    one: 'آية واحدة',
    two: 'آيتان',
    plural: 'آيات',
    accusative: 'آية',
    singular: 'آية',
  );
  static const day = ArabicNoun(
    one: 'يوم واحد',
    two: 'يومين',
    plural: 'أيام',
    accusative: 'يوماً',
    singular: 'يوم',
  );

  final String one;
  final String two;
  final String plural;
  final String accusative;
  final String singular;

  /// المعدود وحده دون العدد.
  String unitFor(int n) => switch (n % 100) {
        >= 3 && <= 10 => plural,
        >= 11 => accusative,
        _ => singular,
      };

  String count(int n) => switch (n) {
        1 => one,
        2 => two,
        _ => '${n.toArabic()} ${unitFor(n)}',
      };
}

/// «اليوم»، «غداً»، «بعد يومين»، «بعد ٤٦ يوماً».
String daysUntilPhrase(int days) => switch (days) {
      0 => 'اليوم',
      1 => 'غداً',
      _ => 'بعد ${ArabicNoun.day.count(days)}',
    };

const hijriMonthNames = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

const _gregorianMonthNames = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const _weekdayNames = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

extension ArabicDate on DateTime {
  String get arabicWeekday => _weekdayNames[weekday - 1];

  /// «٨ فبراير ٢٠٢٧»
  String get arabicDate =>
      '${day.toArabic()} ${_gregorianMonthNames[month - 1]} ${year.toArabic()}';

  /// «٨:٠٥ ص»
  String get arabicTime {
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    final minutes = '$minute'.padLeft(2, '0').toArabicDigits();
    return '${hour12.toArabic()}:$minutes ${hour < 12 ? 'ص' : 'م'}';
  }
}

// التطويل الحامل لهمزة أو ألف خنجرية جزء من الرسم، فلا يُحذف.
final _decorativeTatweel = RegExp('ـ+(?![\u064B-\u065F\u0670])');

extension DisplayText on String {
  /// يحذف التطويل الزخرفي من النصوص المخزّنة دون المساس برسمها.
  String get withoutTatweel => replaceAll(_decorativeTatweel, '');

  /// صورة للمقارنة في البحث: بلا تشكيل، وبهمزات وتاءات موحّدة.
  String get simplified => replaceAll(
        RegExp('[\u064B-\u065F\u0670\u0640]'),
        '',
      )
          .replaceAll(RegExp('[أإآٱ]'), 'ا')
          .replaceAll('ى', 'ي')
          .replaceAll('ة', 'ه')
          .trim();

  /// يحوّل الأرقام داخل النص وحدها: «1.6.0» ← «١.٦.٠».
  String toArabicDigits() =>
      replaceAllMapped(RegExp('[0-9]'), (m) => _digits[int.parse(m[0]!)]);
}
