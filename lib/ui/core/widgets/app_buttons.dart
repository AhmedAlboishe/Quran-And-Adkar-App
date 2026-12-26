import '../material.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';

/// زر نصّي بلا إطار، ومساحة لمسه 44 على الأقل.
class PlainTextButton extends StatelessWidget {
  const PlainTextButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.color,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) => TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: color ?? context.palette.text,
          minimumSize: const Size(44, 44),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          textStyle: AppText.body(14, 24),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Text(label),
      );
}

class PrimaryButton extends StatelessWidget {
  const PrimaryButton(this.label, {super.key, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.primary,
        foregroundColor: palette.onPrimary,
        minimumSize: const Size.fromHeight(52),
        elevation: 0,
        textStyle: AppText.body(16, 24, null, FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Text(label),
    );
  }
}

/// سهم الرجوع، محاذٍ لحافة المحتوى لا لحافة منطقة اللمس.
class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key, this.color, this.onPressed});

  final Color? color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => Transform.translate(
        offset: const Offset(14, 0),
        child: IconButton(
          tooltip: 'رجوع',
          onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
          constraints: const BoxConstraints.tightFor(width: 44, height: 44),
          padding: EdgeInsets.zero,
          icon: CustomPaint(
            painter: _ChevronPainter(color ?? context.palette.text),
            size: const Size.square(24),
          ),
        ),
      );
}

class _ChevronPainter extends CustomPainter {
  const _ChevronPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
        Path()
          ..addPolygon(
            const [
              Offset(8.2, 3.6),
              Offset(16.6, 12),
              Offset(8.2, 20.4),
              Offset(6.4, 18.6),
              Offset(13, 12),
              Offset(6.4, 5.4),
            ],
            true,
          ),
        Paint()..color = color,
      );

  @override
  bool shouldRepaint(_ChevronPainter old) => old.color != color;
}

/// زرّا النسخ والمشاركة المرافقان للنصوص.
class CopyShareActions extends StatelessWidget {
  const CopyShareActions({
    super.key,
    required this.color,
    required this.onCopy,
    required this.onShare,
  });

  final Color color;
  final VoidCallback onCopy;

  /// يستقبل موضع الزر على الشاشة، ويحتاجه iPad.
  final ValueChanged<Rect?> onShare;

  @override
  Widget build(BuildContext context) => Transform.translate(
        offset: const Offset(-8, 0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            PlainTextButton('نسخ', color: color, onPressed: onCopy),
            Builder(
              builder: (context) => PlainTextButton(
                'مشاركة',
                color: color,
                onPressed: () {
                  final box = context.findRenderObject() as RenderBox?;
                  onShare(
                    box == null
                        ? null
                        : box.localToGlobal(Offset.zero) & box.size,
                  );
                },
              ),
            ),
          ],
        ),
      );
}

/// زر زيادة أو إنقاص بجوار رقم.
class StepButton extends StatelessWidget {
  const StepButton({
    super.key,
    required this.symbol,
    required this.label,
    required this.onPressed,
  });

  final String symbol;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          fixedSize: const Size.square(48),
          minimumSize: const Size.square(48),
          padding: EdgeInsets.zero,
          backgroundColor: palette.field,
          foregroundColor: palette.text,
          side: BorderSide(color: palette.textMuted),
          textStyle: AppText.body(22, 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(symbol, semanticsLabel: label),
      ),
    );
  }
}
