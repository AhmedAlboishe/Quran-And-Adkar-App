import 'package:get/get.dart';

import '../../../../data/content/tajweed_rules.dart';
import '../../../../data/repositories/auto_scroll_repository.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/auto_scroll_view_model.dart';
import '../view_models/player_view_model.dart';
import '../view_models/reader_view_model.dart';
import 'ayah_downloads_sheet.dart';
import 'reciter_sheet.dart';
import 'riwayah_sheet.dart';

/// إعدادات القراءة: الرواية والتجويد وحجم الخط والتلاوة والتمرير.
Future<void> showReaderSettings(BuildContext context) => showAppSheet(
      context,
      builder: (context) => const SheetScroll(
        title: 'إعدادات القراءة',
        children: [
          _RiwayahSettings(),
          SizedBox(height: 16),
          _TextSizeSettings(),
          SizedBox(height: 24),
          _RecitationSettings(),
          SizedBox(height: 28),
          _ScrollSettings(),
        ],
      ),
    );

/// ألوان أحكام التجويد في صفحة المصحف ومفتاحها.
Future<void> showTajweedColors(BuildContext context) => showAppSheet(
      context,
      builder: (context) => SheetScroll(
        title: 'ألوان التجويد',
        children: [
          const _TajweedToggle(),
          const SizedBox(height: 8),
          for (final rule in tajweedRules)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                spacing: 16,
                children: [
                  Container(
                    width: 28,
                    height: 16,
                    decoration: BoxDecoration(
                      color: Color(rule.color),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      rule.label,
                      style: AppText.body(16, 26, context.palette.text),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );

class _RiwayahSettings extends StatelessWidget {
  const _RiwayahSettings();

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _LinkRow(
              label: 'رواية المصحف',
              value: model.riwayah.label,
              onTap: () => showRiwayahs(context),
            ),
            if (model.riwayah.isHafs) const _TajweedToggle(),
          ],
        ),
      );
}

class _TajweedToggle extends StatelessWidget {
  const _TajweedToggle();

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        builder: (model) => ToggleRow(
          label: 'تلوين أحكام التجويد',
          note: 'يلوّن حروف المصحف بحسب أحكامها',
          value: model.isTajweedColored,
          onChanged: model.setTajweedColored,
        ),
      );
}

class _TextSizeSettings extends StatelessWidget {
  const _TextSizeSettings();

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              spacing: 16,
              children: [
                Text(
                  'حجم الخط',
                  style: AppText.body(16, 26, context.palette.text),
                ),
                Expanded(
                  child: Text(
                    model.textSizeLabel(model.textSizeStep),
                    textAlign: TextAlign.end,
                    style: AppText.body(15, 24, context.palette.accent),
                  ),
                ),
              ],
            ),
            AppSlider(
              value: model.textSizeStep.toDouble(),
              max: model.textSizeSteps.toDouble(),
              divisions: model.textSizeSteps,
              semanticsLabel: 'حجم الخط',
              semanticsValue: (step) => model.textSizeLabel(step.round()),
              onChanged: (step) => model.setTextSizeStep(step.round()),
              onChangeEnd: (_) => model.saveTextSize(),
            ),
            Text(
              'بعد صفحة المصحف يُعرض النص متصلاً ويُقرأ بالتمرير',
              style: AppText.body(14, 22, context.palette.textMuted),
            ),
          ],
        ),
      );
}

class _RecitationSettings extends StatelessWidget {
  const _RecitationSettings();

  @override
  Widget build(BuildContext context) => GetBuilder<PlayerViewModel>(
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('التلاوة'),
            _LinkRow(
              label: 'القارئ',
              value: model.reciterName,
              onTap: () async {
                final index = await showReciters(
                  context,
                  reciters: model.reciters,
                  selected: model.reciterIndex,
                );
                if (index == null) return;
                final outcome = await model.selectReciter(index);
                if (context.mounted) showOutcome(context, outcome);
              },
            ),
            _LinkRow(
              label: 'تنزيل التلاوات',
              onTap: () => showAyahDownloads(context),
            ),
            ToggleRow(
              label: 'حفظ ما أستمع إليه',
              note: 'فيُعاد لاحقاً دون إنترنت',
              value: model.keepsPlayed,
              onChanged: model.setKeepsPlayed,
            ),
            if (model.keepsPlayed)
              ToggleRow(
                label: 'الحفظ على بيانات الهاتف أيضاً',
                value: model.keepsOnMobileData,
                onChanged: model.setKeepsOnMobileData,
              ),
          ],
        ),
      );
}

class _ScrollSettings extends StatelessWidget {
  const _ScrollSettings();

  @override
  Widget build(BuildContext context) => GetBuilder<AutoScrollViewModel>(
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SectionTitle('التمرير التلقائي'),
            const SizedBox(height: 8),
            Text(
              'السرعة',
              style: AppText.body(16, 26, context.palette.text),
            ),
            AppSlider(
              value: model.speed,
              min: AutoScrollRepository.minSpeed,
              max: AutoScrollRepository.maxSpeed,
              semanticsLabel: 'سرعة التمرير',
              onChanged: model.setSpeed,
            ),
            const SizedBox(height: 8),
            Text(
              'يتوقف',
              style: AppText.body(16, 26, context.palette.text),
            ),
            for (final stop in ScrollStop.values)
              ChoiceRow(
                label: stop.label,
                isSelected: stop == model.stop,
                onTap: () => model.setStop(stop),
              ),
            if (model.stop == ScrollStop.pages)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'عدد الصفحات',
                        style: AppText.body(16, 26, context.palette.text),
                      ),
                    ),
                    StepButton(
                      symbol: '+',
                      label: 'زيادة',
                      onPressed: () => model.stepPages(1),
                    ),
                    SizedBox(
                      width: 64,
                      child: Text(
                        model.pageCount.toArabic(),
                        textAlign: TextAlign.center,
                        style: AppText.display(22, 32, context.palette.text),
                      ),
                    ),
                    StepButton(
                      symbol: '−',
                      label: 'إنقاص',
                      onPressed: () => model.stepPages(-1),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.label, required this.onTap, this.value});

  final String label;
  final String? value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 52),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: palette.hairline)),
        ),
        child: Row(
          spacing: 16,
          children: [
            Text(label, style: AppText.body(16, 26, palette.text)),
            Expanded(
              child: Text(
                value ?? 'فتح',
                textAlign: TextAlign.end,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(15, 24, palette.accent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
