import 'package:flutter/services.dart';

import '../../../../domain/models/dhikr.dart';
import '../../../../utils/arabic_text.dart';
import '../../../../utils/dhikr_validator.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';

typedef DhikrDraft = ({String text, int repetition});

/// نافذة كتابة ذكر جديد أو تعديل [initial]. تعيد null عند الإلغاء.
Future<DhikrDraft?> showDhikrEditor(BuildContext context, {Dhikr? initial}) {
  final palette = context.palette;
  return showModalBottomSheet<DhikrDraft>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: palette.background,
    barrierColor: palette.scrim,
    constraints: const BoxConstraints(maxWidth: 600),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (context) => _DhikrEditor(initial: initial),
  );
}

class _DhikrEditor extends StatefulWidget {
  const _DhikrEditor({this.initial});

  final Dhikr? initial;

  @override
  State<_DhikrEditor> createState() => _DhikrEditorState();
}

class _DhikrEditorState extends State<_DhikrEditor> {
  final _formKey = GlobalKey<FormState>();
  late final _text = TextEditingController(text: widget.initial?.text);
  late final _repetition = TextEditingController(
    text: (widget.initial?.repetition ?? 1).toArabic(),
  );

  @override
  void dispose() {
    _text.dispose();
    _repetition.dispose();
    super.dispose();
  }

  void _step(int by) {
    final current = DhikrValidator.parseRepetition(_repetition.text) ?? 0;
    final next = (current + by).clamp(1, DhikrValidator.maxRepetition);
    _repetition.text = next.toArabic();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.pop<DhikrDraft>(
      context,
      (
        text: _text.text.trim(),
        repetition: DhikrValidator.parseRepetition(_repetition.text)!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = AppText.body(14, 24, palette.text);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        24,
        20,
        24,
        20 +
            MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom,
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteractionIfError,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.initial == null ? 'إضافة ذكر' : 'تعديل الذكر',
              style: AppText.display(22, 34, palette.text),
            ),
            const SizedBox(height: 16),
            Text('الذكر', style: label),
            const SizedBox(height: 8),
            TextFormField(
              controller: _text,
              validator: DhikrValidator.text,
              minLines: 3,
              maxLines: 6,
              style: AppText.dhikr(21, 40, palette.text),
              decoration: _decoration(palette, hint: 'اكتب الذكر هنا'),
            ),
            const SizedBox(height: 20),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Text('عدد التكرار', style: label),
                  ),
                ),
                _StepButton(
                  symbol: '+',
                  label: 'زيادة',
                  onPressed: () => _step(1),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 96,
                  child: TextFormField(
                    controller: _repetition,
                    validator: DhikrValidator.repetition,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp('[0-9٠-٩]')),
                      LengthLimitingTextInputFormatter(5),
                    ],
                    style: AppText.display(24, 32, palette.text),
                    decoration: _decoration(palette).copyWith(
                      filled: false,
                      contentPadding: const EdgeInsets.symmetric(vertical: 8),
                      enabledBorder: InputBorder.none,
                      errorMaxLines: 3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                _StepButton(
                  symbol: '−',
                  label: 'إنقاص',
                  onPressed: () => _step(-1),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              spacing: 8,
              children: [
                Expanded(child: PrimaryButton('حفظ', onPressed: _save)),
                SizedBox(
                  width: 96,
                  child: PlainTextButton(
                    'إلغاء',
                    onPressed: () => Navigator.pop(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  static InputDecoration _decoration(AppPalette palette, {String? hint}) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: color, width: width),
        );
    return InputDecoration(
      hintText: hint,
      hintStyle: AppText.dhikr(21, 40, palette.textMuted),
      errorStyle: AppText.body(13, 20, palette.text),
      filled: true,
      fillColor: palette.field,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      enabledBorder: border(palette.textMuted),
      focusedBorder: border(palette.accent, 2),
      errorBorder: border(palette.ochre, 2),
      focusedErrorBorder: border(palette.ochre, 2),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({
    required this.symbol,
    required this.label,
    required this.onPressed,
  });

  final String symbol;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          fixedSize: const Size.square(48),
          minimumSize: const Size.square(48),
          padding: EdgeInsets.zero,
          backgroundColor: palette.field,
          foregroundColor: palette.text,
          side: BorderSide(color: palette.textMuted),
          textStyle: AppText.body(22, 24),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        child: Text(symbol, semanticsLabel: label),
      ),
    );
  }
}
