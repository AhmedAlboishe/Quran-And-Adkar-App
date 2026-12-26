import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';

/// لوح يصعد من أسفل صفحة القراءة دون أن يحجبها.
class ReaderPanelShell extends StatelessWidget {
  const ReaderPanelShell({
    super.key,
    required this.isVisible,
    required this.child,
  });

  final bool isVisible;
  final Widget child;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
        excluding: !isVisible,
        child: IgnorePointer(
          ignoring: !isVisible,
          child: AnimatedSlide(
            duration: AppMotion.sheet,
            curve: AppMotion.curve,
            offset: Offset(0, isVisible ? 0 : 1),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Material(
                  color: context.palette.sheet,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(16)),
                  clipBehavior: Clip.antiAlias,
                  child: SafeArea(
                    top: false,
                    minimum: const EdgeInsets.only(bottom: 8),
                    child: child,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
}
