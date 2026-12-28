import 'package:flutter/services.dart';

import '../../../domain/models/playback.dart';
import '../material.dart';
import '../theme/app_palette.dart';
import '../theme/app_text.dart';

/// هوامش الصفحة: 24 على الهاتف، وعمود مقروء في الوسط على الشاشات العريضة.
extension PageInsets on BuildContext {
  double get pageGutter {
    final width = MediaQuery.sizeOf(this).width;
    return width <= 600 ? 24 : (width - 552) / 2;
  }

  EdgeInsets get pagePadding => EdgeInsets.symmetric(horizontal: pageGutter);
}

/// يضبط لون أيقونات شريط الحالة بحسب ما تحتها.
class StatusBarStyle extends StatelessWidget {
  const StatusBarStyle({
    super.key,
    required this.background,
    required this.child,
  });

  final Brightness background;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final base = background == Brightness.dark
        ? SystemUiOverlayStyle.light
        : SystemUiOverlayStyle.dark;
    return AnnotatedRegion(
      value: base.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: context.palette.background,
        systemNavigationBarIconBrightness:
            context.palette.brightness == Brightness.dark
                ? Brightness.light
                : Brightness.dark,
      ),
      child: child,
    );
  }
}

class PageTitle extends StatelessWidget {
  const PageTitle(this.title, {super.key, this.color});

  final String title;
  final Color? color;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          title,
          style: AppText.display(28, 40, color ?? context.palette.text),
        ),
      );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key});

  final String title;

  @override
  Widget build(BuildContext context) => Semantics(
        header: true,
        child: Text(
          title,
          style: AppText.display(18, 28, context.palette.accent),
        ),
      );
}

void showMessage(BuildContext context, String message) =>
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1600),
        ),
      );

/// ينبّه إلى ما تعذّر من تشغيل أو تنزيل، ويسكت عند النجاح.
void showOutcome(BuildContext context, MediaOutcome outcome) {
  switch (outcome) {
    case MediaOutcome.done:
      break;
    case MediaOutcome.offline:
      showMessage(context, 'لا يوجد اتصال بالإنترنت');
    case MediaOutcome.unrecorded:
      showMessage(context, 'لا تسجيل لهذه السورة بصوت هذا القارئ');
    case MediaOutcome.failed:
      showMessage(context, 'لم يكتمل الطلب. أعد المحاولة');
  }
}
