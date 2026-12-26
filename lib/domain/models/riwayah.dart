/// رواية المصحف المعروض.
enum Riwayah {
  hafs('حفص عن عاصم'),
  warsh('ورش عن نافع');

  const Riwayah(this.label);

  final String label;

  /// ألوان التجويد وأحكامه وبيان الكلمات والتسميع معدّة على رواية حفص، فتختفي
  /// مع غيرها.
  bool get isHafs => this == hafs;
}
