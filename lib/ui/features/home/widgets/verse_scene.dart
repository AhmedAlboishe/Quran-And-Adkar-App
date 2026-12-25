import '../../../core/material.dart';
import '../../../core/ornaments/brand_mark.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/scene_backdrop.dart';

/// الشعار والتحية وآية اليوم فوق مشهد المسجد الأقصى.
class VerseScene extends StatelessWidget {
  const VerseScene({
    super.key,
    required this.greeting,
    required this.date,
    required this.ayah,
    required this.reference,
    required this.onCopy,
    required this.onShare,
  });

  final String greeting;
  final String date;
  final String ayah;
  final String reference;
  final VoidCallback onCopy;
  final ValueChanged<Rect?> onShare;

  /// يصغر الخط كلما طالت الآية كي يبقى المشهد ظاهراً دون تمرير طويل.
  static TextStyle _ayahStyle(int length, Color color) => switch (length) {
        <= 130 => AppText.quran(34, 64, color),
        <= 260 => AppText.quran(28, 54, color),
        <= 420 => AppText.quran(24, 47, color),
        _ => AppText.quran(21, 41, color),
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onScene;
    return SceneBackdrop(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          MediaQuery.paddingOf(context).top + 12,
          24,
          0,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                BrandLockup(
                  sunColor: palette.logoSun,
                  bookColor: color,
                  wordColor: color,
                ),
                const SizedBox(width: 12),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(greeting, style: AppText.body(14, 22, color)),
                      Text(
                        date,
                        style: AppText.body(14, 22, color),
                        textAlign: TextAlign.end,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(ayah, style: _ayahStyle(ayah.length, color)),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(reference, style: AppText.body(14, 24, color)),
                ),
                CopyShareActions(
                  color: color,
                  onCopy: onCopy,
                  onShare: onShare,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
