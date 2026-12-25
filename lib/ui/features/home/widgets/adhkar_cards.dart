import '../../../../domain/models/dhikr_category.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/zellij.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';

/// بطاقة كبيرة لأذكار الوقت الحالي، وأخرى صغيرة للوقت الآخر.
class AdhkarCards extends StatelessWidget {
  const AdhkarCards({
    super.key,
    required this.current,
    required this.other,
    required this.countLabel,
    required this.onOpen,
  });

  final DhikrCategory current;
  final DhikrCategory other;
  final String? Function(DhikrCategory) countLabel;
  final ValueChanged<DhikrCategory> onOpen;

  static const _radius = BorderRadius.all(Radius.circular(12));

  static String _twoLines(DhikrCategory category) =>
      category.title.replaceFirst(' ', '\n');

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.pageGutter - 8),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            Expanded(
              child: Material(
                color: palette.primary,
                borderRadius: _radius,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onOpen(current),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _twoLines(current),
                              style: AppText.display(
                                24,
                                32,
                                palette.onPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Spacer(),
                            Text(
                              countLabel(current) ?? '',
                              style: AppText.body(14, 24, palette.onPrimary),
                            ),
                            Text(
                              'وقتها الآن',
                              style: AppText.body(14, 24, palette.ochreLight),
                            ),
                          ],
                        ),
                      ),
                      // تضيق الزخرفة في الشاشات الصغيرة، لا النص.
                      const Flexible(
                        child: SizedBox(width: 102, child: Zellij()),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 112,
              child: Material(
                color: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: _radius,
                  side: BorderSide(color: palette.hairline),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => onOpen(other),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _twoLines(other),
                          style: AppText.display(20, 30, palette.text),
                        ),
                        const Spacer(),
                        Text(
                          countLabel(other) ?? '',
                          style: AppText.body(14, 24, palette.textMuted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
