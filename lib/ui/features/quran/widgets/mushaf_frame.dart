import '../../../../domain/models/reading_position.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

/// إطار الصفحة المزدوج، تقطعه أسماء السورة والجزء ورقم الصفحة.
class MushafFrame extends StatelessWidget {
  const MushafFrame({super.key, required this.position});

  /// نصف ارتفاع العناوين والرقم، وهو ما يبرز منها خارج الإطار.
  static const labelOverhang = 13.0;
  static const medallionOverhang = 21.0;

  final ReadingPosition position;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(border: Border.all(color: palette.frame)),
            child: Padding(
              padding: const EdgeInsets.all(4),
              child: DecoratedBox(
                decoration:
                    BoxDecoration(border: Border.all(color: palette.frame)),
              ),
            ),
          ),
        ),
        Positioned(
          top: -labelOverhang,
          right: 20,
          child: _FrameLabel('سورة ${position.surah.name}'),
        ),
        Positioned(
          top: -labelOverhang,
          left: 20,
          child: _FrameLabel('الجزء ${position.juz.toArabic()}'),
        ),
        Positioned(
          bottom: -medallionOverhang,
          left: 0,
          right: 0,
          child: Center(
            child: ColoredBox(
              color: palette.paper,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: StarIcon(
                  size: medallionOverhang * 2,
                  color: palette.frame,
                  child: Text(
                    position.page.toArabic(),
                    style: AppText.body(14, 20, palette.text),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FrameLabel extends StatelessWidget {
  const _FrameLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => ColoredBox(
        color: context.palette.paper,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Text(
            text,
            style: AppText.body(
              14,
              MushafFrame.labelOverhang * 2,
              context.palette.textMuted,
            ),
          ),
        ),
      );
}
