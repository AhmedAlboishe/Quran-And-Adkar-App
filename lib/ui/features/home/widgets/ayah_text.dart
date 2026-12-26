import 'package:quran_library/quran_library.dart' show GetSingleAyah;

import '../../../../domain/models/ayah_quote.dart';
import '../../../../domain/models/riwayah.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';

/// آية بخط المصحف، وبالخط العثماني إلى أن يكتمل تحميله.
class AyahText extends StatelessWidget {
  const AyahText(
    this.ayah, {
    super.key,
    required this.color,
    required this.isMushafReady,
    required this.riwayah,
    required this.isTajweedColored,
  });

  final AyahQuote ayah;
  final Color color;
  final bool isMushafReady;
  final Riwayah riwayah;
  final bool isTajweedColored;

  /// يصغر الخط كلما طالت الآية كي يبقى المشهد ظاهراً دون تمرير طويل.
  TextStyle get _style => switch (ayah.text.length) {
        <= 130 => AppText.quran(34, 64, color),
        <= 260 => AppText.quran(28, 54, color),
        <= 420 => AppText.quran(24, 47, color),
        _ => AppText.quran(21, 41, color),
      };

  /// ارتفاع السطر في المكتبة ضعف حجم الخط، فيساوي ارتفاع سطرنا.
  double get _mushafSize => _style.fontSize! * _style.height! / 2;

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: AppMotion.normal,
        // يختفي الخط الأول قبل أن يظهر الثاني، فلا تتراكب الآيتان.
        switchInCurve: const Interval(.5, 1),
        switchOutCurve: const Interval(.5, 1),
        child: isMushafReady
            // حروف خط المصحف رموز لا يقرؤها قارئ الشاشة.
            ? Semantics(
                key: const ValueKey('mushaf'),
                label: ayah.text,
                excludeSemantics: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final number in ayah.ayahNumbers)
                      GetSingleAyah(
                        surahNumber: ayah.surahNumber,
                        ayahNumber: number,
                        fontSize:
                            MediaQuery.textScalerOf(context).scale(_mushafSize),
                        isDark:
                            context.palette.sceneBrightness == Brightness.dark,
                        textColor: color,
                        ayahIconColor: color,
                        // تحفظ المكتبة ما يُمرَّر هنا إعداداً للمصحف كله.
                        enabledTajweed: isTajweedColored,
                      ),
                  ],
                ),
              )
            // الخط العثماني لحفص وحده، فلا تظهر آية غيره إلا بخط مصحفها.
            : Visibility.maintain(
                visible: riwayah.isHafs,
                child: Text(ayah.text, style: _style),
              ),
      );
}
