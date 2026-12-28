class Reciter {
  const Reciter({required this.index, required this.name});

  /// ترتيبه في قائمة quran_library، وبه يُحفظ الاختيار.
  final int index;
  final String name;
}

class PlaybackProgress {
  const PlaybackProgress({required this.position, required this.duration});

  static const zero =
      PlaybackProgress(position: Duration.zero, duration: Duration.zero);

  final Duration position;
  final Duration duration;

  double get fraction => duration.inMilliseconds == 0
      ? 0
      : (position.inMilliseconds / duration.inMilliseconds).clamp(0, 1);
}

/// نتيجة طلب يحتاج الشبكة.
enum MediaOutcome {
  done,
  offline,

  /// لا تسجيل للسورة عند القارئ المختار.
  unrecorded,
  failed;

  bool get isDone => this == done;
}
