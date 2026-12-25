import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';

import '../material.dart';

/// شعار تدبّر: نصف نجمة ثمانية تطلع منها الشمس فوق صفحتي المصحف.
class BrandMark extends StatelessWidget {
  const BrandMark({
    super.key,
    required this.height,
    required this.sunColor,
    required this.bookColor,
  });

  final double height;
  final Color sunColor;
  final Color bookColor;

  @override
  Widget build(BuildContext context) => CustomPaint(
        painter: BrandMarkPainter(sunColor, bookColor),
        size: Size(height * 256 / 208, height),
      );
}

class BrandMarkPainter extends CustomPainter {
  const BrandMarkPainter(this.sunColor, this.bookColor);

  final Color sunColor;
  final Color bookColor;

  static const _center = Offset(128, 164);

  static List<Offset> _halfStar(double radius) => [
        for (var k = 0; k <= 8; k++)
          _center +
              Offset.fromDirection(
                -k * math.pi / 8,
                k.isEven ? radius : radius * .7654,
              ),
      ];

  static final _sun = Path()
    ..addPolygon([..._halfStar(124), ..._halfStar(88).reversed], true)
    ..addArc(Rect.fromCircle(center: _center, radius: 46), math.pi, math.pi)
    ..close();

  static final _book = Path()
    ..moveTo(4, 182)
    ..cubicTo(48, 168, 100, 170, 128, 194)
    ..cubicTo(156, 170, 208, 168, 252, 182)
    ..lineTo(252, 210)
    ..cubicTo(208, 196, 156, 198, 128, 224)
    ..cubicTo(100, 198, 48, 196, 4, 210)
    ..close();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.height / 208)
      ..translate(0, -20)
      ..drawPath(_sun, Paint()..color = sunColor)
      ..drawPath(_book, Paint()..color = bookColor);
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.sunColor != sunColor || old.bookColor != bookColor;
}

/// اسم التطبيق مخطوطاً بجوار الشعار.
class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    required this.sunColor,
    required this.bookColor,
    required this.wordColor,
    this.height = 36,
  });

  final Color sunColor;
  final Color bookColor;
  final Color wordColor;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'تدبّر',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            BrandMark(
              height: height,
              sunColor: sunColor,
              bookColor: bookColor,
            ),
            SvgPicture.asset(
              'assets/brand/wordmark.svg',
              height: height + 2,
              colorFilter: ColorFilter.mode(wordColor, BlendMode.srcIn),
            ),
          ],
        ),
      );
}
