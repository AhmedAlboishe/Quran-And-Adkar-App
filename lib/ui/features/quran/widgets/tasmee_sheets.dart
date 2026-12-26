import 'package:get/get.dart';

import '../../../../domain/models/tasmee.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/tasmee_view_model.dart';

Future<void> showTasmeeSettings(BuildContext context) => showAppSheet(
      context,
      builder: (context) => GetBuilder<TasmeeViewModel>(
        builder: (model) => SheetScroll(
          title: 'إعدادات التسميع',
          children: [
            const SectionTitle('الطريقة'),
            for (final mode in TasmeeStyleMode.values)
              ChoiceRow(
                label: mode.label,
                note: mode.note,
                isSelected: mode == model.mode,
                onTap: () => model.setMode(mode),
              ),
            if (model.mode == TasmeeStyleMode.corrector) ...[
              const SizedBox(height: 8),
              ToggleRow(
                label: 'المتابعة دون توقف',
                note: 'يلوّن الكلمة الخاطئة ويمضي في الاستماع',
                value: model.keepsGoing,
                onChanged: model.setKeepsGoing,
              ),
            ],
            const SizedBox(height: 24),
            const SectionTitle('المراجعة'),
            for (final rigor in TasmeeRigor.values)
              ChoiceRow(
                label: rigor.label,
                note: rigor.note,
                isSelected: rigor == model.rigor,
                onTap: () => model.setRigor(rigor),
              ),
          ],
        ),
      ),
    );

/// ما أخطأ فيه القارئ، مرتّباً كما قرأ.
Future<void> showTasmeeReport(BuildContext context, TasmeeReport report) =>
    showAppSheet(
      context,
      builder: (context) {
        final palette = context.palette;
        return SheetScroll(
          title: 'نتيجة التسميع',
          children: [
            if (report.message.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  report.message,
                  style: AppText.body(16, 28, palette.text),
                ),
              ),
            if (report.mistakes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  [
                    for (final kind in MistakeKind.values)
                      if (report.countOf(kind) case final count when count > 0)
                        '${kind.label}: ${count.toArabic()}',
                  ].join('، '),
                  style: AppText.body(15, 26, palette.textMuted),
                ),
              ),
            for (final mistake in report.mistakes) _MistakeRow(mistake),
            const SizedBox(height: 16),
            Text(
              'المراجعة آلية وقد تخطئ، ولا تغني عن القراءة على شيخ متقن.',
              style: AppText.body(13, 22, palette.textMuted),
            ),
          ],
        );
      },
    );

class _MistakeRow extends StatelessWidget {
  const _MistakeRow(this.mistake);

  final TasmeeMistake mistake;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: palette.hairline)),
      ),
      child: Row(
        spacing: 16,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              mistake.word,
              style: AppText.quran(24, 44, palette.text),
            ),
          ),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mistake.description.toArabicDigits(),
                  style: AppText.body(15, 25, palette.accent),
                ),
                if (mistake.place.isNotEmpty)
                  Text(
                    mistake.place,
                    style: AppText.body(13, 22, palette.textMuted),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// كلمة أخطأ فيها القارئ: يسمعها صحيحة ويعيدها.
Future<void> showWordCorrection(BuildContext context, TasmeeViewModel model) =>
    showAppSheet(context, builder: (context) => _WordCorrection(model));

class _WordCorrection extends StatefulWidget {
  const _WordCorrection(this.model);

  final TasmeeViewModel model;

  @override
  State<_WordCorrection> createState() => _WordCorrectionState();
}

class _WordCorrectionState extends State<_WordCorrection> {
  late final _correction = widget.model.correction!;
  late final VoidCallback _stopListening;
  bool _isClosing = false;

  @override
  void initState() {
    super.initState();
    _stopListening = widget.model.addListener(_changed);
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  Future<void> _changed() async {
    setState(() {});
    if (_isClosing) return;
    final isGone = widget.model.correction == null;
    if (!isGone && widget.model.isWordRight != true) return;
    _isClosing = true;
    // يرى القارئ أنه أصاب قبل أن يُستأنف الاستماع.
    if (!isGone) await Future<void>.delayed(const Duration(milliseconds: 900));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final model = widget.model;
    final (expected, heard) = (_correction.expected, _correction.heard);
    return SheetScroll(
      title: 'أعد الكلمة',
      children: [
        Text.rich(
          TextSpan(
            children: [
              if (_correction.previousWord.isNotEmpty)
                TextSpan(
                  text: '${_correction.previousWord} ',
                  style: TextStyle(color: palette.textMuted),
                ),
              TextSpan(text: _correction.word),
            ],
          ),
          textAlign: TextAlign.center,
          style: AppText.quran(34, 68, palette.accent),
        ),
        const SizedBox(height: 8),
        Text(
          [
            'خطأ في ال${_correction.kind.label}',
            if (expected != null && heard != null)
              'المطلوب «$expected» والمسموع «$heard»',
          ].join('. '),
          textAlign: TextAlign.center,
          style: AppText.body(15, 26, palette.textMuted),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 28,
          child: Text(
            model.isHearingWord
                ? 'يستمع إليك'
                : switch (model.isWordRight) {
                    true => 'أحسنت، قراءة صحيحة',
                    false => 'لم تُصب بعد. استمع إليها ثم أعدها',
                    null => '',
                  },
            textAlign: TextAlign.center,
            style: AppText.body(16, 28, palette.text),
          ),
        ),
        const SizedBox(height: 12),
        PrimaryButton(
          'أعد القراءة',
          onPressed: model.isHearingWord ? null : model.retryWord,
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              onPressed: model.isHearingWord
                  ? null
                  : () async {
                      final outcome = await model.pronounceWord();
                      if (context.mounted) showOutcome(context, outcome);
                    },
              style: TextButton.styleFrom(
                foregroundColor: palette.text,
                minimumSize: const Size(44, 44),
                padding: const EdgeInsets.symmetric(horizontal: 8),
                textStyle: AppText.body(14, 24),
              ),
              icon: AppIcon(AppIcons.play, size: 14, color: palette.text),
              label: const Text('اسمع النطق'),
            ),
            PlainTextButton(
              'تجاوز الكلمة',
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ],
    );
  }
}
