import 'package:get/get.dart';

import '../../../../domain/models/playback.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/page_layout.dart';
import '../../../core/widgets/playback_controls.dart';
import '../view_models/player_view_model.dart';
import 'reciter_sheet.dart';

/// تلاوة الآيات. يظهر سطراً واحداً، ويتسع لموضع التلاوة بعد بدئها.
class PlayerPanel extends StatelessWidget {
  const PlayerPanel({super.key});

  Future<void> _pickReciter(BuildContext context, PlayerViewModel model) async {
    final index = await showReciters(
      context,
      reciters: model.reciters,
      selected: model.reciterIndex,
    );
    if (index == null) return;
    final outcome = await model.selectReciter(index);
    if (context.mounted) showOutcome(context, outcome);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final color = palette.onHeader;
    return GetBuilder<PlayerViewModel>(
      builder: (model) {
        final isOpen = model.isOpen;
        Future<void> run(Future<MediaOutcome> Function() action) async {
          final outcome = await action();
          if (context.mounted) showOutcome(context, outcome);
        }

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => _pickReciter(context, model),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 2,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isOpen
                                  ? model.current.title
                                  : 'الاستماع إلى الصفحة',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.display(17, 26, color),
                            ),
                            Semantics(
                              hint: 'اختيار القارئ',
                              child: Text(
                                model.reciterName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppText.body(
                                  14,
                                  22,
                                  palette.onHeaderMuted,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (isOpen) ...[
                    TransportButtons(
                      isPlaying: model.isPlaying,
                      isBusy: model.isPreparing,
                      color: color,
                      size: 24,
                      nextLabel: 'الآية التالية',
                      previousLabel: 'الآية السابقة',
                      onToggle: () => run(model.toggle),
                      onNext: () => run(model.next),
                      onPrevious: () => run(model.previous),
                    ),
                    AppIconButton(
                      AppIcons.close,
                      tooltip: 'إنهاء الاستماع',
                      size: 15,
                      color: palette.onHeaderMuted,
                      onPressed: model.close,
                    ),
                  ] else
                    AppIconButton(
                      AppIcons.play,
                      tooltip: 'تشغيل',
                      size: 24,
                      color: color,
                      onPressed: () => run(model.toggle),
                    ),
                ],
              ),
              if (isOpen)
                PlaybackSlider(
                  progress: model.progress,
                  onSeek: model.seek,
                  color: palette.gold,
                  restColor: palette.archPast,
                  textColor: palette.onHeaderMuted,
                ),
            ],
          ),
        );
      },
    );
  }
}
