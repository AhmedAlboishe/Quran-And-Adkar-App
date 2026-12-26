import '../../../domain/models/playback.dart';
import '../../../utils/arabic_text.dart';
import '../material.dart';
import '../theme/app_text.dart';
import 'app_icons.dart';
import 'controls.dart';

/// «٣:٠٧» أو «١:٠٢:٠٩»
String formatDuration(Duration value) {
  String two(int n) => n.toString().padLeft(2, '0');
  final hours = value.inHours;
  final minutes = value.inMinutes % 60;
  final seconds = two(value.inSeconds % 60);
  return (hours > 0 ? '$hours:${two(minutes)}:$seconds' : '$minutes:$seconds')
      .toArabicDigits();
}

/// موضع التلاوة. يبقى المقبض حيث يسحبه المستمع حتى يتركه.
class PlaybackSlider extends StatefulWidget {
  const PlaybackSlider({
    super.key,
    required this.progress,
    required this.onSeek,
    required this.color,
    required this.restColor,
    required this.textColor,
    this.initial = PlaybackProgress.zero,
  });

  final Stream<PlaybackProgress> progress;
  final PlaybackProgress initial;
  final ValueChanged<Duration> onSeek;
  final Color color;
  final Color restColor;
  final Color textColor;

  @override
  State<PlaybackSlider> createState() => _PlaybackSliderState();
}

class _PlaybackSliderState extends State<PlaybackSlider> {
  // يعيد المستودع تدفقاً جديداً في كل قراءة، فنثبت على أوله.
  late final _progress = widget.progress;
  double? _dragged;

  @override
  Widget build(BuildContext context) => StreamBuilder(
        stream: _progress,
        builder: (context, snapshot) {
          final progress = snapshot.data ?? widget.initial;
          final fraction = _dragged ?? progress.fraction;
          final position = _dragged == null
              ? progress.position
              : progress.duration * fraction;
          Widget time(Duration value) => SizedBox(
                width: 52,
                child: Text(
                  formatDuration(value),
                  textAlign: TextAlign.center,
                  style: AppText.body(13, 20, widget.textColor),
                ),
              );
          // أدوات التشغيل لا تنعكس مع اتجاه الكتابة.
          return Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                time(position),
                Expanded(
                  child: AppSlider(
                    value: fraction,
                    activeColor: widget.color,
                    restColor: widget.restColor,
                    semanticsLabel: 'موضع التلاوة',
                    semanticsValue: (value) =>
                        formatDuration(progress.duration * value),
                    onChanged: progress.duration == Duration.zero
                        ? null
                        : (value) => setState(() => _dragged = value),
                    onChangeEnd: (value) {
                      widget.onSeek(progress.duration * value);
                      setState(() => _dragged = null);
                    },
                  ),
                ),
                time(progress.duration),
              ],
            ),
          );
        },
      );
}

/// السابق والتشغيل والتالي.
class TransportButtons extends StatelessWidget {
  const TransportButtons({
    super.key,
    required this.isPlaying,
    required this.color,
    required this.onToggle,
    required this.onNext,
    required this.onPrevious,
    required this.nextLabel,
    required this.previousLabel,
    this.isBusy = false,
    this.size = 28,
  });

  final bool isPlaying;
  final bool isBusy;
  final Color color;
  final double size;
  final VoidCallback onToggle;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final String nextLabel;
  final String previousLabel;

  @override
  Widget build(BuildContext context) => Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            AppIconButton(
              AppIcons.previous,
              tooltip: previousLabel,
              color: color,
              size: size * .78,
              onPressed: onPrevious,
            ),
            AppIconButton(
              isPlaying ? AppIcons.pause : AppIcons.play,
              tooltip: isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
              color: color,
              size: size,
              isBusy: isBusy,
              onPressed: onToggle,
            ),
            AppIconButton(
              AppIcons.next,
              tooltip: nextLabel,
              color: color,
              size: size * .78,
              onPressed: onNext,
            ),
          ],
        ),
      );
}
