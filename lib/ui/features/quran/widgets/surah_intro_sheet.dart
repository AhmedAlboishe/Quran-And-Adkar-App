import '../../../../domain/models/surah.dart';
import '../../../../domain/models/surah_intro.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import 'annotated_view.dart';
import 'surah_row.dart';

/// تعريف بالسورة، يفتحه لمس لافتتها في المصحف.
Future<void> showSurahIntro(
  BuildContext context,
  Surah surah,
  SurahIntro intro,
) =>
    showAppSheet(
      context,
      heightFactor: .92,
      builder: (_) => _SurahIntroSheet(surah, intro),
    );

class _SurahIntroSheet extends StatefulWidget {
  const _SurahIntroSheet(this.surah, this.intro);

  final Surah surah;
  final SurahIntro intro;

  @override
  State<_SurahIntroSheet> createState() => _SurahIntroSheetState();
}

class _SurahIntroSheetState extends State<_SurahIntroSheet> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final SurahIntro(:names, :namesSource, :about, :aboutSource) = widget.intro;
    final (text, source) =
        _tab == 0 ? (names, namesSource) : (about, aboutSource);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 8),
        SurahRow(surah: widget.surah, gutter: 24, onTap: null),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: AppTabs(
            labels: const ['أسماؤها', 'عن السورة'],
            selected: _tab,
            onSelected: (tab) => setState(() => _tab = tab),
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            key: ValueKey(_tab),
            padding: EdgeInsets.fromLTRB(
              24,
              16,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AnnotatedView(text.toArabicDigits(), fontSize: 20),
                const SizedBox(height: 16),
                Text(
                  'المصدر: $source',
                  style: AppText.body(14, 22, context.palette.textMuted),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
