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
  final Widget ayah;
  final String reference;
  final VoidCallback onCopy;
  final ValueChanged<Rect?> onShare;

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
            ayah,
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
