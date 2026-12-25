import 'dhikr_category.dart';

class Dhikr {
  const Dhikr({
    required this.id,
    required this.category,
    required this.text,
    required this.repetition,
  });

  factory Dhikr.fromRow(
    DhikrCategory category,
    Map<String, Object?> row,
  ) =>
      Dhikr(
        id: row['id']! as int,
        category: category,
        text: row['deker']! as String,
        repetition: row['repetition']! as int,
      );

  final int id;
  final DhikrCategory category;
  final String text;
  final int repetition;

  Dhikr copyWith({String? text, int? repetition}) => Dhikr(
        id: id,
        category: category,
        text: text ?? this.text,
        repetition: repetition ?? this.repetition,
      );
}
