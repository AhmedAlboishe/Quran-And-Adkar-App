/// دور المقطع داخل نص التفسير أو بيان الكلمة.
enum TextRole { plain, ayah, emphasis }

class TextSegment {
  const TextSegment(this.text, [this.role = TextRole.plain]);

  final String text;
  final TextRole role;

  @override
  bool operator ==(Object other) =>
      other is TextSegment && other.text == text && other.role == role;

  @override
  int get hashCode => Object.hash(text, role);

  @override
  String toString() => '${role.name}: $text';
}

final _tag = RegExp('<[^>]*>');
final _lineBreak = RegExp(r'^<\s*(br|/p|/div)\b', caseSensitive: false);
final _ayahSpan = RegExp('class="[^"]*(c5|hafs)', caseSensitive: false);
final _emphasisSpan = RegExp('class="[^"]*c[124]', caseSensitive: false);

/// حركة انفصلت عن حرفها في بعض المصادر: «اللَّهِ ْ».
final _strayMarks = RegExp('\\s+[\u064B-\u0652]+(?=\\s|\$)');
final _marks = RegExp(r'\{([^{}]*)\}|@([^@/]*)/');

const _entities = {
  '&nbsp;': ' ',
  '&quot;': '"',
  '&lt;': '<',
  '&gt;': '>',
  '&#39;': "'",
  '&amp;': '&',
};

/// يفكّ نصوص المصادر إلى مقاطع: الآيات بين قوسين معقوفين أو في وسم خاص،
/// والمميَّز بين `@` و`/`، ويسقط بقية وسوم HTML.
List<TextSegment> parseAnnotated(String source) {
  final segments = <TextSegment>[];
  final roles = <TextRole>[];

  void add(String text, TextRole role) {
    if (text.isEmpty) return;
    if (segments.isNotEmpty && segments.last.role == role) {
      text = segments.removeLast().text + text;
    }
    segments.add(TextSegment(text, role));
  }

  void addText(String raw) {
    var text = raw;
    _entities.forEach((entity, char) => text = text.replaceAll(entity, char));
    final role = roles.isEmpty ? TextRole.plain : roles.last;
    if (role != TextRole.plain) return add(text, role);
    var start = 0;
    for (final match in _marks.allMatches(text)) {
      add(text.substring(start, match.start), role);
      if (match[1] case final ayah?) {
        final text = ayah.replaceAll(_strayMarks, '').trim();
        add('﴿$text﴾', TextRole.ayah);
      } else {
        add(match[2]!.trim(), TextRole.emphasis);
        add(' ', role);
      }
      start = match.end;
    }
    add(text.substring(start), role);
  }

  var start = 0;
  for (final match in _tag.allMatches(source)) {
    addText(source.substring(start, match.start));
    start = match.end;
    final tag = match[0]!;
    if (_lineBreak.hasMatch(tag)) {
      add('\n', TextRole.plain);
    } else if (tag.startsWith('<span')) {
      roles.add(
        _ayahSpan.hasMatch(tag)
            ? TextRole.ayah
            : _emphasisSpan.hasMatch(tag)
                ? TextRole.emphasis
                : TextRole.plain,
      );
    } else if (tag.startsWith('</span') && roles.isNotEmpty) {
      roles.removeLast();
    }
  }
  addText(source.substring(start));

  return [
    for (final (index, segment) in segments.indexed)
      TextSegment(
        _tidy(
          segment.text,
          isFirst: index == 0,
          isLast: index == segments.length - 1,
        ),
        segment.role,
      ),
  ];
}

String _tidy(String text, {required bool isFirst, required bool isLast}) {
  var out = text
      .replaceAll(RegExp('[ \t]+'), ' ')
      .replaceAll(RegExp(r' ?\n ?'), '\n')
      .replaceAll(RegExp('\n{3,}'), '\n\n');
  if (isFirst) out = out.trimLeft();
  if (isLast) out = out.trimRight();
  return out;
}

/// يعيد فواصل الفقرات التي سقطت من نص التعريف بالسورة، ويحذف عنوانه المكرر.
String tidyIntro(String text) => text
    .replaceFirst(RegExp(r'^\s*\[[^\]]*\]\s*'), '')
    .replaceAll(RegExp(r' *\.(?=[\u0621-\u064A])'), '.\n')
    .replaceAll(RegExp(r':(?=[\u0621-\u064A])'), ': ')
    .trim();

/// «كتاب فتح القدير [الشوكاني]» ← «فتح القدير، الشوكاني».
String tidySource(String text) => text
    .replaceFirst(RegExp(r'^كتاب '), '')
    .replaceAll(RegExp(r'\s*[\[|]\s*'), '، ')
    .replaceAll(']', '')
    .trim();

/// هل النص عربي؟ الترجمات الأجنبية تُكتب من اليسار.
bool isArabicText(String text) {
  final arabic = RegExp('[\u0621-\u064A]').allMatches(text).length;
  final latin = RegExp('[A-Za-zÀ-ӿ]').allMatches(text).length;
  return arabic >= latin;
}
