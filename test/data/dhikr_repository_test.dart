import 'package:flutter_test/flutter_test.dart';
import 'package:quran/domain/models/dhikr_category.dart';

import '../support/fakes.dart';

void main() {
  test('إضافة وتعديل وحذف مع إشعار المستمعين', () async {
    final repository = dhikrRepository(seed: const {});
    var notifications = 0;
    repository.addListener(() => notifications++);

    final added = await repository.add(
      category: DhikrCategory.personal,
      text: 'أستغفر الله',
      repetition: 100,
    );
    expect(await repository.countByCategory(), {DhikrCategory.personal: 1});

    await repository.update(added.copyWith(repetition: 70));
    final saved = (await repository.byCategory(DhikrCategory.personal)).single;
    expect((saved.id, saved.text, saved.repetition),
        (added.id, 'أستغفر الله', 70));

    await repository.delete(saved);
    expect(await repository.byCategory(DhikrCategory.personal), isEmpty);
    expect(notifications, 3);
  });

  test('التصنيف بمفتاحه القديم في قاعدة البيانات', () async {
    final database = FakeDatabase(wakingSeed);
    expect(database.rows.first['category'], 'أذكار الإستيقاظ');
    database.rows.add({'id': 99, 'category': 'مجهول'});
    expect(
      await dhikrRepository(database: database).countByCategory(),
      {DhikrCategory.waking: 2},
    );
  });

  test('المجموع يتراكم على المحفوظ', () async {
    final store = FakeStore({'totalAdkar': 40});
    final repository = dhikrRepository(store: store);
    await repository.addToTotal(2);
    expect(repository.totalRead, 42);
    expect(store.values['totalAdkar'], 42);
  });
}
