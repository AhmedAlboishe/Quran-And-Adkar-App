import '../material.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';

/// مظهر حقول الكتابة في التطبيق كله.
InputDecoration fieldDecoration(
  AppPalette palette, {
  String? hint,
  TextStyle? hintStyle,
}) {
  OutlineInputBorder border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: color, width: width),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle:
        (hintStyle ?? AppText.body(16, 26)).copyWith(color: palette.textMuted),
    errorStyle: AppText.body(13, 20, palette.text),
    counterText: '',
    filled: true,
    fillColor: palette.field,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    enabledBorder: border(palette.textMuted),
    disabledBorder: border(palette.hairline),
    focusedBorder: border(palette.accent, 2),
    errorBorder: border(palette.ochre, 2),
    focusedErrorBorder: border(palette.ochre, 2),
  );
}
