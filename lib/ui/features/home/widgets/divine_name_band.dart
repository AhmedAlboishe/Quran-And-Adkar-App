import '../../../../domain/models/divine_name.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';

/// اسم من أسماء الله الحسنى ومعناه. الضغط ينسخهما.
class DivineNameBand extends StatelessWidget {
  const DivineNameBand({super.key, required this.name, required this.onTap});

  final DivineName name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.band,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: context.pagePadding.copyWith(top: 24, bottom: 24),
          child: Row(
            spacing: 24,
            children: [
              Semantics(
                label: name.name,
                excludeSemantics: true,
                child: SizedBox(
                  width: 120,
                  height: 96,
                  // الخط ملوّن من داخله (تشكيل أحمر)، فيُوحَّد بلون السمة.
                  child: ColorFiltered(
                    colorFilter:
                        ColorFilter.mode(palette.accent, BlendMode.srcIn),
                    child: FittedBox(
                      child: Text(
                        name.glyph,
                        style: const TextStyle(
                          fontFamily: 'AllahNames',
                          fontSize: 96,
                          height: 1,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      'من أسماء الله الحسنى',
                      style: AppText.body(14, 24, palette.textMuted),
                    ),
                    Text(
                      name.meaning,
                      style: AppText.body(15, 27, palette.text),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
