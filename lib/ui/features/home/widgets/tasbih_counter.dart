import 'dart:math' as math;

import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';

/// مسار الشمس من الشروق إلى الغروب، تتقدّم محطةً مع كل تسبيحة.
class TasbihCounter extends StatelessWidget {
  const TasbihCounter({
    super.key,
    required this.count,
    required this.phrase,
    required this.onTap,
    required this.onReset,
  });

  final int count;
  final String phrase;
  final VoidCallback onTap;
  final VoidCallback onReset;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: context.pagePadding.copyWith(top: 32, bottom: 32),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const SectionTitle('تسبيح'),
              Transform.translate(
                offset: const Offset(-8, 0),
                child: PlainTextButton(
                  'إعادة العدّ',
                  color: palette.textMuted,
                  onPressed: count == 0 ? null : onReset,
                ),
              ),
            ],
          ),
          Semantics(
            button: true,
            label: '$phrase، ${count.toArabic()}',
            excludeSemantics: true,
            onTap: onTap,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onTap,
              child: Column(
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _SunPath(count: count),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    phrase,
                    textAlign: TextAlign.center,
                    style: AppText.dhikr(30, 56, palette.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SunPath extends StatelessWidget {
  const _SunPath({required this.count});

  final int count;

  static const _size = Size(342, 124);
  static const _sunRadius = 16.0;
  static const _stops = [28, 90, 152];
  static const _belowHorizon = Offset(171 + 129, 118);

  static Offset _onArc(num degrees) {
    final angle = degrees * math.pi / 180;
    return Offset(171 + 130 * math.cos(angle), 104 - 84 * math.sin(angle));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sun = count == 0 ? _belowHorizon : _onArc(_stops[count - 1]);
    return SizedBox.fromSize(
      size: _size,
      child: Stack(
        children: [
          CustomPaint(
            size: _size,
            painter: _ArcPainter(
              reached: count,
              line: palette.outline,
              fill: palette.ochre,
            ),
          ),
          AnimatedPositioned(
            duration: AppMotion.progress,
            curve: AppMotion.curve,
            left: sun.dx - _sunRadius,
            top: sun.dy - _sunRadius,
            child: AnimatedOpacity(
              duration: AppMotion.quick,
              opacity: count == 0 ? 0 : 1,
              child: Container(
                width: _sunRadius * 2,
                height: _sunRadius * 2,
                decoration: BoxDecoration(
                  color: palette.ochre,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            top: 52,
            child: Text(
              count.toArabic(),
              textAlign: TextAlign.center,
              style: AppText.display(36, 52, palette.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  const _ArcPainter({
    required this.reached,
    required this.line,
    required this.fill,
  });

  final int reached;
  final Color line;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final dot = Paint()..color = line;
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var degrees = 4; degrees < 177; degrees += 4) {
      final isClear =
          _SunPath._stops.every((stop) => (degrees - stop).abs() > 7);
      if (isClear) canvas.drawCircle(_SunPath._onArc(degrees), 1.3, dot);
    }
    for (final (index, stop) in _SunPath._stops.indexed) {
      final star = eightPointStar(_SunPath._onArc(stop), 8);
      if (index < reached) canvas.drawPath(star, Paint()..color = fill);
      canvas.drawPath(star, stroke);
    }
    canvas.drawLine(const Offset(16, 112), const Offset(326, 112), dot);
  }

  @override
  bool shouldRepaint(_ArcPainter old) =>
      old.reached != reached || old.line != line;
}
