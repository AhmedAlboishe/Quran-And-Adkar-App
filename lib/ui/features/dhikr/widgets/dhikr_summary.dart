import '../../../../domain/models/dhikr_category.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';
import '../../../core/widgets/scene_backdrop.dart';

/// خاتمة الجلسة: ما قرأه المستخدم الآن ومجموع قراءاته.
class DhikrSummary extends StatelessWidget {
  const DhikrSummary({
    super.key,
    required this.category,
    required this.isCompleted,
    required this.sessionCount,
    required this.totalRead,
  });

  final DhikrCategory category;
  final bool isCompleted;
  final int sessionCount;
  final int totalRead;

  String get _title {
    final name = category == DhikrCategory.personal ? 'أذكارك' : category.title;
    return isCompleted ? 'أتممت $name' : 'قرأت من $name';
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StatusBarStyle(
      background: palette.sceneBrightness,
      child: ListView(
        padding: EdgeInsets.only(
          bottom: MediaQuery.paddingOf(context).bottom + 24,
        ),
        children: [
          SceneBackdrop(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                MediaQuery.paddingOf(context).top + 72,
                24,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 4,
                children: [
                  Text(
                    _title,
                    style: AppText.display(36, 56, palette.onScene),
                  ),
                  Text(
                    'تقبّل الله منك',
                    style: AppText.body(17, 32, palette.onScene),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: context.pagePadding.copyWith(top: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _FigureRow(
                  label: 'ما قرأته الآن',
                  value: sessionCount,
                  color: palette.accent,
                ),
                Divider(height: 1, thickness: 1, color: palette.hairline),
                _FigureRow(
                  label: 'مجموع الأذكار',
                  value: totalRead,
                  color: palette.text,
                ),
                const SizedBox(height: 12),
                PrimaryButton(
                  'العودة إلى الأذكار',
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _FigureRow extends StatelessWidget {
  const _FigureRow({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: AppText.body(15, 24, context.palette.textMuted),
            ),
            Text(
              value.toArabic(grouped: true),
              style: AppText.display(26, 40, color),
            ),
          ],
        ),
      );
}
