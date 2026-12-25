import '../../../../domain/models/occasion.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';

/// رواق من اثني عشر عقداً لأشهر السنة الهجرية: ما مضى مصمت،
/// والحالي ذهبي، والقادم مفتوح. النجمة علامة شهر فيه مناسبة.
class HijriYearArches extends StatelessWidget {
  const HijriYearArches({super.key, required this.currentMonth});

  final int currentMonth;

  static final _occasionMonths = {
    for (final kind in OccasionKind.values) kind.hijriMonth,
  };

  /// أشهر تُكتب أسماؤها، بعد حذف ما يزاحم اسم الشهر الحالي.
  Iterable<int> get _labelled => [
        currentMonth,
        for (final month in const [1, 9, 12])
          if ((month - currentMonth).abs() > 1) month,
      ];

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      label: 'أشهر السنة الهجرية، ونحن في ${hijriMonthNames[currentMonth - 1]}',
      excludeSemantics: true,
      child: Column(
        spacing: 6,
        children: [
          CustomPaint(
            size: const Size(double.infinity, 74),
            painter: _ArchesPainter(palette, currentMonth, _occasionMonths),
          ),
          SizedBox(
            height: 22,
            child: Stack(
              children: [
                for (final month in _labelled)
                  Align(
                    // من يمين الرواق: 1 للأول و-1 للأخير.
                    alignment: Alignment(1 - 2 * (month - 1) / 11, 0),
                    child: Text(
                      hijriMonthNames[month - 1],
                      style: AppText.body(
                        13,
                        20,
                        month == currentMonth ? palette.gold : palette.onHeader,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchesPainter extends CustomPainter {
  const _ArchesPainter(this.palette, this.currentMonth, this.occasionMonths);

  final AppPalette palette;
  final int currentMonth;
  final Set<int> occasionMonths;

  static const _base = 72.0;
  static const _top = 16.0;

  static Path _arch(double x, double half) {
    final spring = _top + half * 1.25;
    return Path()
      ..moveTo(x - half, _base)
      ..lineTo(x - half, spring)
      ..cubicTo(
        x - half,
        spring - half * .62,
        x - half * .45,
        _top + half * .32,
        x,
        _top,
      )
      ..cubicTo(
        x + half * .45,
        _top + half * .32,
        x + half,
        spring - half * .62,
        x + half,
        spring,
      )
      ..lineTo(x + half, _base)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.width / 12;
    final half = (unit.clamp(0, 34) - 7) / 2;
    Paint line(Color color, [double width = 1.2]) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    for (var month = 1; month <= 12; month++) {
      final x = size.width - (month - .5) * unit;
      final arch = _arch(x, half);
      final isPast = month < currentMonth;
      final isCurrent = month == currentMonth;
      if (isPast || isCurrent) {
        final fill = isCurrent ? palette.gold : palette.archPast;
        canvas.drawPath(arch, Paint()..color = fill);
      }
      canvas.drawPath(
        arch,
        line(
          isCurrent
              ? palette.gold
              : palette.onHeaderMuted.withValues(alpha: isPast ? .35 : 1),
        ),
      );
      if (!occasionMonths.contains(month)) continue;
      final star = eightPointStar(Offset(x, 50), 6);
      if (isPast) {
        canvas.drawPath(
          star,
          line(palette.onHeaderMuted.withValues(alpha: .6), 1),
        );
      } else {
        canvas.drawPath(
          star,
          Paint()..color = isCurrent ? palette.header : palette.onHeader,
        );
      }
    }
    canvas.drawLine(
      const Offset(0, _base + .6),
      Offset(size.width, _base + .6),
      line(palette.onHeaderMuted),
    );
  }

  @override
  bool shouldRepaint(_ArchesPainter old) =>
      old.palette != palette || old.currentMonth != currentMonth;
}
