import 'package:get/get.dart';

import '../../../../app/routes.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/home_view_model.dart';
import '../widgets/adhkar_cards.dart';
import '../widgets/ayah_text.dart';
import '../widgets/divine_name_band.dart';
import '../widgets/last_reading_tile.dart';
import '../widgets/tasbih_counter.dart';
import '../widgets/verse_scene.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _copy(BuildContext context, Future<void> Function() copy) async {
    await copy();
    if (context.mounted) showMessage(context, 'تم النسخ');
  }

  @override
  Widget build(BuildContext context) => GetBuilder<HomeViewModel>(
        builder: (model) => StatusBarStyle(
          background: context.palette.sceneBrightness,
          child: ColoredBox(
            color: context.palette.background,
            child: ListView(
              padding: const EdgeInsets.only(bottom: 32),
              children: [
                VerseScene(
                  greeting: model.period.greeting,
                  date: model.hijriDate,
                  ayah: AyahText(
                    model.ayah,
                    color: context.palette.onScene,
                    isMushafReady: model.isAyahReady,
                    riwayah: model.riwayah,
                    isTajweedColored: model.isTajweedColored,
                  ),
                  reference: model.ayahReference,
                  onCopy: () => _copy(context, model.copyAyah),
                  onShare: model.shareAyah,
                ),
                const SizedBox(height: 18),
                AdhkarCards(
                  current: model.currentAdhkar,
                  other: model.otherAdhkar,
                  countLabel: model.countLabel,
                  onOpen: AppRoutes.openDhikr,
                ),
                if (model.isFriday)
                  _TextSection(
                    title: 'يوم الجمعة',
                    text: HomeViewModel.fridayReminder,
                    onCopy: () => _copy(context, model.copyFridayReminder),
                    onShare: model.shareFridayReminder,
                  ),
                LastReadingTile(
                  position: model.lastPosition,
                  onTap: () {
                    model.prepareLastReading();
                    AppRoutes.openReader();
                  },
                ),
                TasbihCounter(
                  count: model.tasbihCount,
                  phrase: model.tasbih,
                  onTap: model.tapTasbih,
                  onReset: model.resetTasbih,
                ),
                DivineNameBand(
                  name: model.divineName,
                  onTap: () => _copy(context, model.copyDivineName),
                ),
                _TextSection(
                  title: 'دعاء',
                  text: model.supplication,
                  onCopy: () => _copy(context, model.copySupplication),
                  onShare: model.shareSupplication,
                ),
              ],
            ),
          ),
        ),
      );
}

/// عنوان ونص مأثور مع زرّي النسخ والمشاركة.
class _TextSection extends StatelessWidget {
  const _TextSection({
    required this.title,
    required this.text,
    required this.onCopy,
    required this.onShare,
  });

  final String title;
  final String text;
  final VoidCallback onCopy;
  final ValueChanged<Rect?> onShare;

  @override
  Widget build(BuildContext context) => Padding(
        padding: context.pagePadding.copyWith(top: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                SectionTitle(title),
                CopyShareActions(
                  color: context.palette.textMuted,
                  onCopy: onCopy,
                  onShare: onShare,
                ),
              ],
            ),
            Text(text, style: AppText.dhikr(25, 50, context.palette.text)),
          ],
        ),
      );
}
