import 'dart:math' as math;

import 'package:flutter/semantics.dart';

import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/reading_ribbon.dart';
import '../../../../domain/models/riwayah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import 'ribbon_icon.dart';

/// خيارات الآية المحددة: خاتم ثماني لكل رأس منه وظيفة.
class AyahStarMenu extends StatelessWidget {
  const AyahStarMenu({
    super.key,
    required this.ayah,
    required this.pressedAt,
    required this.ribbons,
    required this.onRibbon,
    required this.onListen,
    required this.onListenOnwards,
    required this.onTafsir,
    required this.onWords,
    required this.onCopy,
    required this.onDismiss,
  });

  static const starKey = ValueKey('ayah-star');

  final Ayah ayah;

  /// موضع الإصبع على الشاشة، ويظهر الخاتم بجانبه.
  final Offset pressedAt;
  final Set<ReadingRibbon> ribbons;
  final ValueChanged<ReadingRibbon> onRibbon;
  final VoidCallback onListen;
  final VoidCallback onListenOnwards;
  final VoidCallback onTafsir;
  final VoidCallback onWords;
  final VoidCallback onCopy;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final scrim = palette.scrim;
    return Stack(
      fit: StackFit.expand,
      children: [
        // يحجب الصفحة عن قارئ الشاشة ما دامت القائمة مفتوحة.
        BlockSemantics(
          child: Semantics(
            label: 'إغلاق القائمة',
            button: true,
            sortKey: const OrdinalSortKey(9),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onDismiss,
              // أخف من غطاء النوافذ، لتبقى الآية مقروءة.
              child: ColoredBox(color: scrim.withValues(alpha: scrim.a * .6)),
            ),
          ),
        ),
        CustomSingleChildLayout(
          delegate: _BesideFinger(pressedAt, MediaQuery.paddingOf(context)),
          child: FittedBox(
            key: starKey,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: _Star(
                ayah: ayah,
                // من الأعلى مع عقارب الساعة.
                points: [
                  _Action(
                    AppIcons.play,
                    'استماع',
                    onListen,
                    color: palette.gold,
                  ),
                  _Action(
                    AppIcons.listenOnwards,
                    'متتابع',
                    onListenOnwards,
                    semanticLabel: 'استماع متتابع',
                  ),
                  _Action(AppIcons.tafsir, 'تفسير', onTafsir),
                  for (final ribbon in ReadingRibbon.values)
                    _Ribbon(
                      ribbon: ribbon,
                      isSet: ribbons.contains(ribbon),
                      onTap: () => onRibbon(ribbon),
                    ),
                  if (ayah.riwayah.isHafs)
                    _Action(AppIcons.words, 'الكلمات', onWords)
                  else
                    _RiwayahName(ayah.riwayah),
                  _Action(AppIcons.copy, 'نسخ', onCopy),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// يضع الخاتم تحت الإصبع أو فوقه، وبجانبه أفقياً، حيث المساحة أوسع.
class _BesideFinger extends SingleChildLayoutDelegate {
  const _BesideFinger(this.finger, this.padding);

  final Offset finger;
  final EdgeInsets padding;

  static const _margin = 8.0;

  /// نحو سطرين، ويضيق إن ضاقت الشاشة.
  static const _gap = 56.0;

  Rect _area(Size size) => padding.deflateRect(Offset.zero & size).deflate(
        _margin,
      );

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final area = _area(constraints.biggest);
    return BoxConstraints.tight(
      Size.square(math.min(_Star.size, area.shortestSide)),
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final area = _area(size);
    final side = childSize.width;
    final isWide = size.width > size.height;
    double beside(double at, double start, double end) {
      final after = at + _gap;
      final before = at - _gap - side;
      final isAfter = end - at >= at - start;
      return (isAfter ? after : before).clamp(start, end - side);
    }

    // يتبع الإصبع إن اتسعت الشاشة، وإلا توسّطها.
    double centered(double at, double start, double end) =>
        end - start < side * 1.5
            ? (start + end - side) / 2
            : (at - side / 2).clamp(start, end - side);

    return isWide
        ? Offset(
            beside(finger.dx, area.left, area.right),
            centered(finger.dy, area.top, area.bottom),
          )
        : Offset(
            centered(finger.dx, area.left, area.right),
            beside(finger.dy, area.top, area.bottom),
          );
  }

  @override
  bool shouldRelayout(_BesideFinger old) =>
      old.finger != finger || old.padding != padding;
}

class _Star extends StatelessWidget {
  const _Star({required this.ayah, required this.points});

  static const size = 370.0;
  static const _center = Offset(size / 2, size / 2);
  static const _outer = 184.0;
  static const _frame = 176.0;
  static const _core = 52.0;

  /// بُعد محتوى كل رأس عن المركز.
  static const _contentRadius = 112.0;
  static const _pointBox = 140.0;

  final Ayah ayah;

  /// محتوى الرؤوس الثمانية، من الأعلى مع عقارب الساعة.
  final List<Widget> points;

  static double _angleOf(int index) => (index - 2) * math.pi / 4;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final onHeader = palette.onHeader;
    return SizedBox.square(
      dimension: size,
      child: ClipPath(
        // خارج النجمة للغطاء، ولمسه يغلق القائمة.
        clipper: const _StarClipper(),
        child: CustomPaint(
          painter: _StarPainter(palette),
          child: Stack(
            children: [
              for (final (index, point) in points.indexed)
                Positioned.fromRect(
                  rect: Rect.fromCenter(
                    center: _center +
                        Offset.fromDirection(_angleOf(index), _contentRadius),
                    width: _pointBox,
                    height: _pointBox,
                  ),
                  child: Semantics(
                    sortKey: OrdinalSortKey(index + 1),
                    child: ClipPath(
                      clipper: _PointClipper(_angleOf(index)),
                      child: Material(
                        type: MaterialType.transparency,
                        child: point,
                      ),
                    ),
                  ),
                ),
              Positioned.fromRect(
                rect: Rect.fromCircle(center: _center, radius: _core),
                child: Semantics(
                  label: ayah.title,
                  header: true,
                  sortKey: const OrdinalSortKey(0),
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('الآية', style: AppText.display(13, 16, onHeader)),
                        Text(
                          ayah.number.toArabic(),
                          style: AppText.display(22, 26, onHeader),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter(this.palette);

  final AppPalette palette;

  @override
  void paint(Canvas canvas, Size size) {
    const center = _Star._center;
    Paint line(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    final outer = eightPointStar(center, _Star._outer);
    final core = eightPointStar(center, _Star._core);
    canvas
      ..drawPath(outer, Paint()..color = palette.sheet)
      ..drawPath(outer, line(palette.ochre, 1.5))
      ..drawPath(
        eightPointStar(center, _Star._frame),
        line(palette.gold.withValues(alpha: .7), .8),
      );
    final divider = line(palette.onHeader.withValues(alpha: .2), 1);
    for (var k = 0; k < 8; k++) {
      final angle = (k + .5) * math.pi / 4;
      canvas.drawLine(
        center + Offset.fromDirection(angle, 44),
        center + Offset.fromDirection(angle, 131),
        divider,
      );
    }
    canvas
      ..drawPath(core, Paint()..color = palette.archPast)
      ..drawPath(core, line(palette.gold, 1));
  }

  @override
  bool shouldRepaint(_StarPainter old) => old.palette != palette;
}

class _StarClipper extends CustomClipper<Path> {
  const _StarClipper();

  @override
  Path getClip(Size size) =>
      eightPointStar(size.center(Offset.zero), size.width / 2);

  @override
  bool shouldReclip(_StarClipper old) => false;
}

/// ثُمن النجمة المتجه إلى [angle] دون قلبها، فاللمس يشمل الرأس كله.
class _PointClipper extends CustomClipper<Path> {
  const _PointClipper(this.angle);

  final double angle;

  @override
  Path getClip(Size size) {
    final center = size.center(Offset.zero) -
        Offset.fromDirection(angle, _Star._contentRadius);
    final wedge = Path()
      ..addPolygon(
        [
          center,
          center + Offset.fromDirection(angle - math.pi / 8, 260),
          center + Offset.fromDirection(angle + math.pi / 8, 260),
        ],
        true,
      );
    final ring = Path.combine(
      PathOperation.difference,
      eightPointStar(center, _Star._frame),
      eightPointStar(center, _Star._core),
    );
    return Path.combine(PathOperation.intersect, wedge, ring);
  }

  @override
  bool shouldReclip(_PointClipper old) => old.angle != angle;
}

class _Action extends StatelessWidget {
  const _Action(
    this.icon,
    this.label,
    this.onTap, {
    this.color,
    this.semanticLabel,
  });

  final AppIcons icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final onHeader = context.palette.onHeader;
    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(icon, color: color ?? onHeader),
            const SizedBox(height: 5),
            Text(
              label,
              semanticsLabel: semanticLabel,
              style: AppText.body(13, 18, onHeader),
            ),
          ],
        ),
      ),
    );
  }
}

/// يشغل رأس «الكلمات» مع غير حفص، إذ لا بيان لكلماته.
class _RiwayahName extends StatelessWidget {
  const _RiwayahName(this.riwayah);

  final Riwayah riwayah;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          'رواية\n${riwayah.label.split(' ').first}',
          textAlign: TextAlign.center,
          style: AppText.body(13, 20, context.palette.onHeaderMuted),
        ),
      );
}

class _Ribbon extends StatelessWidget {
  const _Ribbon({
    required this.ribbon,
    required this.isSet,
    required this.onTap,
  });

  final ReadingRibbon ribbon;
  final bool isSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        enabled: true,
        toggled: isSet,
        child: Tooltip(
          message: 'علامة ${ribbon.label}',
          child: InkWell(
            onTap: onTap,
            child: Center(child: RibbonIcon(ribbon, isFilled: isSet)),
          ),
        ),
      );
}
