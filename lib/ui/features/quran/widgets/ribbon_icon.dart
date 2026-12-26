import '../../../../domain/models/reading_ribbon.dart';
import '../../../core/material.dart';

/// شريط علامة، مملوء إن كانت موضوعة.
class RibbonIcon extends StatelessWidget {
  const RibbonIcon(this.ribbon, {super.key, this.isFilled = true});

  final ReadingRibbon ribbon;
  final bool isFilled;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(18, 26),
        painter: _RibbonPainter(Color(ribbon.color), isFilled),
      );
}

class _RibbonPainter extends CustomPainter {
  const _RibbonPainter(this.color, this.isFilled);

  final Color color;
  final bool isFilled;

  static final _shape = Path()
    ..addPolygon(
      const [
        Offset(1.5, 1.5),
        Offset(16.5, 1.5),
        Offset(16.5, 24),
        Offset(9, 17.5),
        Offset(1.5, 24),
      ],
      true,
    );

  @override
  void paint(Canvas canvas, Size size) {
    if (isFilled) canvas.drawPath(_shape, Paint()..color = color);
    canvas.drawPath(
      _shape,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(_RibbonPainter old) =>
      old.isFilled != isFilled || old.color != color;
}
