import 'package:get/get.dart';

import '../../../../domain/models/riwayah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/controls.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/riwayah_view_model.dart';

Future<void> showRiwayahs(BuildContext context) => showAppSheet(
      context,
      builder: (context) => GetBuilder(
        init: RiwayahViewModel(Get.find()),
        global: false,
        builder: (model) => SheetScroll(
          title: 'رواية المصحف',
          children: [
            for (final riwayah in Riwayah.values) _RiwayahRow(model, riwayah),
            const SizedBox(height: 16),
            Text(
              'ألوان التجويد وأحكامه ومعاني الكلمات والتسميع متاحة مع رواية '
              'حفص وحدها. وتتبدّل قائمة القرّاء مع الرواية.',
              style: AppText.body(14, 24, context.palette.textMuted),
            ),
          ],
        ),
      ),
    );

class _RiwayahRow extends StatelessWidget {
  const _RiwayahRow(this.model, this.riwayah);

  final RiwayahViewModel model;
  final Riwayah riwayah;

  Future<void> _select(BuildContext context) async {
    final outcome = await model.select(riwayah);
    if (!context.mounted) return;
    showOutcome(context, outcome);
    if (outcome.isDone && model.current == riwayah) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDownloading = model.downloading == riwayah;
    final isStored = model.isStored(riwayah);
    final size = switch (model.megabytesOf(riwayah)) {
      final megabytes? => '، نحو ${megabytes.toArabic()} ميغابايت',
      null => '',
    };
    return ChoiceRow(
      label: riwayah.label,
      note: riwayah.isHafs
          ? null
          : isDownloading
              ? 'تُنزَّل '
                  '${(model.downloadFraction * 100).floor().toArabic()}٪'
              : isStored
                  ? 'على الجهاز'
                  : 'تُنزَّل مرة واحدة$size',
      isSelected: model.current == riwayah,
      onTap: model.isSelectable(riwayah) ? () => _select(context) : null,
      trailing: model.opening == riwayah
          ? const SizedBox.square(
              dimension: 44,
              child: Center(
                child: SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          : isDownloading
              ? AppIconButton(
                  AppIcons.close,
                  tooltip: 'إيقاف التنزيل',
                  size: 15,
                  color: palette.accent,
                  onPressed: model.cancelDownload,
                )
              : model.isRemovable(riwayah)
                  ? AppIconButton(
                      AppIcons.delete,
                      tooltip: 'حذف من الجهاز',
                      size: 18,
                      color: palette.textMuted,
                      onPressed: () => model.delete(riwayah),
                    )
                  : isStored || !model.isSelectable(riwayah)
                      ? null
                      : AppIconButton(
                          AppIcons.download,
                          tooltip: 'تنزيل',
                          size: 18,
                          color: palette.accent,
                          onPressed: () => _select(context),
                        ),
    );
  }
}
