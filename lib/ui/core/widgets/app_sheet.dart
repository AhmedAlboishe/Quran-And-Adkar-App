import '../material.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';

/// يُبقي فوق الورقة موضعاً يُلمس فتُغلق.
const _maxHeightFactor = .92;

/// ورقة تصعد من أسفل الشاشة. مع [heightFactor] يكون ارتفاعها ثابتاً، ودونه
/// بقدر محتواها.
Future<T?> showAppSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  double? heightFactor,
}) {
  final palette = context.palette;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.background,
    barrierColor: palette.scrim,
    clipBehavior: Clip.antiAlias,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => heightFactor == null
        ? LayoutBuilder(
            builder: (context, constraints) => ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: constraints.maxHeight * _maxHeightFactor,
              ),
              child: builder(context),
            ),
          )
        : FractionallySizedBox(
            heightFactor: heightFactor,
            child: builder(context),
          ),
  );
}

/// ورقة بعنوان ثابت ومحتوى يتمرّر، بقدر محتواها.
class SheetScroll extends StatelessWidget {
  const SheetScroll({
    super.key,
    required this.title,
    required this.children,
    this.actions = const [],
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SheetTitle(title, actions: actions),
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                24,
                8,
                24,
                20 + MediaQuery.paddingOf(context).bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      );
}

class SheetTitle extends StatelessWidget {
  const SheetTitle(this.title, {super.key, this.actions = const []});

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 14, 13, 4),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: AppText.display(22, 34, context.palette.text),
                  ),
                ),
              ),
              ...actions,
            ],
          ),
        ),
      );
}
