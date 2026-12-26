import '../../../../domain/models/surah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';

class SurahRow extends StatelessWidget {
  const SurahRow({
    super.key,
    required this.surah,
    required this.onTap,
    this.gutter,
    this.trailing,
  });

  static const height = 68.0;

  final Surah surah;
  final VoidCallback? onTap;

  /// الهامش الجانبي، وأصله هامش الصفحة.
  final double? gutter;

  /// يحلّ محل رقم الصفحة ونوع السورة.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: gutter ?? context.pageGutter),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.hairline)),
          ),
          child: Row(
            children: [
              StarIcon(
                size: 38,
                color: palette.outline,
                child: Text(
                  surah.number.toArabic(),
                  style: AppText.body(14, 20, palette.text),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Semantics(
                      label: 'سورة ${surah.name}',
                      excludeSemantics: true,
                      child: Text(
                        surah.glyph,
                        style: AppText.surahName(34, palette.accent),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              trailing ??
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'صفحة ${surah.startPage.toArabic()}',
                        style: AppText.body(14, 22, palette.text),
                      ),
                      Text(
                        '${surah.isMeccan ? 'مكية' : 'مدنية'}، '
                        '${ArabicNoun.ayah.count(surah.ayahCount)}',
                        style: AppText.body(14, 22, palette.textMuted),
                      ),
                    ],
                  ),
            ],
          ),
        ),
      ),
    );
  }
}
