import 'package:get/get.dart';

import '../../../../domain/models/surah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_sheet.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/ayah_downloads_view_model.dart';
import 'surah_row.dart';

/// تنزيل السور للاستماع إلى آياتها دون إنترنت.
Future<void> showAyahDownloads(BuildContext context) => showAppSheet(
      context,
      heightFactor: .88,
      builder: (context) => GetBuilder(
        init: AyahDownloadsViewModel(quran: Get.find(), recitation: Get.find()),
        global: false,
        builder: (model) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetTitle('تنزيل التلاوات'),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
              child: Text(
                'بصوت ${model.reciterName}، للاستماع دون إنترنت',
                style: AppText.body(14, 24, context.palette.textMuted),
              ),
            ),
            Expanded(child: _Surahs(model)),
          ],
        ),
      ),
    );

class _Surahs extends StatefulWidget {
  const _Surahs(this.model);

  final AyahDownloadsViewModel model;

  @override
  State<_Surahs> createState() => _SurahsState();
}

class _SurahsState extends State<_Surahs> {
  late final _scroll = ScrollController(
    initialScrollOffset: (widget.model.openSurah.number - 1) * SurahRow.height,
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListView.builder(
        controller: _scroll,
        padding:
            EdgeInsets.only(bottom: 12 + MediaQuery.paddingOf(context).bottom),
        itemExtent: SurahRow.height,
        itemCount: widget.model.surahs.length,
        itemBuilder: (context, index) =>
            _DownloadRow(widget.model, widget.model.surahs[index]),
      );
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow(this.model, this.surah);

  final AyahDownloadsViewModel model;
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final share = model.shareOf(surah);
    final isDownloading = model.downloading == surah.number;
    final isStored = share >= 1;

    Future<void> download() async {
      final outcome = await model.download(surah);
      if (context.mounted) showOutcome(context, outcome);
    }

    final action = isDownloading
        ? model.cancel
        : isStored
            ? () => model.delete(surah)
            : model.downloading == null
                ? download
                : null;
    return SurahRow(
      surah: surah,
      gutter: 24,
      onTap: action,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (share > 0)
            Text(
              isStored ? 'على الجهاز' : '${(share * 100).floor().toArabic()}٪',
              style: AppText.body(14, 22, context.palette.textMuted),
            ),
          AppIconButton(
            isDownloading
                ? AppIcons.close
                : isStored
                    ? AppIcons.delete
                    : AppIcons.download,
            tooltip: isDownloading
                ? 'إيقاف التنزيل'
                : isStored
                    ? 'حذف من الجهاز'
                    : 'تنزيل',
            size: 18,
            color: context.palette.accent,
            onPressed: action,
          ),
        ],
      ),
    );
  }
}
