enum DhikrCategory {
  // «الإستيقاظ» بالهمزة هي القيمة المخزّنة في قاعدة البيانات، فلا تُغيَّر.
  waking('أذكار الإستيقاظ', 'أذكار الاستيقاظ'),
  morning('أذكار الصباح', 'أذكار الصباح'),
  evening('أذكار المساء', 'أذكار المساء'),
  sleep('أذكار النوم', 'أذكار النوم'),
  personal('أذكاري', 'أذكاري');

  const DhikrCategory(this.storageKey, this.title);

  final String storageKey;
  final String title;

  /// يعيد null إن كان التصنيف غير معروف.
  static DhikrCategory? fromStorage(Object? key) =>
      values.where((c) => c.storageKey == key).firstOrNull;
}
