import 'dart:async';

import 'package:video_player/video_player.dart';

import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';

/// مرفقات رسالة وصلت، تُلمس الواحدة فتملأ الشاشة.
class FeedbackMediaRow extends StatelessWidget {
  const FeedbackMediaRow(this.urls, {super.key});

  final List<String> urls;

  static bool _isVideo(String url) => const ['.mp4', '.webm', '.mov']
      .any(Uri.parse(url).path.toLowerCase().endsWith);

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final url in urls)
            Semantics(
              button: true,
              label: _isVideo(url) ? 'فيديو مرفق' : 'صورة مرفقة',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    fullscreenDialog: true,
                    builder: (_) =>
                        _MediaViewer(url: url, isVideo: _isVideo(url)),
                  ),
                ),
                child: MediaTile(
                  size: 96,
                  image: _isVideo(url) ? null : NetworkImage(url),
                ),
              ),
            ),
        ],
      );
}

/// مربع صورة، أو علامة فيديو إن لم تكن [image].
class MediaTile extends StatelessWidget {
  const MediaTile({super.key, required this.size, required this.image});

  final double size;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final sign = Center(
      child: AppIcon(
        image == null ? AppIcons.video : AppIcons.image,
        color: palette.textMuted,
      ),
    );
    return Container(
      width: size,
      height: size,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: palette.field,
        borderRadius: BorderRadius.circular(10),
      ),
      foregroundDecoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: palette.hairline),
      ),
      child: image == null
          ? sign
          : Image(
              image: ResizeImage(image!, width: (size * 3).round()),
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => sign,
            ),
    );
  }
}

class _MediaViewer extends StatelessWidget {
  const _MediaViewer({required this.url, required this.isVideo});

  final String url;
  final bool isVideo;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(
            children: [
              Positioned.fill(
                child: isVideo
                    ? _Video(url)
                    : InteractiveViewer(
                        maxScale: 4,
                        child: Image.network(
                          url,
                          loadingBuilder: (_, child, progress) =>
                              progress == null ? child : const _Waiting(),
                          errorBuilder: (_, __, ___) => const _Failure(),
                        ),
                      ),
              ),
              Align(
                alignment: AlignmentDirectional.topStart,
                child: AppIconButton(
                  AppIcons.close,
                  tooltip: 'إغلاق',
                  color: Colors.white,
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        ),
      );
}

class _Video extends StatefulWidget {
  const _Video(this.url);

  final String url;

  @override
  State<_Video> createState() => _VideoState();
}

class _VideoState extends State<_Video> {
  late final _player = VideoPlayerController.networkUrl(Uri.parse(widget.url));
  bool _hasFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_open());
  }

  Future<void> _open() async {
    try {
      await _player.initialize();
      if (mounted) await _player.play();
    } on Object {
      _hasFailed = true;
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_hasFailed) return const _Failure();
    if (!_player.value.isInitialized) return const _Waiting();
    return ValueListenableBuilder(
      valueListenable: _player,
      builder: (context, value, _) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Flexible(
            child: AspectRatio(
              aspectRatio: value.aspectRatio,
              child: VideoPlayer(_player),
            ),
          ),
          Row(
            children: [
              AppIconButton(
                value.isPlaying ? AppIcons.pause : AppIcons.play,
                tooltip: value.isPlaying ? 'إيقاف' : 'تشغيل',
                color: Colors.white,
                onPressed: value.isPlaying ? _player.pause : _player.play,
              ),
              Expanded(
                child: VideoProgressIndicator(
                  _player,
                  allowScrubbing: true,
                  padding: const EdgeInsets.only(left: 16),
                  colors: VideoProgressColors(
                    playedColor: AppPalette.night.accent,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting();

  @override
  Widget build(BuildContext context) => const Center(
        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
      );
}

class _Failure extends StatelessWidget {
  const _Failure();

  @override
  Widget build(BuildContext context) => Center(
        child: Text(
          'تعذّر فتح المرفق. تحقق من الاتصال',
          style: AppText.body(15, 24, Colors.white),
        ),
      );
}
