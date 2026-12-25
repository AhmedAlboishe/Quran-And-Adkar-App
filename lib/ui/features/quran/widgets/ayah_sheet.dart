import '../../../../domain/models/reading_ribbon.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';

/// خيارات الآية المحددة، تصعد من أسفل الصفحة.
class AyahSheet extends StatelessWidget {
  const AyahSheet({
    super.key,
    required this.isVisible,
    required this.title,
    required this.ribbons,
    required this.onRibbon,
    required this.onListen,
    required this.onListenOnwards,
    required this.onTafsir,
    required this.onCopy,
  });

  final bool isVisible;
  final String title;
  final Set<ReadingRibbon> ribbons;
  final ValueChanged<ReadingRibbon> onRibbon;
  final VoidCallback onListen;
  final VoidCallback onListenOnwards;
  final VoidCallback onTafsir;
  final VoidCallback onCopy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    return ExcludeSemantics(
      excluding: !isVisible,
      child: IgnorePointer(
        ignoring: !isVisible,
        child: AnimatedSlide(
          duration: AppMotion.sheet,
          curve: AppMotion.curve,
          offset: Offset(0, isVisible ? 0 : 1),
          child: Material(
            color: palette.sheet,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            clipBehavior: Clip.antiAlias,
            child: SafeArea(
              top: false,
              minimum: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 6, 24, 0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: AppText.display(18, 44, color),
                          ),
                        ),
                        Transform.translate(
                          offset: const Offset(-13, 0),
                          child: Row(
                            children: [
                              for (final ribbon in ReadingRibbon.values)
                                _RibbonButton(
                                  ribbon: ribbon,
                                  isSet: ribbons.contains(ribbon),
                                  onTap: () => onRibbon(ribbon),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        for (final (label, action) in [
                          ('استماع', onListen),
                          ('استماع متتابع', onListenOnwards),
                          ('تفسير', onTafsir),
                          ('نسخ', onCopy),
                        ])
                          PlainTextButton(
                            label,
                            color: color,
                            onPressed: action,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RibbonButton extends StatelessWidget {
  const _RibbonButton({
    required this.ribbon,
    required this.isSet,
    required this.onTap,
  });

  final ReadingRibbon ribbon;
  final bool isSet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        toggled: isSet,
        child: IconButton(
          tooltip: 'علامة ${ribbon.label}',
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          onPressed: onTap,
          icon: CustomPaint(
            size: const Size(18, 26),
            painter: _RibbonPainter(Color(ribbon.color), isSet),
          ),
        ),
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
