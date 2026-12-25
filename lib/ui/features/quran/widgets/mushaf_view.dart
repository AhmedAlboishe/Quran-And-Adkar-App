import 'package:quran_library/quran_library.dart';

import '../../../../domain/models/reading_ribbon.dart';
import '../../../core/material.dart';
import '../../../core/theme/app_palette.dart';

/// صفحات المصحف من quran_library بألوان التطبيق.
class MushafView extends StatelessWidget {
  const MushafView({
    super.key,
    required this.onPageChanged,
    required this.onPagePress,
    required this.onAyahLongPress,
  });

  final ValueChanged<int> onPageChanged;
  final VoidCallback onPagePress;
  final ValueChanged<AyahModel> onAyahLongPress;

  static const _bannerAspect = 344 / 38;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isDark = palette.brightness == Brightness.dark;
    final bannerWidth =
        (MediaQuery.sizeOf(context).width - 46).clamp(0.0, 480.0);
    return Theme(
      // تفترض عناصر المكتبة قياسات Material 2.
      data: ThemeData(
        useMaterial3: false,
        brightness: palette.brightness,
        colorScheme: Theme.of(context).colorScheme,
        fontFamily: 'Ibmp',
      ),
      child: Builder(
        builder: (context) => QuranLibraryScreen(
          parentContext: context,
          isDark: isDark,
          appLanguageCode: 'ar',
          backgroundColor: palette.paper,
          textColor: palette.text,
          ayahIconColor: palette.ayahMarker,
          ayahSelectedBackgroundColor: palette.selection,
          // التلوين يكفي علامةً؛ الأيقونة كانت تحجب رقم الآية.
          showAyahBookmarkedIcon: false,
          customBookmarksColor: _bookmarkColor,
          onPageChanged: onPageChanged,
          onPagePress: onPagePress,
          onAyahLongPress: (_, ayah) => onAyahLongPress(ayah),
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
            surahNameSize: 27,
          ),
          basmalaStyle: BasmalaStyle(basmalaColor: palette.text),
          // يرسم MushafFrame هذه العناوين داخل الإطار.
          topBottomQuranStyle: const TopBottomQuranStyle(
            surahNameColor: Colors.transparent,
            juzTextColor: Colors.transparent,
            hizbTextColor: Colors.transparent,
            pageNumberColor: Colors.transparent,
            sajdaNameColor: Colors.transparent,
          ),
          topBarStyle:
              QuranTopBarStyle.defaults(isDark: isDark, context: context)
                  .copyWith(
            backgroundColor: palette.background,
            textColor: palette.text,
            iconColor: palette.accent,
            accentColor: palette.accent,
            showBackButton: false,
          ),
          ayahStyle: AyahAudioStyle.defaults(isDark: isDark, context: context)
              .copyWith(
            backgroundColor: palette.background,
            dialogBackgroundColor: palette.background,
            textColor: palette.text,
            currentReaderColor: palette.text,
            playIconColor: palette.accent,
            seekBarThumbColor: palette.accent,
            seekBarActiveTrackColor: palette.accent,
            seekBarInactiveTrackColor: palette.progressRest,
            seekBarTimeContainerColor: palette.primary,
            dialogSelectedReaderColor: palette.accent,
            tabIndicatorColor: palette.accent,
            tabLabelColor: palette.accent,
          ),
          downloadFontsDialogStyle: DownloadFontsDialogStyle(
            dividerColor: palette.hairline,
            linearProgressBackgroundColor: palette.progressRest,
            linearProgressColor: palette.accent,
            downloadButtonBackgroundColor: palette.primary,
            iconColor: palette.accent,
          ),
        ),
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
