import '../material.dart';
import '../theme/app_palette.dart';
import 'eight_point_star.dart';

/// زليج من نجوم ثمانية، يتوسّط المساحة التي يملؤها.
class Zellij extends StatelessWidget {
  const Zellij({super.key, this.tile = 34});

  final double tile;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _ZellijPainter(context.palette, tile),
        size: Size.infinite,
      );
}

class _ZellijPainter extends CustomPainter {
  const _ZellijPainter(this.palette, this.tile);

  final AppPalette palette;
  final double tile;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(Offset.zero & size, Paint()..color = palette.zellijBase);
    final star = Paint()..color = palette.zellijStar;
    final core = Paint()..color = palette.zellijCore;
    final line = Paint()
      ..color = palette.ochre
      ..style = PaintingStyle.stroke
      ..strokeWidth = tile / 34;
    final columns = (size.width / tile / 2).ceil();
    final rows = (size.height / tile / 2).ceil();
    final middle = size.center(Offset.zero);
    for (var row = -rows; row <= rows; row++) {
      for (var column = -columns; column <= columns; column++) {
        final center = middle + Offset(column * tile, row * tile);
        final outer = eightPointStar(center, tile / 2);
        canvas
          ..drawPath(outer, star)
          ..drawPath(outer, line)
          ..drawPath(eightPointStar(center, tile * .21), core)
          ..drawPath(
            eightPointStar(center + Offset(tile / 2, tile / 2), tile * .12),
            star,
          );
      }
    }
  }

  @override
  bool shouldRepaint(_ZellijPainter old) =>
      old.palette != palette || old.tile != tile;
}
