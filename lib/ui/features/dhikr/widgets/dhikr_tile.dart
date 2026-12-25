import '../../../../domain/models/dhikr.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';

/// ذكر واحد وعدّاده. الضغط في أي موضع منه يعدّ مرّة.
class DhikrTile extends StatelessWidget {
  const DhikrTile({
    super.key,
    required this.dhikr,
    required this.count,
    required this.isEditing,
    required this.onCount,
    required this.onEdit,
    required this.onDelete,
  });

  final Dhikr dhikr;
  final int count;
  final bool isEditing;
  final VoidCallback onCount;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: isEditing ? onEdit : onCount,
      child: Container(
        padding: context.pagePadding.copyWith(top: 20, bottom: 20),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.hairline)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Text(
              dhikr.text.withoutTatweel,
              style: AppText.dhikr(24, 48, palette.text),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (isEditing)
                  Transform.translate(
                    offset: const Offset(8, 0),
                    child: Row(
                      children: [
                        PlainTextButton(
                          'تعديل',
                          color: palette.accent,
                          onPressed: onEdit,
                        ),
                        PlainTextButton('حذف', onPressed: onDelete),
                      ],
                    ),
                  )
                else
                  _Counter(count: count, total: dhikr.repetition),
                Text(
                  isEditing
                      ? 'التكرار ${dhikr.repetition.toArabic()}'
                      : '${count.toArabic()} من ${dhikr.repetition.toArabic()}',
                  style: AppText.body(14, 24, palette.textMuted),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// نجوم للتكرار القليل، وشريط لما زاد على ستّ.
class _Counter extends StatelessWidget {
  const _Counter({required this.count, required this.total});

  final int count;
  final int total;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (total < 7) {
      return Row(
        spacing: 6,
        children: [
          for (var i = 0; i < total; i++)
            StarIcon(
              size: 20,
              color: palette.ochre,
              fill: i < count ? palette.ochre : null,
            ),
        ],
      );
    }
    return SizedBox(
      width: 160,
      height: 6,
      child: ColoredBox(
        color: palette.progressRest,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: count / total),
          duration: AppMotion.normal,
          curve: AppMotion.curve,
          builder: (context, value, child) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value,
            child: child,
          ),
          child: ColoredBox(color: palette.ochre),
        ),
      ),
    );
  }
}
