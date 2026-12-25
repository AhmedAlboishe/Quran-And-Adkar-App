import 'dart:math' as math;

import '../material.dart';

/// خاتم ثماني: مربعان متراكبان مركزهما [center].
Path eightPointStar(Offset center, double radius) {
  const innerRatio = .7654;
  return Path()
    ..addPolygon(
      [
        for (var k = 0; k < 16; k++)
          center +
              Offset.fromDirection(
                k * math.pi / 8,
                k.isEven ? radius : radius * innerRatio,
              ),
      ],
      true,
    );
}

class StarIcon extends StatelessWidget {
  const StarIcon({
    super.key,
    required this.size,
    required this.color,
    this.fill,
    this.child,
  });

  final double size;
  final Color color;
  final Color? fill;
  final Widget? child;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _StarPainter(color, fill),
        child: SizedBox.square(
          dimension: size,
          child: child == null ? null : Center(child: child),
        ),
      );
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.stroke, this.fill);

  final Color stroke;
  final Color? fill;

  @override
  void paint(Canvas canvas, Size size) {
    final path = eightPointStar(size.center(Offset.zero), size.width / 2 - 1);
    if (fill case final fill?) canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = stroke
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) =>
      old.stroke != stroke || old.fill != fill;
}
