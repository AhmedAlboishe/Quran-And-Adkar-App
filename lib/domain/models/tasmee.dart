import 'ayah.dart';

/// طريقة التسميع.
enum TasmeeStyleMode {
  tasmee('تسميع', 'تختفي الكلمات وتظهر حين تقرؤها'),
  corrector('تصحيح', 'يقف عند الخطأ لتعيد الكلمة'),
  teacher('معلّم', 'تستمع إلى الآية ثم تقرؤها');

  const TasmeeStyleMode(this.label, this.note);

  final String label;
  final String note;
}

enum TasmeeRigor {
  lenient('ميسّرة', 'تتجاوز الفروق الطفيفة'),
  balanced('متوسطة', 'توازن بين الدقة والتيسير'),
  strict('دقيقة', 'تنبّه إلى كل خطأ');

  const TasmeeRigor(this.label, this.note);

  final String label;
  final String note;
}

enum TasmeePhase { idle, preparing, listening, paused, reviewing }

enum MistakeKind {
  pronunciation('نطق'),
  vowels('تشكيل'),
  tajweed('تجويد');

  const MistakeKind(this.label);

  final String label;
}

class TasmeeMistake {
  const TasmeeMistake({
    required this.kind,
    required this.word,
    required this.description,
    required this.place,
  });

  final MistakeKind kind;
  final String word;
  final String description;

  /// «الكهف، الآية ٢٤»، أو نص فارغ إن لم يُعرف الموضع.
  final String place;
}

class TasmeeReport {
  const TasmeeReport({required this.message, this.mistakes = const []});

  /// خلاصة المراجعة، أو سبب تعذّرها.
  final String message;
  final List<TasmeeMistake> mistakes;

  int countOf(MistakeKind kind) =>
      mistakes.where((mistake) => mistake.kind == kind).length;
}

/// كلمة أخطأ فيها القارئ في وضع التصحيح.
class WordCorrection {
  const WordCorrection({
    required this.ayah,
    required this.number,
    required this.word,
    required this.previousWord,
    required this.kind,
    this.expected,
    this.heard,
  });

  final Ayah ayah;

  /// ترتيب الكلمة في الآية.
  final int number;
  final String word;

  /// تُقرأ معها وصلاً عند الإعادة.
  final String previousWord;
  final MistakeKind kind;
  final String? expected;
  final String? heard;
}
