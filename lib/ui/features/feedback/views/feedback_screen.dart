import 'package:get/get.dart';

import '../../../../app/routes.dart';
import '../../../../domain/models/feedback.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/eight_point_star.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/feedback_view_model.dart';
import '../widgets/feedback_compose_sheet.dart';
import '../widgets/feedback_state.dart';

/// ملاحظات المستخدم، وزر لإرسال غيرها.
class FeedbackScreen extends StatelessWidget {
  const FeedbackScreen({super.key});

  Future<void> _compose(BuildContext context) async {
    final outcome = await showFeedbackComposer(context);
    if (outcome != null && context.mounted) showSendOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StatusBarStyle(
      background: palette.brightness,
      child: Scaffold(
        body: GetBuilder<FeedbackViewModel>(
          builder: (model) => Column(
            children: [
              Expanded(
                child: RefreshIndicator(
                  color: palette.accent,
                  backgroundColor: palette.field,
                  onRefresh: model.refreshNotes,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: context.pagePadding.copyWith(
                      top: MediaQuery.paddingOf(context).top + 4,
                      bottom: 24,
                    ),
                    children: [
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppBackButton(),
                      ),
                      const PageTitle('الملاحظات'),
                      const SizedBox(height: 4),
                      Text(
                        model.notes.isEmpty
                            ? 'أرسل اقتراحك أو أبلغ عن مشكلة.'
                            : 'المس الملاحظة لترى الردود وتتابعها.',
                        style: AppText.body(15, 26, palette.textMuted),
                      ),
                      if (model.isOutdated)
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'تعذّر جلب آخر الردود. اسحب للأسفل لإعادة المحاولة.',
                            style: AppText.body(14, 24, palette.text),
                          ),
                        ),
                      const SizedBox(height: 12),
                      if (model.notes.isEmpty) const _Empty(),
                      for (final note in model.notes) _NoteRow(note),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: context.pagePadding.copyWith(
                  top: 8,
                  bottom: MediaQuery.paddingOf(context).bottom + 12,
                ),
                child: PrimaryButton(
                  'اكتب ملاحظة',
                  onPressed: () => _compose(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 72),
      child: Column(
        children: [
          StarIcon(
            size: 104,
            color: palette.outline,
            child: AppIcon(AppIcons.send, size: 32, color: palette.accent),
          ),
          const SizedBox(height: 20),
          Text(
            'لم ترسل أي ملاحظة بعد',
            textAlign: TextAlign.center,
            style: AppText.display(20, 32, palette.text),
          ),
          Text(
            'ملاحظاتك وردودها تُحفظ هنا.',
            textAlign: TextAlign.center,
            style: AppText.body(15, 26, palette.textMuted),
          ),
        ],
      ),
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow(this.note);

  final FeedbackNote note;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final muted = AppText.body(14, 24, palette.textMuted);
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: () => AppRoutes.openFeedbackNote(note.token),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: palette.hairline)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 6,
            children: [
              Text(
                note.message.body,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(16, 28, palette.text),
              ),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: 16,
                children: [
                  FeedbackState(note),
                  if (note.hasUnread)
                    Text(
                      'ردّ جديد',
                      style: AppText.body(14, 24, palette.accent),
                    )
                  else
                    Text(note.message.sentAt.arabicDate, style: muted),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
