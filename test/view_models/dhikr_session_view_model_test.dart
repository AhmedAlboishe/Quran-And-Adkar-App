import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/repositories/dhikr_repository.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/ui/features/dhikr/view_models/dhikr_session_view_model.dart';

import '../support/fakes.dart';

void main() {
  late DhikrRepository repository;
  late FakeHaptics haptics;

  Future<DhikrSessionViewModel> start([
    DhikrCategory category = DhikrCategory.waking,
  ]) async {
    final viewModel = DhikrSessionViewModel(
      category: category,
      repository: repository,
      haptics: haptics,
    )..onStart();
    await pumpEventQueue();
    return viewModel;
  }

  setUp(() {
    repository = dhikrRepository();
    haptics = FakeHaptics();
  });

  test('العدّ حتى الإتمام', () async {
    final session = await start();
    final [first, second] = session.visibleItems;

    session.count(first);
    expect(session.visibleItems, [second]);
    expect((session.completed, session.total), (1, 2));

    session.count(first); // مكتمل، فلا يُحسب
    session.count(second);
    expect(session.stage, DhikrSessionStage.reading);
    session.count(second);

    expect(session.stage, DhikrSessionStage.completed);
    expect((session.sessionCount, session.totalRead), (3, 3));
    expect(haptics.ticks, 3);
    expect(session.showSummaryBeforeLeaving(), isFalse);
  });

  test('الرجوع قبل القراءة مباشر، وبعدها يعرض الملخص مرة', () async {
    final session = await start();
    expect(session.showSummaryBeforeLeaving(), isFalse);
    session.count(session.visibleItems.first);
    expect(session.showSummaryBeforeLeaving(), isTrue);
    expect(session.stage, DhikrSessionStage.leaving);
    expect(session.showSummaryBeforeLeaving(), isFalse);
  });

  test('وضع التعديل يعرض المكتمل، والحذف يخرج منه عند الفراغ', () async {
    final session = await start();
    session.count(session.visibleItems.first);
    session.toggleEditing();
    expect(session.visibleItems, hasLength(2));

    await session.edit(session.visibleItems.last, text: 'معدّل', repetition: 5);
    expect(session.visibleItems.last.text, 'معدّل');
    expect(session.visibleItems.last.repetition, 5);

    for (final item in [...session.visibleItems]) {
      await session.delete(item);
    }
    expect((session.isEmpty, session.isEditing), (true, false));
  });

  test('الإضافة إلى تصنيف فارغ', () async {
    final session = await start(DhikrCategory.personal);
    expect(session.isEmpty, isTrue);
    await session.add(text: 'جديد', repetition: 1);
    expect(session.visibleItems.single.text, 'جديد');
    expect(session.isEmpty, isFalse);
  });
}
