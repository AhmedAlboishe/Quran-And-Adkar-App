import 'ayah.dart';
import 'reading_ribbon.dart';

/// علامة وضعها المستخدم على آية.
class AyahMark {
  const AyahMark({required this.id, required this.ribbon, required this.ayah});

  final int id;
  final ReadingRibbon ribbon;
  final Ayah ayah;
}
