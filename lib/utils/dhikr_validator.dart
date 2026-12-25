/// شروط إدخال الذكر. تعيد الدالتان رسالة الخطأ، أو null عند الصحة.
abstract final class DhikrValidator {
  static const maxRepetition = 9999;

  static String? text(String? value) =>
      (value ?? '').trim().isEmpty ? 'يرجى إدخال نص' : null;

  static String? repetition(String? value) {
    final number = parseRepetition(value);
    if (number == null || number < 1) return 'يرجى إدخال عدد صحيح';
    if (number > maxRepetition) return 'يرجى إدخال أقل من 5 أرقام';
    return null;
  }

  /// يقبل الأرقام العربية المشرقية والمغربية.
  static int? parseRepetition(String? value) {
    final latin = (value ?? '').trim().replaceAllMapped(
          RegExp('[٠-٩]'),
          (match) => '${match[0]!.codeUnitAt(0) - 0x660}',
        );
    return int.tryParse(latin);
  }
}
