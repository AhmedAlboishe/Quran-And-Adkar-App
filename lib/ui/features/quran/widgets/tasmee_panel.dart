import 'package:get/get.dart';

import '../../../../data/repositories/tasmee_repository.dart';
import '../../../../domain/models/tasmee.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/tasmee_view_model.dart';
import 'tasmee_sheets.dart';

/// لوح التسميع: حال الاستماع، وبدؤه وإنهاؤه.
class TasmeePanel extends StatefulWidget {
  const TasmeePanel({super.key});

  @override
  State<TasmeePanel> createState() => _TasmeePanelState();
}

class _TasmeePanelState extends State<TasmeePanel> {
  final _model = Get.find<TasmeeViewModel>();
  late final VoidCallback _stopListening;
  bool _isCorrecting = false;

  @override
  void initState() {
    super.initState();
    _model.takeNewReport();
    _stopListening = _model.addListener(_changed);
  }

  @override
  void dispose() {
    _stopListening();
    super.dispose();
  }

  /// يفتح تقرير القراءة عند صدوره، وتصحيح الكلمة عند الخطأ فيها.
  Future<void> _changed() async {
    if (!mounted) return;
    if (_model.takeNewReport() case final report?) {
      await showTasmeeReport(context, report);
      return;
    }
    if (_model.correction == null || _isCorrecting) return;
    _isCorrecting = true;
    await showWordCorrection(context, _model);
    _isCorrecting = false;
    if (_model.correction != null) {
      await _model.closeCorrection(isRight: _model.isWordRight ?? false);
    }
  }

  @override
  Widget build(BuildContext context) => GetBuilder<TasmeeViewModel>(
        builder: (model) => Padding(
          padding: const EdgeInsets.fromLTRB(11, 6, 24, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Header(model),
              if (model.problem case final problem?
                  when model.phase == TasmeePhase.idle)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 13, bottom: 8),
                  child: Text(
                    problem,
                    style: AppText.body(14, 24, context.palette.gold),
                  ),
                ),
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  end: 13,
                  top: 4,
                  bottom: 8,
                ),
                child: model.isDownloadingModel
                    ? DownloadProgress(
                        label: 'يُنزَّل نموذج التسميع '
                            '${(model.modelFraction * 100).floor().toArabic()}٪',
                        value: model.modelFraction == 0
                            ? null
                            : model.modelFraction,
                        color: context.palette.gold,
                        textColor: context.palette.onHeader,
                      )
                    : model.isModelReady
                        ? _Actions(model)
                        : _ModelNote(model),
              ),
            ],
          ),
        ),
      );
}

class _Header extends StatelessWidget {
  const _Header(this.model);

  final TasmeeViewModel model;

  bool get _isIdle => model.phase == TasmeePhase.idle;

