import '../../../../domain/models/feedback.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';

/// حال الملاحظة بنجمة واسم: من الإرسال إلى الاكتمال.
class FeedbackState extends StatelessWidget {
  const FeedbackState(this.note, {super.key});

  final FeedbackNote note;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final (label, fill) = switch (note.delivery) {
      Delivery.waiting => ('تنتظر الاتصال', null),
      Delivery.refused => ('لم تُرسل', null),
      Delivery.sent => (
          note.status.label,
          switch (note.status) {
            FeedbackStatus.planned => null,
            FeedbackStatus.inProgress => palette.ochre,
            FeedbackStatus.complete => palette.accent,
          },
        ),
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        StarIcon(size: 16, color: fill ?? palette.outline, fill: fill),
        Text(label, style: AppText.body(14, 24, palette.text)),
      ],
    );
  }
}

/// يخبر المستخدم بمصير رسالته.
void showSendOutcome(BuildContext context, SendOutcome outcome) => showMessage(
      context,
      switch (outcome) {
        SendOutcome.sent => 'أُرسلت، جزاك الله خيراً',
        SendOutcome.queued => 'ستُرسل تلقائياً عند عودة الاتصال',
        SendOutcome.refused => 'تعذّر الإرسال. راجعها ثم أعد المحاولة',
      },
    );
