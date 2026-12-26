/// كتاب تفسير أو ترجمة من مصادر quran_library.
class TafsirBook {
  const TafsirBook({
    required this.index,
    required this.name,
    required this.fullName,
    required this.isTranslation,
    required this.isStored,
    required this.isRemovable,
  });

  final int index;
  final String name;
  final String fullName;
  final bool isTranslation;
  final bool isStored;

  /// الكتب المدمجة في التطبيق لا تُحذف.
  final bool isRemovable;
}