  String get _title => switch (model.phase) {
        TasmeePhase.preparing => 'يستعدّ للاستماع',
        TasmeePhase.listening when model.isAwaitingVoice => 'ابدأ القراءة',
        TasmeePhase.listening => 'يستمع إليك',
        TasmeePhase.paused => 'أعد الكلمة',
        TasmeePhase.reviewing => 'يراجع قراءتك',
        TasmeePhase.idle when model.mode == TasmeeStyleMode.teacher =>
          model.lessonAyah?.title ?? model.mode.label,
        TasmeePhase.idle => model.mode.label,
      };

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppText.display(17, 26, color),
              ),
              Text(
                _isIdle && model.readWords == 0
                    ? model.mode.note
                    : '${model.readWords.toArabic()} من '
                        '${model.totalWords.toArabic()} كلمة',
                style: AppText.body(13, 22, palette.onHeaderMuted),
              ),
            ],
          ),
        ),
        if (model.isModelReady) ...[
          if (model.mode == TasmeeStyleMode.tasmee)
            AppIconButton(
              AppIcons.eye,
              tooltip: model.areWordsShown ? 'إخفاء الكلمات' : 'إظهار الكلمات',
              size: 20,
              color: model.areWordsShown ? palette.gold : color,
              onPressed: model.toggleWords,
            ),
          AppIconButton(
            AppIcons.replay,
            tooltip: 'البدء من جديد',
            size: 18,
            color: color,
            onPressed: model.restart,
          ),
        ],
        AppIconButton(
          AppIcons.settings,
          tooltip: 'إعدادات التسميع',
          size: 20,
          color: color,
          onPressed: _isIdle ? () => showTasmeeSettings(context) : null,
        ),
        AppIconButton(
          AppIcons.close,
          tooltip: 'إنهاء التسميع',
          size: 15,
          color: palette.onHeaderMuted,
          onPressed: model.exit,
        ),
      ],
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions(this.model);

  final TasmeeViewModel model;

  @override
  Widget build(BuildContext context) {
    final color = context.palette.onHeader;
    final isListening = model.phase == TasmeePhase.listening;
    final isBusy = model.phase == TasmeePhase.preparing ||
        model.phase == TasmeePhase.reviewing;
    final record = GoldButton(
      isListening
          ? 'إنهاء ومراجعة'
          : model.mode == TasmeeStyleMode.teacher
              ? 'اقرأها الآن'
              : 'ابدأ القراءة',
      icon: isListening ? AppIcons.stop : AppIcons.mic,
      isBusy: isBusy,
      onPressed: isBusy ? null : model.toggle,
    );
    if (model.mode != TasmeeStyleMode.teacher) return record;
    return Row(
      children: [
        AppIconButton(
          AppIcons.next,
          tooltip: 'الآية السابقة',
          size: 18,
          color: color,
          onPressed: model.hasPreviousAyah && !isListening
              ? () => model.stepAyah(-1)
              : null,
        ),
        AppIconButton(
          AppIcons.previous,
          tooltip: 'الآية التالية',
          size: 18,
          color: color,
          onPressed: model.hasNextAyah && !isListening
              ? () => model.stepAyah(1)
              : null,
        ),
        AppIconButton(
          model.isReciterPlaying ? AppIcons.stop : AppIcons.headphones,
          tooltip: model.isReciterPlaying ? 'إيقاف' : 'استمع إلى الآية',
          size: 20,
          color: color,
          onPressed: isListening
              ? null
              : () async {
                  final outcome = await model.toggleReciter();
                  if (context.mounted) showOutcome(context, outcome);
                },
        ),
        const SizedBox(width: 8),
        Expanded(child: record),
      ],
    );
  }
}

/// قبل أول استخدام: ما الذي سيُنزَّل وحجمه.
class _ModelNote extends StatelessWidget {
  const _ModelNote(this.model);

  final TasmeeViewModel model;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'يراجع التطبيق قراءتك على جهازك دون رفع صوتك. '
            'يحتاج إلى نموذج يُنزَّل مرة واحدة، حجمه نحو '
            '${TasmeeRepository.modelMegabytes.toArabic()} ميغابايت.',
            style: AppText.body(14, 25, context.palette.onHeader),
          ),
          GoldButton(
            'تنزيل النموذج',
            icon: AppIcons.download,
            onPressed: () async {
              final outcome = await model.downloadModel();
              if (context.mounted) showOutcome(context, outcome);
            },
          ),
        ],
      );
}

/// الزر الرئيس على الألواح الخضراء.
class GoldButton extends StatelessWidget {
  const GoldButton(
    this.label, {
    super.key,
    required this.icon,
    required this.onPressed,
    this.isBusy = false,
  });

  final String label;
  final AppIcons icon;
  final VoidCallback? onPressed;
  final bool isBusy;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final ink = palette.zellijCore;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: palette.gold,
        foregroundColor: ink,
        disabledBackgroundColor: palette.gold.withValues(alpha: .6),
        disabledForegroundColor: ink,
        minimumSize: const Size.fromHeight(48),
        elevation: 0,
        textStyle: AppText.body(16, 24, null, FontWeight.w700),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 10,
        children: [
          if (isBusy)
            SizedBox.square(
              dimension: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: ink),
            )
          else
            AppIcon(icon, size: 18, color: ink),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}
