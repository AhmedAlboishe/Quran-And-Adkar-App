import 'package:quran_library/quran_library.dart'
    show GetSingleAyah, QuranLibrary;

import '../../../../domain/models/ayah.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

/// نص آية خارج صفحة المصحف.
///
/// لا ترسم خطوط النص ضبط غير حفص، فتُرسم آيته بخط مصحفها.
class AyahLine extends StatelessWidget {
  const AyahLine(
    this.ayah, {
    super.key,
    required this.size,
    required this.lineHeight,
    this.maxLines,
    this.color,
  });

  final Ayah ayah;
  final double size;
  final double lineHeight;
  final int? maxLines;
  final Color? color;

  /// هامش المكتبة فوق الآية. ويُترك ما تحتها كي لا يظهر طرف السطر التالي.
  static const _topPadding = 6.0;

  @override
  Widget build(BuildContext context) {
    final color = this.color ?? context.palette.text;
    if (ayah.riwayah.isHafs) {
      return Text(
        ayah.text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: AppText.quran(size, lineHeight, color),
      );
    }
    // ارتفاع السطر في المكتبة ضعف حجم الخط.
    final fontSize = MediaQuery.textScalerOf(context).scale(lineHeight / 2);
    final text = GetSingleAyah(
      surahNumber: ayah.surah.number,
      ayahNumber: ayah.number,
      fontSize: fontSize,
      isDark: context.palette.brightness == Brightness.dark,
      textColor: color,
      ayahIconColor: color,
      // تحفظ المكتبة ما يُمرَّر هنا إعداداً للمصحف كله.
      enabledTajweed: QuranLibrary().isTajweedEnabled,
    );
    return Semantics(
      label: ayah.text,
      excludeSemantics: true,
      child: switch (maxLines) {
        final lines? => ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: fontSize * 2 * lines + _topPadding,
            ),
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: text,
            ),
          ),
        null => text,
      },
    );
  }
}
