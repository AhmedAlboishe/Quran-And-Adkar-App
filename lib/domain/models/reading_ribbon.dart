/// أشرطة العلامات في المصحف.
///
/// [storageCode] هو الرمز الذي تحفظ به quran_library العلامة، فتغييره
/// يخفي علامات المستخدم السابقة. أما [color] فللعرض وحده.
enum ReadingRibbon {
  gold(0xAAFFD354, 0xFFF0C983, 'ذهبية'),
  green(0xAA00CD00, 0xFF8FD0C5, 'خضراء'),
  red(0xAAF36077, 0xFFE79A80, 'حمراء');

  const ReadingRibbon(this.storageCode, this.color, this.label);

  final int storageCode;
  final int color;
  final String label;
}
