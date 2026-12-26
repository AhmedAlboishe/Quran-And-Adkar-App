import 'dart:io';

import 'package:get/get.dart';

import '../../../../domain/models/feedback.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_field.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../view_models/feedback_view_model.dart';
import 'feedback_media.dart';

/// يفتح ورقة الكتابة، ويعيد مصير الملاحظة إن أُرسلت.
Future<SendOutcome?> showFeedbackComposer(BuildContext context) =>
    showAppSheet<SendOutcome>(
      context,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: const _Composer(),
      ),
    );

class _Composer extends StatefulWidget {
  const _Composer();

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _model = Get.find<FeedbackViewModel>();
  final _form = GlobalKey<FormState>();
  bool _wasRefused = false;

  /// سبب تعذّر إرفاق ملف.
  String? _problem;

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _wasRefused = false);
    final outcome = await _model.send();
    if (!mounted) return;
    if (outcome == SendOutcome.refused) {
      setState(() => _wasRefused = true);
    } else {
      Navigator.pop(context, outcome);
    }
  }

  Future<void> _attach(Future<String?> Function() add) async {
    final problem = await add();
    // التنبيه أسفل الشاشة تحجبه الورقة، فيظهر فيها.
    if (mounted) setState(() => _problem = problem);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = AppText.body(14, 24, palette.text);
    final input = AppText.body(16, 26, palette.text);
    final hint = AppText.body(13, 22, palette.textMuted);
    return GetBuilder<FeedbackViewModel>(
      builder: (model) => Form(
        key: _form,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: SheetScroll(
          title: 'ملاحظة جديدة',
          children: [
            Text('ملاحظتك', style: label),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: model.message,
              onChanged: (value) => model.message = value,
              validator: FeedbackViewModel.validateMessage,
              enabled: !model.isSending,
              minLines: 5,
              maxLines: 8,
              maxLength: FeedbackViewModel.maxLength,
              style: input,
              decoration: fieldDecoration(
                palette,
                hint: 'اقتراح، أو مشكلة واجهتك وكيف حدثت',
              ),
            ),
            const SizedBox(height: 16),
            Text('بريدك للتواصل (اختياري)', style: label),
            const SizedBox(height: 8),
            TextFormField(
              initialValue: model.email,
              onChanged: (value) => model.email = value,
              validator: FeedbackViewModel.validateEmail,
              enabled: !model.isSending,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autocorrect: false,
              textDirection: TextDirection.ltr,
              style: input,
              decoration: fieldDecoration(palette),
            ),
            const SizedBox(height: 12),
            _Attachments(model: model, onAttach: _attach),
            if (_problem case final problem?) Text(problem, style: label),
            const SizedBox(height: 16),
            if (_wasRefused) ...[
              Text(
                'لم يقبل الخادم الملاحظة. راجعها ثم أعد الإرسال.',
                style: label,
              ),
              const SizedBox(height: 8),
            ],
            PrimaryButton(
              switch ((model.isSending, model.uploadFraction)) {
                (false, _) => 'إرسال',
                (true, final fraction?) when fraction < 1 =>
                  'يرفع المرفقات ${(fraction * 100).round().toArabic()}٪',
                _ => 'يُرسل الآن',
              },
              onPressed: model.isSending ? null : _send,
            ),
            const SizedBox(height: 12),
            Text(
              'يُرسل معها إصدار التطبيق ونظام جهازك وإصداره.',
              textAlign: TextAlign.center,
              style: hint,
            ),
          ],
        ),
      ),
    );
  }
}

class _Attachments extends StatelessWidget {
  const _Attachments({required this.model, required this.onAttach});

  final FeedbackViewModel model;
  final void Function(Future<String?> Function() add) onAttach;

  static const _max = FeedbackViewModel.maxAttachments;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                model.attachments.isEmpty
                    ? 'صور أو فيديو (حتى ${_max.toArabic()})'
                    : 'المرفقات ${model.attachments.length.toArabic()} '
                        'من ${_max.toArabic()}',
                style: AppText.body(14, 24, palette.text),
              ),
            ),
            AppIconButton(
              AppIcons.image,
              tooltip: 'إرفاق صور',
              onPressed:
                  model.canAttach ? () => onAttach(model.addImages) : null,
            ),
            AppIconButton(
              AppIcons.video,
              tooltip: 'إرفاق فيديو',
              onPressed:
                  model.canAttach ? () => onAttach(model.addVideo) : null,
            ),
          ],
        ),
        if (model.attachments.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final attachment in model.attachments)
                Column(
                  children: [
                    MediaTile(
                      size: 72,
                      image: attachment.isVideo
                          ? null
                          : FileImage(File(attachment.path)),
                    ),
                    PlainTextButton(
                      'إزالة',
                      onPressed: model.isSending
                          ? null
                          : () => model.removeAttachment(attachment),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
