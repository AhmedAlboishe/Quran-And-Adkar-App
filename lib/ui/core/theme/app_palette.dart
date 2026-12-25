import '../material.dart';

/// ألوان الهوية بحسب دورها، لنهار التطبيق وليله.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.band,
    required this.field,
    required this.paper,
    required this.text,
    required this.textMuted,
    required this.hairline,
    required this.outline,
    required this.accent,
    required this.primary,
    required this.onPrimary,
    required this.ochre,
    required this.ochreLight,
    required this.progressRest,
    required this.zellijBase,
    required this.zellijStar,
    required this.zellijCore,
    required this.sky,
    required this.onScene,
    required this.logoSun,
    required this.header,
    required this.onHeader,
    required this.onHeaderMuted,
    required this.gold,
    required this.archPast,
    required this.sheet,
    required this.scrim,
    required this.frame,
    required this.selection,
    required this.ayahMarker,
    required this.sceneAsset,
    required this.skyAsset,
    required this.sceneBrightness,
    required this.brightness,
  });

  static const day = AppPalette(
    background: Color(0xFFF8F5EC),
    band: Color(0xFFEFE7D4),
    field: Color(0xFFFFFDF6),
    paper: Color(0xFFFDFAF1),
    text: Color(0xFF1F3034),
    textMuted: Color(0xFF5A6866),
    hairline: Color(0x291F3034),
    outline: Color(0xFF8D8A78),
    accent: Color(0xFF1F625E),
    primary: Color(0xFF1F625E),
    onPrimary: Color(0xFFFBF6E8),
    ochre: Color(0xFFD8922F),
    ochreLight: Color(0xFFF3C983),
    progressRest: Color(0xFFD9D3C2),
    zellijBase: Color(0xFF174D4A),
    zellijStar: Color(0xFF2F837C),
    zellijCore: Color(0xFF0F3D3B),
    sky: Color(0xFFBCD8D5),
    onScene: Color(0xFF17302F),
    logoSun: Color(0xFFB4561F),
    header: Color(0xFF1F625E),
    onHeader: Color(0xFFFBF6E8),
    onHeaderMuted: Color(0xFFCFE0D6),
    gold: Color(0xFFF8D28C),
    archPast: Color(0xFF174D4A),
    sheet: Color(0xFF1F625E),
    scrim: Color(0x73142426),
    frame: Color(0xFFC9B98F),
    selection: Color(0x42D8922F),
    ayahMarker: Color(0xFFB8842F),
    sceneAsset: 'assets/images/scenes/aqsa_day.webp',
    skyAsset: 'assets/images/scenes/sky_day.webp',
    sceneBrightness: Brightness.light,
    brightness: Brightness.light,
  );

  static const night = AppPalette(
    background: Color(0xFF0C1C28),
    band: Color(0xFF132A37),
    field: Color(0xFF0C1C28),
    paper: Color(0xFF0F2230),
    text: Color(0xFFEEF0E6),
    textMuted: Color(0xFFA0B2AF),
    hairline: Color(0x2EEEF0E6),
    outline: Color(0xFF6F8A8A),
    accent: Color(0xFF6CC0B4),
    primary: Color(0xFF1D5F5D),
    onPrimary: Color(0xFFFBF6E8),
    ochre: Color(0xFFE2AC4C),
    ochreLight: Color(0xFFF0C983),
    progressRest: Color(0xFF28404C),
    zellijBase: Color(0xFF123F40),
    zellijStar: Color(0xFF2B7A75),
    zellijCore: Color(0xFF0B2C2F),
    sky: Color(0xFF0B2231),
    onScene: Color(0xFFF3F1E4),
    logoSun: Color(0xFFE2AC4C),
    header: Color(0xFF17474A),
    onHeader: Color(0xFFF3F1E4),
    onHeaderMuted: Color(0xFFB5CBC6),
    gold: Color(0xFFE2AC4C),
    archPast: Color(0xFF0F3336),
    sheet: Color(0xFF1A4F50),
    scrim: Color(0x99020A10),
    frame: Color(0xFF35525C),
    selection: Color(0x42E2AC4C),
    ayahMarker: Color(0xFFC89A4A),
    sceneAsset: 'assets/images/scenes/aqsa_night.webp',
    skyAsset: 'assets/images/scenes/sky_night.webp',
    sceneBrightness: Brightness.dark,
    brightness: Brightness.dark,
  );

  final Color background;

  /// شريط أفقي يفصل قسماً عن خلفية الصفحة.
  final Color band;
  final Color field;

  /// ورق المصحف.
  final Color paper;
  final Color text;
  final Color textMuted;
  final Color hairline;

  /// حدود النجوم والعناصر المرسومة.
  final Color outline;

  /// العناوين والأرقام المهمة على خلفية الصفحة.
  final Color accent;

  /// تعبئة البطاقات والأزرار الرئيسة.
  final Color primary;
  final Color onPrimary;
  final Color ochre;
  final Color ochreLight;
  final Color progressRest;
  final Color zellijBase;
  final Color zellijStar;
  final Color zellijCore;

  /// لون السماء في أعلى صورة المشهد، فيمتد فوقها بلا فاصل.
  final Color sky;
  final Color onScene;
  final Color logoSun;
  final Color header;
  final Color onHeader;
  final Color onHeaderMuted;
  final Color gold;
  final Color archPast;
  final Color sheet;
  final Color scrim;
  final Color frame;
  final Color selection;
  final Color ayahMarker;
  final String sceneAsset;
  final String skyAsset;
  final Brightness sceneBrightness;
  final Brightness brightness;

  @override
  AppPalette copyWith() => this;

  // ألوان السمتين مرتبطة بصورتين، فلا معنى للون وسيط بينهما.
  @override
  AppPalette lerp(AppPalette? other, double t) =>
      other == null || t < .5 ? this : other;
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>()!;
}
