import 'package:quran_library/quran_library.dart';

import '../../../../domain/models/reading_ribbon.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';

/// صفحات المصحف كما ترسمها quran_library، بألوان التطبيق.
class MushafView extends StatelessWidget {
  const MushafView({
    super.key,
    required this.onPageChanged,
    required this.onPagePress,
    required this.onAyahLongPress,
    required this.onSurahPress,
  });

  final ValueChanged<int> onPageChanged;
  final VoidCallback onPagePress;

  /// الآية المضغوطة وموضع الإصبع على الشاشة.
  final void Function(AyahModel ayah, Offset at) onAyahLongPress;

  /// لمس لافتة السورة، ومعه رقمها.
  final ValueChanged<int> onSurahPress;

  static const _bannerAspect = 344 / 51;

  /// حجم اسم السورة إلى عرض اللافتة.
  static const _bannerNameScale = 34 / 344;

  /// ترسم المكتبة الأسطر أفقياً بخط ثابت ثم تصغّر الصفحة إلى عرض الشاشة،
  /// فتُقاس اللافتة بعرض السطر لا بعرض الشاشة.
  static const _landscapeBannerWidth = 1200.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.brightness == Brightness.dark;
    final isLandscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final bannerWidth = isLandscape
        ? _landscapeBannerWidth
        : (MediaQuery.sizeOf(context).width - 46).clamp(0.0, 480.0);
    return Theme(
      // تفترض عناصر المكتبة قياسات Material 2.
      data: ThemeData(
        useMaterial3: false,
        brightness: palette.brightness,
        colorScheme: Theme.of(context).colorScheme,
        fontFamily: 'Ibmp',
      ),
      child: Builder(
        builder: (context) {
          return TasmeeTheme(
            style: TasmeeStyle(
              hiddenWordColor: palette.paper,
              textColor: palette.text,
              correctColor: palette.accent,
              incorrectColor: palette.logoSun,
              normalErrorColor: palette.logoSun,
              tajweedErrorColor: palette.ochre,
              tashkeelErrorColor: palette.ayahMarker,
            ),
            child: QuranLibraryScreen(
              parentContext: context,
              isDark: isDark,
              appLanguageCode: 'ar',
              appIconPathForPlayAudioInBackground: 'assets/launcher/icon.png',
              backgroundColor: palette.paper,
              textColor: palette.text,
              ayahIconColor: palette.ayahMarker,
              ayahSelectedBackgroundColor: palette.selection,
              // التلوين يكفي علامةً؛ الأيقونة كانت تحجب رقم الآية.
              showAyahBookmarkedIcon: false,
              customBookmarksColor: _bookmarkColor,
              onPageChanged: onPageChanged,
              onPagePress: onPagePress,
              onAyahLongPress: (press, ayah) =>
                  onAyahLongPress(ayah, press.globalPosition),
              onSurahBannerPress: (surah) => onSurahPress(surah.number),
              bannerStyle: BannerStyle(
                isImage: false,
                bannerSvgPath:
                    'assets/brand/surah_banner_${isDark ? 'night' : 'day'}.svg',
                bannerSvgWidth: bannerWidth,
                bannerSvgHeight: bannerWidth / _bannerAspect,
                svgBannerColor: Colors.white,
              ),
              surahNameStyle: SurahNameStyle(
                surahNameColor: palette.onPrimary,
                surahNameSize: bannerWidth * _bannerNameScale,
              ),
              basmalaStyle: _LibraryBasmala(context, color: palette.text),
              topBottomQuranStyle: TopBottomQuranStyle(
                surahNameColor: palette.accent,
                juzTextColor: palette.textMuted,
                hizbTextColor: palette.textMuted,
                pageNumberColor: palette.textMuted,
                sajdaNameColor: palette.ayahMarker,
              ),
              // المكتبة ترسم الصفحة وحدها، وأدوات القراءة كلها من التطبيق.
              useDefaultAppBar: false,
              isShowTabBar: false,
              isShowAudioSlider: false,
              isShowDisplayModeBar: false,
              isShowTasmeeControl: false,
              enableWordSelection: false,
              initialDisplayMode: QuranDisplayMode.defaultMode,
              snackBarStyle: const SnackBarStyle(enabled: false),
            ),
          );
        },
      ),
    );
  }

  static Color? _bookmarkColor(AyahModel ayah) {
    final bookmarks = BookmarksCtrl.instance.bookmarks;
    for (final ribbon in ReadingRibbon.values) {
      final isMarked = bookmarks[ribbon.storageCode]
              ?.any((bookmark) => bookmark.ayahId == ayah.ayahUQNumber) ??
          false;
      if (isMarked) return Color(ribbon.color).withValues(alpha: .45);
    }
    return null;
  }
}

/// بسملة بلوننا ومقاس المكتبة، وهو يتبع حجم السطر واتجاه الشاشة. ولو ثُبّت
/// لصُغّرت الصفحة كلها حتى تسع البسملة.
///
/// يُحسب المقاس حين تُرسم، لأن المكتبة تهيّئ مقياسها داخل شاشتها.
class _LibraryBasmala extends BasmalaStyle {
  _LibraryBasmala(this._context, {required Color color})
      : super(basmalaColor: color);

  final BuildContext _context;

  BasmalaStyle get _library =>
      BasmalaStyle.downloadFonts(isDark: false, context: _context);

  @override
  double? get basmalaFontSize => _library.basmalaFontSize;

  @override
  double? get verticalPadding => _library.verticalPadding;
}
