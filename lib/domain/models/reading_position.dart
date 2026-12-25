import 'surah.dart';

/// موضع في المصحف: الصفحة وما تبدأ به من سورة وجزء.
class ReadingPosition {
  const ReadingPosition({
    required this.page,
    required this.surah,
    required this.juz,
  });

  final int page;
  final Surah surah;
  final int juz;
}
