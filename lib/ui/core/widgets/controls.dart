import '../material.dart';
import '../ornaments/eight_point_star.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';
import '../theme/app_theme.dart';

/// تبويبات نصّية، والمختار منها تحته خط.
class AppTabs extends StatelessWidget {
  const AppTabs({
    super.key,
    required this.labels,
    required this.selected,
    required this.onSelected,
  });

  final List<String> labels;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      child: Row(
        children: [
          for (final (index, label) in labels.indexed)
            Expanded(
              child: Semantics(
                button: true,
                selected: index == selected,
                child: InkWell(
                  onTap: () => onSelected(index),
                  child: AnimatedContainer(
                    duration: AppMotion.quick,
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          width: 2,
                          color: index == selected
                              ? palette.accent
                              : palette.accent.withValues(alpha: 0),
                        ),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        label,
                        style: AppText.body(
                          15,
                          24,
                          index == selected
                              ? palette.accent
                              : palette.textMuted,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// سطر اختيار من عدة خيارات، علامته نجمة مملوءة.
class ChoiceRow extends StatelessWidget {
  const ChoiceRow({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.note,
    this.trailing,
  });

  final String label;
  final String? note;
  final bool isSelected;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Semantics(
      selected: isSelected,
      button: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.hairline)),
          ),
          child: Row(
            children: [
              StarIcon(
                size: 22,
                color: palette.outline,
                fill: isSelected ? palette.ochre : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.body(16, 26, palette.text)),
                    if (note case final note?)
                      Text(
                        note,
                        style: AppText.body(13, 21, palette.textMuted),
                      ),
                  ],
                ),
              ),
              if (trailing case final trailing?) trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// سطر تشغيل وإيقاف.
class ToggleRow extends StatelessWidget {
  const ToggleRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.note,
  });

  final String label;
  final String? note;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return MergeSemantics(
      child: InkWell(
        onTap: () => onChanged(!value),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: AppText.body(16, 26, palette.text)),
                    if (note case final note?)
                      Text(
                        note,
                        style: AppText.body(13, 21, palette.textMuted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Switch(
                value: value,
                onChanged: onChanged,
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                activeThumbColor: palette.onPrimary,
                activeTrackColor: palette.primary,
                inactiveThumbColor: palette.outline,
                inactiveTrackColor: palette.field,
                trackOutlineColor: WidgetStateProperty.resolveWith(
                  (states) => states.contains(WidgetState.selected)
                      ? palette.primary
                      : palette.outline,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// شريط تمرير رفيع مقبضه نجمة ثمانية.
class AppSlider extends StatelessWidget {
  const AppSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.semanticsLabel,
    this.onChangeEnd,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.activeColor,
    this.restColor,
    this.semanticsValue,
  });

  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double>? onChanged;
  final ValueChanged<double>? onChangeEnd;
  final Color? activeColor;
  final Color? restColor;
  final String semanticsLabel;
  final String Function(double value)? semanticsValue;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final active = activeColor ?? palette.accent;
    return MergeSemantics(
      child: Semantics(
        label: semanticsLabel,
        child: SliderTheme(
          data: SliderThemeData(
            trackHeight: 3,
            trackShape: const RectangularSliderTrackShape(),
            activeTrackColor: active,
            inactiveTrackColor: restColor ?? palette.progressRest,
            disabledActiveTrackColor: active,
            disabledInactiveTrackColor: restColor ?? palette.progressRest,
            thumbShape: _StarThumb(active),
            overlayColor: active.withValues(alpha: .12),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            activeTickMarkColor: Colors.transparent,
            inactiveTickMarkColor: Colors.transparent,
          ),
          child: Slider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
            onChangeEnd: onChangeEnd,
            semanticFormatterCallback: semanticsValue,
          ),
        ),
      ),
    );
  }
}

class _StarThumb extends SliderComponentShape {
  const _StarThumb(this.color);

  static const _radius = 10.0;

  final Color color;

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) =>
      const Size.fromRadius(_radius);

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) =>
      context.canvas.drawPath(
        eightPointStar(center, _radius),
        Paint()..color = color,
      );
}

/// تقدّم تنزيل. القيمة null تعني أن الحجم لم يُعرف بعد.
class DownloadProgress extends StatelessWidget {
  const DownloadProgress({
    super.key,
    required this.label,
    required this.value,
    this.color,
    this.textColor,
  });

  final String label;
  final double? value;
  final Color? color;
  final Color? textColor;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          label,
          style: AppText.body(14, 24, textColor ?? palette.textMuted),
        ),
        LinearProgressIndicator(
          value: value,
          minHeight: 3,
          color: color ?? palette.accent,
          backgroundColor: (color ?? palette.accent).withValues(alpha: .25),
        ),
      ],
    );
  }
}

/// حالة فارغة: سببها وما يفعله المستخدم.
class EmptyNote extends StatelessWidget {
  const EmptyNote(this.text, {super.key, this.action});

  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Column(
          spacing: 16,
          children: [
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppText.body(16, 28, context.palette.textMuted),
            ),
            if (action case final action?) action,
          ],
        ),
      );
}
