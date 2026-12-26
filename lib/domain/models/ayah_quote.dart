/// آية تُعرض وحدها، أو آيات متتالية من صفحة واحدة.
class AyahQuote {
  const AyahQuote({
    required this.surahNumber,
    required this.ayahNumber,
    int? lastAyahNumber,
    required this.text,
  }) : lastAyahNumber = lastAyahNumber ?? ayahNumber;

  final int surahNumber;
  final int ayahNumber;
  final int lastAyahNumber;
  final String text;

  Iterable<int> get ayahNumbers => Iterable.generate(
        lastAyahNumber - ayahNumber + 1,
        (index) => ayahNumber + index,
      );
}
