import '../material.dart';

/// أنماط النص. المقاس الثاني ارتفاع السطر بالبكسل كما في التصميم.
abstract final class AppText {
  static TextStyle display(double size, double lineHeight, [Color? color]) =>
      _style('ReemKufi', size, lineHeight, color, FontWeight.w500);

  static TextStyle body(
    double size,
    double lineHeight, [
    Color? color,
    FontWeight weight = FontWeight.w400,
  ]) =>
      _style('Ibmp', size, lineHeight, color, weight);

  static TextStyle dhikr(double size, double lineHeight, [Color? color]) =>
      _style('Amiri', size, lineHeight, color, FontWeight.w400);

  static TextStyle quran(double size, double lineHeight, [Color? color]) =>
      _style('Uthmani', size, lineHeight, color, FontWeight.w400);

  static TextStyle surahName(double size, [Color? color]) =>
      _style('SuraNames', size, size * 1.3, color, FontWeight.w400);

  static TextStyle _style(
    String family,
    double size,
    double lineHeight,
    Color? color,
    FontWeight weight,
  ) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        height: lineHeight / size,
        color: color,
        fontWeight: weight,
        letterSpacing: 0,
        leadingDistribution: TextLeadingDistribution.even,
      );
}
