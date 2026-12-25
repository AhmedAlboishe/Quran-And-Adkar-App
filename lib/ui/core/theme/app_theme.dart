import '../material.dart';
import 'app_palette.dart';
import 'app_text.dart';

abstract final class AppTheme {
  static final light = _build(AppPalette.day);
  static final dark = _build(AppPalette.night);

  static ThemeData _build(AppPalette palette) {
    final scheme = ColorScheme.fromSeed(
      seedColor: palette.primary,
      brightness: palette.brightness,
    ).copyWith(
      primary: palette.accent,
      onPrimary: palette.background,
      surface: palette.background,
      onSurface: palette.text,
    );
    return ThemeData(
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.background,
      fontFamily: 'Ibmp',
      extensions: [palette],
      splashFactory: InkRipple.splashFactory,
      splashColor: palette.ochre.withValues(alpha: .10),
      highlightColor: palette.ochre.withValues(alpha: .06),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: palette.accent,
        selectionColor: palette.selection,
        selectionHandleColor: palette.accent,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: palette.sheet,
        elevation: 0,
        contentTextStyle: AppText.body(15, 24, palette.onHeader),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

abstract final class AppMotion {
  static const curve = Cubic(.22, 1, .36, 1);
  static const quick = Duration(milliseconds: 180);
  static const normal = Duration(milliseconds: 240);
  static const sheet = Duration(milliseconds: 320);
  static const progress = Duration(milliseconds: 420);
}
