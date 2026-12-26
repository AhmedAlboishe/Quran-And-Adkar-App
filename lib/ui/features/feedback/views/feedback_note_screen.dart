import 'package:get/get.dart';

import '../../../../domain/models/feedback.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/feedback_note_view_model.dart';
import '../widgets/feedback_media.dart';
import '../widgets/feedback_state.dart';

/// الملاحظة وردودها، وحقل لمتابعتها.
class FeedbackNoteScreen extends StatelessWidget {
  const FeedbackNoteScreen({super.key});

  Future<void> _retry(BuildContext context, FeedbackMessage message) async {
    final outcome = await Get.find<FeedbackNoteViewModel>().retry(message);
    if (context.mounted) showSendOutcome(context, outcome);
  }

  Future<void> _discard(BuildContext context, FeedbackMessage message) async {
    final model = Get.find<FeedbackNoteViewModel>();
    await model.discard(message);
    if (context.mounted && model.note == null) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return StatusBarStyle(
      background: palette.brightness,
      child: Scaffold(
        body: GetBuilder<FeedbackNoteViewModel>(
          builder: (model) {
            final note = model.note;
            if (note == null) return const SizedBox.expand();
            return Column(
              children: [
                Padding(
                  padding: context.pagePadding.copyWith(
                    top: MediaQuery.paddingOf(context).top + 4,
                    bottom: 8,
                  ),
                  child: Row(
                    children: [
                      const AppBackButton(),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'الملاحظة',
                            style: AppText.display(20, 32, palette.text),
                          ),
                        ),
                      ),
                      FeedbackState(note),
                    ],
                  ),
                ),
                Expanded(
                  child: RefreshIndicator(
                    color: palette.accent,
                    backgroundColor: palette.field,
                    onRefresh: model.refreshNote,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: context.pagePadding.copyWith(top: 8, bottom: 16),
                      children: [
                        for (final message in model.messages)
                          _Message(
                            message,
                            isBusy: model.isSending,
                            onRetry: () => _retry(context, message),
                            onDiscard: () => _discard(context, message),
                          ),
                        if (note.attachmentCount > 0)
                          Text(
                            'معها مرفقات تُرفع عند إرسالها.',
                            style: AppText.body(14, 24, palette.textMuted),
                          ),
                      ],
                    ),
                  ),
                ),
                if (note.delivery == Delivery.sent) const _ReplyBar(),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// رسالة المستخدم في جهة، ورسالة المشرف في الجهة المقابلة.
class _Message extends StatelessWidget {
  const _Message(
    this.message, {
    required this.isBusy,
    required this.onRetry,
    required this.onDiscard,
  });

  final FeedbackMessage message;
  final bool isBusy;
  final VoidCallback onRetry;
  final VoidCallback onDiscard;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isMine = !message.isFromAdmin;
    final text = isMine ? palette.onPrimary : palette.text;
    final muted = AppText.body(13, 22, palette.textMuted);
    const corner = Radius.circular(14);
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Align(
        alignment: isMine
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: FractionallySizedBox(
          widthFactor: .86,
          child: Column(
            crossAxisAlignment:
                isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isMine ? palette.primary : palette.field,
                  border: isMine ? null : Border.all(color: palette.hairline),
                  borderRadius: BorderRadiusDirectional.only(
                    topStart: isMine ? corner : Radius.zero,
                    topEnd: isMine ? Radius.zero : corner,
                    bottomStart: corner,
                    bottomEnd: corner,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    if (message.body.isNotEmpty)
                      SelectableText(
                        message.body,
                        style: AppText.body(16, 28, text),
                      ),
                    if (message.mediaUrls.isNotEmpty)
                      FeedbackMediaRow(message.mediaUrls),
                  ],
                ),
              ),
              if (message.delivery == Delivery.sent)
                Text(
                  '${isMine ? 'أنت' : 'المشرف'}، '
                  '${message.sentAt.arabicDate}، ${message.sentAt.arabicTime}',
                  style: muted,
                )
              else if (isBusy)
                Text('تُرسل الآن', style: muted)
              else ...[
                Text(
                  message.delivery == Delivery.waiting
                      ? 'تُرسل تلقائياً عند عودة الاتصال'
                      : 'لم يقبلها الخادم',
                  style: muted,
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    PlainTextButton(
                      'أرسل الآن',
                      color: palette.accent,
                      onPressed: onRetry,
                    ),
                    PlainTextButton(
                      'حذف',
                      onPressed: onDiscard,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ReplyBar extends StatefulWidget {
  const _ReplyBar();

  @override
  State<_ReplyBar> createState() => _ReplyBarState();
}

class _ReplyBarState extends State<_ReplyBar> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final outcome = await Get.find<FeedbackNoteViewModel>().reply(_text.text);
    if (!mounted) return;
    if (outcome != SendOutcome.refused) _text.clear();
    // الرد المرسل يظهر في المحادثة، فلا يحتاج تنبيهاً.
    if (outcome != SendOutcome.sent) showSendOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: palette.hairline)),
      ),
      child: Padding(
        padding: context.pagePadding.copyWith(top: 12, bottom: bottom + 12),
        child: GetBuilder<FeedbackNoteViewModel>(
          builder: (model) => Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            spacing: 8,
            children: [
              Expanded(
                child: TextField(
                  controller: _text,
                  enabled: !model.isSending,
                  minLines: 1,
                  maxLines: 4,
                  maxLength: 8000,
                  style: AppText.body(16, 26, palette.text),
                  decoration: fieldDecoration(palette, hint: 'اكتب متابعة'),
                ),
              ),
              ValueListenableBuilder(
                valueListenable: _text,
                builder: (context, value, _) => AppIconButton(
                  AppIcons.send,
                  tooltip: 'إرسال',
                  color: palette.accent,
                  isBusy: model.isSending,
                  onPressed: model.isSending || value.text.trim().isEmpty
                      ? null
                      : _send,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
