import '../material.dart';
import '../theme/app_theme.dart';

/// شُرفة مدرّجة عرض وحدتها [unit]، تبدأ من [left].
void _addMerlon(
    Path path, double left, double unit, double height, double edge) {
  double x(double ratio) => left + unit * ratio;
  path
    ..moveTo(x(edge), height)
    ..lineTo(x(edge), height * .6)
    ..lineTo(x(.23), height * .6)
    ..lineTo(x(.23), height * .3)
    ..lineTo(x(.38), height * .3)
    ..lineTo(x(.38), 0)
    ..lineTo(x(.62), 0)
    ..lineTo(x(.62), height * .3)
    ..lineTo(x(.77), height * .3)
    ..lineTo(x(.77), height * .6)
    ..lineTo(x(1 - edge), height * .6)
    ..lineTo(x(1 - edge), height)
    ..close();
}

/// حافة من الشُّرفات المتصلة، تفصل مشهداً أو ترويسة عمّا تحتها.
class MerlonEdge extends StatelessWidget {
  const MerlonEdge({super.key, required this.color, this.height = 14});

  final Color color;
  final double height;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: _MerlonsPainter(
          count: null,
          edge: 0,
          rest: color,
          reached: color,
          progress: 0,
        ),
        size: Size(double.infinity, height),
      );
}

/// تقدّم مرسوم بالشُّرفات، يمتلئ من اليمين.
class MerlonProgress extends StatelessWidget {
  const MerlonProgress({
    super.key,
    required this.count,
    required this.reached,
    required this.reachedColor,
    required this.restColor,
    this.height = 12,
    this.isConnected = false,
    this.semanticsLabel,
  });

  final int count;
  final int reached;
  final Color reachedColor;
  final Color restColor;
  final double height;
  final bool isConnected;
  final String? semanticsLabel;

  @override
  Widget build(BuildContext context) => Semantics(
        label: semanticsLabel,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: count == 0 ? 0 : reached / count),
          duration: AppMotion.progress,
          curve: AppMotion.curve,
          builder: (context, value, _) => CustomPaint(
            painter: _MerlonsPainter(
              count: count,
              edge: isConnected ? 0 : .06,
              rest: restColor,
              reached: reachedColor,
              progress: value,
            ),
            size: Size(double.infinity, height),
          ),
        ),
      );
}

class _MerlonsPainter extends CustomPainter {
  const _MerlonsPainter({
    required this.count,
    required this.edge,
    required this.rest,
    required this.reached,
    required this.progress,
  });

  final int? count;
  final double edge;
  final Color rest;
  final Color reached;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final n = count ?? (size.width / 26).round().clamp(1, 200);
    if (n == 0) return;
    final path = Path();
    final unit = size.width / n;
    for (var i = 0; i < n; i++) {
      _addMerlon(path, i * unit, unit, size.height, edge);
    }
    canvas.drawPath(path, Paint()..color = rest);
    if (progress <= 0) return;
    final boundary = size.width * (1 - progress);
    canvas
      ..save()
      ..clipRect(Rect.fromLTRB(boundary, 0, size.width, size.height))
      ..drawPath(path, Paint()..color = reached)
      ..restore();
  }

  @override
  bool shouldRepaint(_MerlonsPainter old) =>
      old.progress != progress ||
      old.rest != rest ||
      old.reached != reached ||
      old.count != count;
}
