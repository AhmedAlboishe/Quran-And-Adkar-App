import 'package:get/get.dart';

import '../../../../domain/models/ayah.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/page_layout.dart';
import '../view_models/reader_view_model.dart';
import '../widgets/auto_scroll_panel.dart';
import '../widgets/ayah_star_menu.dart';
import '../widgets/mushaf_view.dart';
import '../widgets/player_panel.dart';
import '../widgets/quran_index_sheet.dart';
import '../widgets/reader_panel.dart';
import '../widgets/reader_settings_sheet.dart';
import '../widgets/reader_top_bar.dart';
import '../widgets/surah_intro_sheet.dart';
import '../widgets/tafsir_sheet.dart';
import '../widgets/tasmee_panel.dart';
import '../widgets/words_sheet.dart';

/// صفحة المصحف بملء الشاشة، وأدواتها تظهر فوقها عند لمسها.
class ReaderScreen extends StatelessWidget {
  const ReaderScreen({super.key});

  Future<void> _openIndex(BuildContext context, ReaderViewModel model) async {
    final choice = await showQuranIndex(context);
    if (choice == null) return;
    if (choice.ayah case final ayah?) {
      model.openAyah(ayah);
    } else {
      model.openPage(choice.page);
    }
  }

  Future<void> _startAutoScroll(
    BuildContext context,
    ReaderViewModel model,
  ) async {
    await model.startAutoScroll();
    if (context.mounted) showMessage(context, 'المس الصفحة لإيقاف التمرير');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: context.palette.paper,
        body: Stack(
          children: [
            const Positioned.fill(child: _Page()),
            GetBuilder<ReaderViewModel>(
              builder: (model) => StatusBarStyle(
                background: model.areControlsVisible
                    ? Brightness.dark
                    : context.palette.brightness,
                child: PopScope(
                  canPop: model.canLeave,
                  onPopInvokedWithResult: (didPop, _) {
                    if (!didPop) model.leaveMode();
                  },
                  child: Stack(
                    children: [
                      Column(
                        children: [
                          ReaderTopBar(
                            isVisible: model.areControlsVisible,
                            isReady: model.isReady,
                            riwayah: model.riwayah,
                            onIndex: () => _openIndex(context, model),
                            onTajweed: () => showTajweedColors(context),
                            onTasmee: model.startTasmee,
                            onAutoScroll: () =>
                                _startAutoScroll(context, model),
                            onSettings: () => showReaderSettings(context),
                          ),
                          const Spacer(),
                          _Panels(model),
                        ],
                      ),
                      Positioned.fill(child: _AyahMenu(model)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      );
}

class _Page extends StatelessWidget {
  const _Page();

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        id: ReaderViewModel.pageId,
        builder: (model) => model.isReady
            ? _Spoken(
                child: MushafView(
                  onPageChanged: model.pageChanged,
                  onPagePress: model.pagePressed,
                  onAyahLongPress: model.ayahPressed,
                  onSurahPress: (number) {
                    if (model.introOf(number)
                        case (:final surah, :final intro)) {
                      showSurahIntro(context, surah, intro);
                    }
                  },
                ),
              )
            : const Center(child: CircularProgressIndicator()),
      );
}

/// يصف الصفحة لقارئ الشاشة حين لا يستطيع نطق حروف خطها.
class _Spoken extends StatelessWidget {
  const _Spoken({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => GetBuilder<ReaderViewModel>(
        builder: (model) {
          final text = model.spokenPage;
          final isSpoken = text != null;
          return Semantics(
            container: isSpoken,
            label: text,
            // يُقلَّب المصحف بالسحب إلى اليمين.
            onScrollRight: isSpoken ? () => model.turnPage(1) : null,
            onScrollLeft: isSpoken ? () => model.turnPage(-1) : null,
            child: ExcludeSemantics(excluding: isSpoken, child: child),
          );
        },
      );
}

/// قائمة الآية المحددة، فوق الصفحة وأدواتها.
class _AyahMenu extends StatelessWidget {
  const _AyahMenu(this.model);

  final ReaderViewModel model;

  Future<void> _listen(BuildContext context, {required bool single}) async {
    final outcome = await model.listen(single: single);
    if (context.mounted) showOutcome(context, outcome);
  }

  Future<void> _copy(BuildContext context) async {
    await model.copySelected();
    model.clearSelection();
    if (context.mounted) showMessage(context, 'تم النسخ');
  }

  @override
  Widget build(BuildContext context) {
    final ayah = model.selectedAyah;
    // يرفع التحديد ثم يفتح الورقة للآية نفسها.
    void open(Future<void> Function(BuildContext, Ayah) sheet) {
      model.clearSelection();
      if (ayah != null) sheet(context, ayah);
    }

    return IgnorePointer(
      // لا يستقبل الخاتم لمساً وهو يختفي.
      ignoring: ayah == null,
      child: AnimatedSwitcher(
        duration: AppMotion.normal,
        reverseDuration: AppMotion.quick,
        switchInCurve: AppMotion.curve,
        child: ayah == null
            ? const SizedBox.shrink()
            : AyahStarMenu(
                ayah: ayah,
                pressedAt: model.pressedAt,
                ribbons: model.ribbons,
                onRibbon: model.toggleRibbon,
                onListen: () => _listen(context, single: true),
                onListenOnwards: () => _listen(context, single: false),
                onTafsir: () => open(showTafsir),
                onWords: () => open(showWords),
                onCopy: () => _copy(context),
                onDismiss: model.clearSelection,
              ),
      ),
    );
  }
}

/// يعرض اللوح المناسب، ويُبقي محتواه أثناء نزوله.
class _Panels extends StatefulWidget {
  const _Panels(this.model);

  final ReaderViewModel model;

  @override
  State<_Panels> createState() => _PanelsState();
}

class _PanelsState extends State<_Panels> {
  ReaderPanel _shown = ReaderPanel.none;

  @override
  Widget build(BuildContext context) {
    final panel = widget.model.panel;
    if (panel != ReaderPanel.none) _shown = panel;
    return ReaderPanelShell(
      isVisible: panel != ReaderPanel.none,
      child: switch (_shown) {
        ReaderPanel.none => const SizedBox(width: double.infinity),
        ReaderPanel.player => const PlayerPanel(),
        ReaderPanel.autoScroll => const AutoScrollPanel(),
        ReaderPanel.tasmee => const TasmeePanel(),
      },
    );
  }
}
