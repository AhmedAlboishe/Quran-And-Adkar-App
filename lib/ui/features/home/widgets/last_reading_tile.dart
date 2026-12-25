import '../../../../domain/models/reading_position.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';

class LastReadingTile extends StatelessWidget {
  const LastReadingTile({
    super.key,
    required this.position,
    required this.onTap,
  });

  final ReadingPosition position;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: context.pagePadding.copyWith(top: 28, bottom: 8),
        child: Column(
          spacing: 12,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              spacing: 12,
              children: [
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'سورة ${position.surah.name}',
                      style: AppText.display(24, 36, palette.text),
                      children: [
                        const WidgetSpan(child: SizedBox(width: 12)),
                        TextSpan(
                          text: 'صفحة\u00A0${position.page.toArabic()}',
                          style: AppText.body(14, 24, palette.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
                Text(
                  'تابع القراءة',
                  style: AppText.body(14, 24, palette.accent),
                ),
              ],
            ),
            MerlonProgress(
              count: 30,
              reached: position.juz,
              reachedColor: palette.accent,
              restColor: palette.progressRest,
              semanticsLabel: 'الجزء ${position.juz.toArabic()} من ٣٠',
            ),
          ],
        ),
      ),
    );
  }
}
