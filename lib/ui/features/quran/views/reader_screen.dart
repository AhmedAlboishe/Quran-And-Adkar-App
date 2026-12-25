import 'package:get/get.dart';
import 'package:quran_library/quran_library.dart';

import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/widgets/app_buttons.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/reader_view_model.dart';
import '../widgets/ayah_sheet.dart';
import '../widgets/mushaf_frame.dart';
import '../widgets/mushaf_view.dart';
import '../widgets/surah_index_sheet.dart';

class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  Future<void> _openIndex(BuildContext context, ReaderViewModel model) async {
    final surah = await showSurahIndex(
      context,
      surahs: model.surahs,
      current: model.position.surah,
    );
    if (surah != null) model.jumpTo(surah);
  }

  void _listen(
    BuildContext context,
    ReaderViewModel model, {
    required bool single,
  }) {
    final ayah = model.selectedAyah;
    if (ayah == null) return;
    model.clearSelection();
    AudioCtrl.instance.playAyah(
      context,
      ayah.ayahUQNumber,
      playSingleAyah: single,
      isDarkMode: context.palette.brightness == Brightness.dark,
    );
  }

  void _openTafsir(BuildContext context, ReaderViewModel model) {
    final ayah = model.selectedAyah;
    if (ayah == null) return;
    model.clearSelection();
    QuranCtrl.instance.showTafsirOnTap(
      context: context,
      isDark: context.palette.brightness == Brightness.dark,
      ayahNum: ayah.ayahNumber,
      pageIndex: model.position.page - 1,
      ayahUQNum: ayah.ayahUQNumber,
      ayahNumber: ayah.ayahNumber,
    );
  }

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        builder: (model) => StatusBarStyle(
          background: context.palette.brightness,
          child: PopScope(
            canPop: model.selectedAyah == null,
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) model.clearSelection();
            },
            child: Scaffold(
              backgroundColor: context.palette.paper,
              body: Stack(
                children: [
                  SafeArea(
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const AppBackButton(),
                              Transform.translate(
                                offset: const Offset(-8, 0),
                                child: PlainTextButton(
                                  'الفهرس',
                                  onPressed: () => _openIndex(context, model),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: model.isReady
                              ? _Mushaf(model)
                              : const Center(
                                  child: CircularProgressIndicator(),
                                ),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: AyahSheet(
                      isVisible: model.selectedAyah != null,
                      title: model.selectedTitle,
                      ribbons: model.ribbons,
                      onRibbon: model.toggleRibbon,
                      onListen: () => _listen(context, model, single: true),
                      onListenOnwards: () =>
                          _listen(context, model, single: false),
                      onTafsir: () => _openTafsir(context, model),
                      onCopy: () async {
                        await model.copySelected();
                        if (context.mounted) showMessage(context, 'تم النسخ');
                        model.clearSelection();
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
}

class _Mushaf extends StatelessWidget {
  const _Mushaf(this.model);

  final ReaderViewModel model;

  @override
  Widget build(BuildContext context) {
    final isPortrait =
        MediaQuery.orientationOf(context) == Orientation.portrait;
    return Stack(
      children: [
        Positioned.fill(
          child: MushafView(
            onPageChanged: model.pageChanged,
            onPagePress: model.pagePressed,
            onAyahLongPress: model.select,
          ),
        ),
        if (isPortrait)
          Positioned.fill(
            child: IgnorePointer(
              child: Obx(() {
                final quran = QuranCtrl.instance;
                // طرق العرض الأخرى والتكبير لا تلتزم حدود الصفحة.
                final isPlainPage = quran.state.displayMode.value ==
                        QuranDisplayMode.defaultMode &&
                    quran.state.scaleFactor.value <= 1;
                return Visibility(
                  visible: isPlainPage && !quran.isShowControl.value,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      10,
                      MushafFrame.labelOverhang,
                      10,
                      MushafFrame.medallionOverhang,
                    ),
                    child: MushafFrame(position: model.position),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}
