class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.startPage,
    required this.opensPage,
    required this.ayahCount,
    required this.isMeccan,
  });

  final int number;
  final String name;
  final int startPage;

  /// هل أول آية في صفحة البداية هي أول السورة؟
  final bool opensPage;
  final int ayahCount;
  final bool isMeccan;

  /// السورة نفسها بعدد آياتها في رواية أخرى.
  Surah withAyahCount(int count) => Surah(
        number: number,
        name: name,
        startPage: startPage,
        opensPage: opensPage,
        ayahCount: count,
        isMeccan: isMeccan,
      );

  /// رمز اسم السورة المخطوط في خط SuraNames، وفيه فجوة بعد السورة 97.
  String get glyph => String.fromCharCode(
        number <= 97 ? 0xFB50 + number : 0xFBD3 + number - 98,
      );
}
