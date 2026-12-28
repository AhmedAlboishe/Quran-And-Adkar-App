import 'package:get/get.dart';

import '../../../../domain/models/playback.dart';
import '../../../../domain/models/surah.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/page_layout.dart';
import '../../../core/widgets/playback_controls.dart';
import '../../quran/widgets/reciter_sheet.dart';
import '../../quran/widgets/surah_row.dart';
import '../view_models/listening_view_model.dart';

/// الاستماع إلى السور كاملة وتنزيلها.
class ListeningScreen extends StatelessWidget {
  const ListeningScreen({super.key});

  /// تحت هذا الارتفاع (الهاتف أفقياً) ينزلق المشغّل مع القائمة.
  static const _minHeightForFixedPlayer = 560;

  @override
  Widget build(BuildContext context) => GetBuilder<ListeningViewModel>(
        builder: (model) {
          if (!model.isReady) {
            return const Center(child: CircularProgressIndicator());
          }
          final player = _Player(model);
          final isFixed =
              MediaQuery.sizeOf(context).height >= _minHeightForFixedPlayer;
          return StatusBarStyle(
            background: Brightness.dark,
            child: Column(
              children: [
                if (isFixed) player,
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      if (!isFixed) SliverToBoxAdapter(child: player),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        sliver: SliverFixedExtentList.builder(
                          itemExtent: SurahRow.height,
                          itemCount: model.surahs.length,
                          itemBuilder: (context, index) =>
                              _SurahEntry(model, model.surahs[index]),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );
}

class _Player extends StatelessWidget {
  const _Player(this.model);

  final ListeningViewModel model;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    return Material(
      color: palette.header,
      child: Column(
        children: [
          Padding(
            padding: context.pagePadding.copyWith(
              top: MediaQuery.paddingOf(context).top + 16,
              bottom: 12,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    PageTitle('الاستماع', color: color),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: Transform.translate(
                          // يحاذي الاسم هامش الصفحة.
                          offset: const Offset(-8, 0),
                          child: PlainTextButton(
                            model.reciterName,
                            color: palette.gold,
                            onPressed: () async {
                              final index = await showReciters(
                                context,
                                reciters: model.reciters,
                                selected: model.reciterIndex,
                              );
                              if (index != null) {
                                final outcome =
                                    await model.selectReciter(index);
                                if (context.mounted) {
                                  showOutcome(context, outcome);
                                }
                              }
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Semantics(
                  label: 'سورة ${model.current.name}',
                  excludeSemantics: true,
                  child: Text(
                    model.current.glyph,
                    style: AppText.surahName(52, color),
                  ),
                ),
                PlaybackSlider(
                  key: ValueKey((model.reciterIndex, model.current.number)),
                  progress: model.progress,
                  initial: PlaybackProgress(
                    position: model.resumeFrom,
                    duration: Duration.zero,
                  ),
                  onSeek: model.seek,
                  color: palette.gold,
                  restColor: palette.archPast,
                  textColor: palette.onHeaderMuted,
                ),
                TransportButtons(
                  isPlaying: model.isPlaying,
                  color: color,
                  nextLabel: 'السورة التالية',
                  previousLabel: 'السورة السابقة',
                  onToggle: () async {
                    final outcome = await model.toggle();
                    if (context.mounted) showOutcome(context, outcome);
                  },
                  onNext: model.current.number < 114 ? model.next : null,
                  onPrevious: model.current.number > 1 ? model.previous : null,
                ),
              ],
            ),
          ),
          MerlonEdge(color: palette.background),
        ],
      ),
    );
  }
}

class _SurahEntry extends StatelessWidget {
  const _SurahEntry(this.model, this.surah);

  final ListeningViewModel model;
  final Surah surah;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isCurrent = surah.number == model.current.number;
    final isDownloading = model.downloading == surah.number;

    Future<void> run(Future<MediaOutcome> Function(Surah) action) async {
      final outcome = await action(surah);
      if (context.mounted) showOutcome(context, outcome);
    }

    final note = isDownloading
        ? '${(model.downloadFraction * 100).floor().toArabic()}٪'
        : isCurrent && model.isPlaying
            ? 'تُتلى الآن'
            : model.isStored(surah)
                ? 'على الجهاز'
                : null;
    return SurahRow(
      surah: surah,
      onTap: () => run(model.play),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (note != null)
            Text(
              note,
              style: AppText.body(
                14,
                22,
                isCurrent ? palette.accent : palette.textMuted,
              ),
            ),
          if (!model.isStored(surah))
            AppIconButton(
              isDownloading ? AppIcons.close : AppIcons.download,
              tooltip: isDownloading ? 'إيقاف التنزيل' : 'تنزيل',
              size: 18,
              color: palette.accent,
              onPressed: isDownloading
                  ? model.cancelDownload
                  : model.downloading == null
                      ? () => run(model.download)
                      : null,
            ),
        ],
      ),
    );
  }
}
