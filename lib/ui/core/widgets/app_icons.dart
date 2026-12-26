import 'package:flutter_svg/flutter_svg.dart';

import '../material.dart';
import '../theme/app_palette.dart';

/// أيقونات التطبيق المرسومة له، بحجم 24.
enum AppIcons {
  contents('icons/index'),
  search('icons/search'),
  tajweed('icons/tajweed'),
  mic('icons/mic'),
  autoScroll('icons/auto_scroll'),
  headphones('icons/headphones'),
  settings('nav/settings'),
  play('icons/play'),
  pause('icons/pause'),
  next('icons/next'),
  previous('icons/previous'),
  stop('icons/stop'),
  close('icons/close'),
  download('icons/download'),
  delete('icons/delete'),
  eye('icons/eye'),
  replay('icons/replay'),
  listenOnwards('icons/listen_onwards'),
  tafsir('icons/tafsir'),
  words('icons/words'),
  copy('icons/copy'),
  send('icons/send'),
  image('icons/image'),
  video('icons/video');

  const AppIcons(this._file);

  final String _file;

  String get asset => 'assets/$_file.svg';
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size = 22, this.color});

  final AppIcons icon;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
        icon.asset,
        width: size,
        height: size,
        excludeFromSemantics: true,
        colorFilter: ColorFilter.mode(
          color ?? context.palette.text,
          BlendMode.srcIn,
        ),
      );
}

/// زر أيقونة مساحة لمسه 44، واسمه يظهر بالضغط المطوّل.
class AppIconButton extends StatelessWidget {
  const AppIconButton(
    this.icon, {
    super.key,
    required this.tooltip,
    required this.onPressed,
    this.size = 22,
    this.color,
    this.isBusy = false,
  });

  final AppIcons icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;
  final Color? color;

  /// يعرض دائرة انتظار مكان الأيقونة، ويبقى الزر قابلاً للضغط.
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? context.palette.text;
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      // دون الحشو الذي يضيفه Material، فالأزرار السبعة تسعها شاشة ٣٢٠.
      style: IconButton.styleFrom(
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      constraints: const BoxConstraints.tightFor(width: 44, height: 44),
      padding: EdgeInsets.zero,
      icon: isBusy
          ? SizedBox.square(
              dimension: size,
              child: CircularProgressIndicator(strokeWidth: 2, color: tint),
            )
          : AppIcon(
              icon,
              size: size,
              color: onPressed == null ? tint.withValues(alpha: .4) : tint,
            ),
    );
  }
}
