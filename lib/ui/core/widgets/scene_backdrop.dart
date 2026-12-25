import '../material.dart';
import '../ornaments/merlons.dart';
import '../theme/app_palette.dart';

/// مشهد المسجد الأقصى وفوقه محتوى متغيّر الطول.
///
/// الصورة مثبّتة في الأسفل، وتمتد سماؤها فوقها بلونها كلما طال المحتوى،
/// فلا يغطي النص المباني.
class SceneBackdrop extends StatelessWidget {
  const SceneBackdrop({super.key, required this.child});

  final Widget child;

  static const _imageRatio = 390 / 600;

  /// المساحة المحجوزة للمباني من ارتفاع الصورة.
  static const _buildingsRatio = 282 / 600;

  static const maxWidth = 600.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth.clamp(0.0, maxWidth);
        final imageHeight = width / _imageRatio;
        return Center(
          child: SizedBox(
            width: width,
            child: ColoredBox(
              color: palette.sky,
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    height: imageHeight,
                    child: Image.asset(
                      palette.sceneAsset,
                      fit: BoxFit.fill,
                      excludeFromSemantics: true,
                      gaplessPlayback: true,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: imageHeight * _buildingsRatio,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: imageHeight * (1 - _buildingsRatio),
                      ),
                      child: child,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: MerlonEdge(color: palette.background, height: 18),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
