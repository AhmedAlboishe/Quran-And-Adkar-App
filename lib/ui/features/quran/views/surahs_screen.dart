import 'package:get/get.dart';

import '../../../../app/routes.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/reading_position.dart';
import '../../../../utils/arabic_text.dart';
import '../../../core/material.dart';
import '../../../core/ornaments/merlons.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_text.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/surahs_view_model.dart';
import '../widgets/ayah_line.dart';
import '../widgets/surah_row.dart';

class SurahsScreen extends StatelessWidget {
  const SurahsScreen({super.key});

  /// تحت هذا الارتفاع (الهاتف أفقياً) تنزلق الترويسة مع القائمة.
  static const _minHeightForFixedHeader = 500;

  @override
  Widget build(BuildContext context) => GetBuilder<SurahsViewModel>(
        builder: (model) {
          final header = _LastReadingHeader(
            position: model.lastPosition,
            openingWords: model.openingWords,
            openingAyah: model.openingAyah,
            onTap: () {
              model.prepareLastReading();
              AppRoutes.openReader();
            },
          );
          final isHeaderFixed =
              MediaQuery.sizeOf(context).height >= _minHeightForFixedHeader;
          return StatusBarStyle(
            background: Brightness.dark,
            child: Column(
              children: [
                if (isHeaderFixed) header,
                Expanded(
                  child: CustomScrollView(
                    slivers: [
                      if (!isHeaderFixed) SliverToBoxAdapter(child: header),
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        sliver: SliverFixedExtentList.builder(
                          itemExtent: SurahRow.height,
                          itemCount: model.surahs.length,
                          itemBuilder: (context, index) {
                            final surah = model.surahs[index];
                            return SurahRow(
                              surah: surah,
                              onTap: () {
                                model.prepare(surah);
                                AppRoutes.openReader();
                              },
                            );
                          },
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

class _LastReadingHeader extends StatelessWidget {
  const _LastReadingHeader({
    required this.position,
    required this.openingWords,
    required this.openingAyah,
    required this.onTap,
  });

  final ReadingPosition position;
  final String openingWords;

  /// تحل محل [openingWords] في غير رواية حفص.
  final Ayah? openingAyah;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final muted = AppText.body(14, 24, palette.onHeaderMuted);
    return Material(
      color: palette.header,
      child: InkWell(
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: context.pagePadding.copyWith(
                top: MediaQuery.paddingOf(context).top + 16,
                bottom: 20,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PageTitle('القرآن الكريم', color: palette.onHeader),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('آخر قراءة', style: muted),
                      Text(
                        'سورة ${position.surah.name}، '
                        'صفحة ${position.page.toArabic()}',
                        style: AppText.body(14, 24, palette.onHeader),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 60,
                    child: switch (openingAyah) {
                      final ayah? => Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: AyahLine(
                            ayah,
                            size: 23,
                            lineHeight: 46,
                            maxLines: 1,
                            color: palette.onHeader,
                          ),
                        ),
                      null => FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Text(
                            openingWords,
                            maxLines: 1,
                            style: AppText.quran(23, 60, palette.onHeader),
                          ),
                        ),
                    },
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('الجزء ${position.juz.toArabic()} من ٣٠',
                          style: muted),
                      Text(
                        'تابع القراءة',
                        style: AppText.body(
                          14,
                          24,
                          palette.gold,
                          FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            MerlonProgress(
              count: 30,
              reached: position.juz,
              reachedColor: palette.gold,
              restColor: palette.background,
              height: 14,
              isConnected: true,
            ),
          ],
        ),
      ),
    );
  }
}
