import '../../../../utils/annotated_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

/// نص تفسير أو بيان كلمة، تُميَّز فيه الآيات والمصطلحات بلون الهوية.
class AnnotatedView extends StatelessWidget {
  const AnnotatedView(this.source, {super.key, required this.fontSize});

  final String source;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isArabic = isArabicText(source);
    final style = isArabic
        ? AppText.dhikr(fontSize, fontSize * 1.85, palette.text)
        : AppText.body(fontSize - 2, (fontSize - 2) * 1.65, palette.text);
    return SelectionArea(
      child: Text.rich(
        TextSpan(
          children: [
            for (final segment in parseAnnotated(source))
              TextSpan(
                text: segment.text,
                style: switch (segment.role) {
                  TextRole.plain => null,
                  TextRole.ayah ||
                  TextRole.emphasis =>
                    TextStyle(color: palette.accent),
                },
              ),
          ],
        ),
        style: style,
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      ),
    );
  }
}
