import '../../utils/arabic_text.dart';
import 'riwayah.dart';
import 'surah.dart';

/// آية بموضعها ونصها.
class Ayah {
  const Ayah({
    required this.id,
    required this.surah,
    required this.number,
    required this.page,
    required this.text,
    this.riwayah = Riwayah.hafs,
  });

  /// ترتيبها في مصحف روايتها كله، من 1 إلى 6236 في حفص.
  final int id;
  final Surah surah;

  /// ترتيبها في سورتها.
  final int number;
  final int page;
  final String text;

  /// الرواية التي منها رقم الآية ونصها.
  final Riwayah riwayah;

  /// «الكهف، الآية ٢٤»
  String get title => '${surah.name}، الآية ${number.toArabic()}';

  @override
  bool operator ==(Object other) => other is Ayah && other.id == id;

  @override
  int get hashCode => id;
}
