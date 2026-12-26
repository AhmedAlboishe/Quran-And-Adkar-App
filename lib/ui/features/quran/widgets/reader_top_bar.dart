import '../../../../domain/models/riwayah.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';

/// شريط أدوات القراءة. ينزل فوق الصفحة عند لمسها ويختفي بلمسة أخرى.
class ReaderTopBar extends StatelessWidget {
  const ReaderTopBar({
    super.key,
    required this.isVisible,
    required this.isReady,
    required this.riwayah,
    required this.onIndex,
    required this.onTajweed,
    required this.onTasmee,
    required this.onAutoScroll,
    required this.onSettings,
  });

  final bool isVisible;

  /// قبل تحميل المصحف لا يعمل إلا الرجوع.
  final bool isReady;

  /// ألوان التجويد والتسميع لحفص وحده.
  final Riwayah riwayah;
  final VoidCallback onIndex;
  final VoidCallback onTajweed;
  final VoidCallback onTasmee;
  final VoidCallback onAutoScroll;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    Widget button(AppIcons icon, String label, VoidCallback onPressed) =>
        AppIconButton(
          icon,
          tooltip: label,
          color: color,
          onPressed: isReady ? onPressed : null,
        );
    return ExcludeSemantics(
      excluding: !isVisible,
      child: IgnorePointer(
        ignoring: !isVisible,
        child: AnimatedSlide(
          duration: AppMotion.sheet,
          curve: AppMotion.curve,
          offset: Offset(0, isVisible ? 0 : -1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Material(
                color: palette.header,
                child: SafeArea(
                  bottom: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 2),
                    child: Row(
                      children: [
                        Transform.translate(
                          // يلغي إزاحة السهم، فحافته هنا حافة الزر.
                          offset: const Offset(-14, 0),
                          child: AppBackButton(
                            color: color,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                        button(AppIcons.contents, 'الفهرس والبحث', onIndex),
                        const Spacer(),
                        if (riwayah.isHafs) ...[
                          button(
                            AppIcons.tajweed,
                            'ألوان التجويد',
                            onTajweed,
                          ),
                          button(AppIcons.mic, 'التسميع', onTasmee),
                        ],
                        button(
                          AppIcons.autoScroll,
                          'التمرير التلقائي',
                          onAutoScroll,
                        ),
                        button(
                          AppIcons.settings,
                          'إعدادات القراءة',
                          onSettings,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              RotatedBox(
                quarterTurns: 2,
                child: MerlonEdge(color: palette.header, height: 10),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
