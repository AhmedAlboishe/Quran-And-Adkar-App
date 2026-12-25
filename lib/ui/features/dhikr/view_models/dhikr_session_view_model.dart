import 'package:get/get.dart';

import '../../../../data/repositories/dhikr_repository.dart';
import '../../../../data/services/haptics_service.dart';
import '../../../../domain/models/dhikr.dart';
import '../../../../domain/models/dhikr_category.dart';

enum DhikrSessionStage { reading, completed, leaving }

/// جلسة قراءة تصنيف واحد: العدّ، والتقدّم، وتحرير الأذكار.
class DhikrSessionViewModel extends GetxController {
  DhikrSessionViewModel({
    required this.category,
    required DhikrRepository repository,
    required HapticsService haptics,
  })  : _repository = repository,
        _haptics = haptics;

  final DhikrCategory category;
  final DhikrRepository _repository;
  final HapticsService _haptics;

  final Map<int, int> _counts = {};
  List<Dhikr> _items = const [];
  bool _isLoading = true;
  bool _isEditing = false;
  int _sessionCount = 0;
  DhikrSessionStage _stage = DhikrSessionStage.reading;

  bool get isLoading => _isLoading;
  bool get isEditing => _isEditing;
  bool get isEmpty => !_isLoading && _items.isEmpty;
  int get total => _items.length;
  int get completed => _items.where(isDone).length;
  int get sessionCount => _sessionCount;
  int get totalRead => _repository.totalRead;
  DhikrSessionStage get stage => _stage;

  /// ما يُعرض في القائمة: كل الأذكار عند التحرير، وإلا ما لم يكتمل بعد.
  List<Dhikr> get visibleItems => _isEditing
      ? _items
      : [
          for (final item in _items)
            if (!isDone(item)) item,
        ];

  int countOf(Dhikr item) => _counts[item.id] ?? 0;
  bool isDone(Dhikr item) => countOf(item) >= item.repetition;

  @override
  void onInit() {
    super.onInit();
    _load();
  }

  Future<void> _load() async {
    _items = await _repository.byCategory(category);
    _isLoading = false;
    update();
  }

  void count(Dhikr item) {
    if (isDone(item) || _stage != DhikrSessionStage.reading) return;
    _counts[item.id] = countOf(item) + 1;
    _sessionCount++;
    _haptics.tick();
    _repository.addToTotal(1);
    if (_items.every(isDone)) _stage = DhikrSessionStage.completed;
    update();
  }

  /// عند الرجوع قبل الإتمام: يعرض ملخص ما قُرئ ويعيد true،
  /// أو يعيد false إن لم يُقرأ شيء أو كان الملخص ظاهراً.
  bool showSummaryBeforeLeaving() {
    if (_sessionCount == 0 || _stage != DhikrSessionStage.reading) return false;
    _stage = DhikrSessionStage.leaving;
    update();
    return true;
  }

  void toggleEditing() {
    _isEditing = !_isEditing;
    update();
  }

  Future<void> add({required String text, required int repetition}) async {
    final item = await _repository.add(
      category: category,
      text: text,
      repetition: repetition,
    );
    _items = [..._items, item];
    update();
  }

  Future<void> edit(
    Dhikr item, {
    required String text,
    required int repetition,
  }) async {
    final edited = item.copyWith(text: text, repetition: repetition);
    await _repository.update(edited);
    _items = [
      for (final current in _items) current.id == item.id ? edited : current,
    ];
    update();
  }

  Future<void> delete(Dhikr item) async {
    await _repository.delete(item);
    _items = [
      for (final current in _items)
        if (current.id != item.id) current,
    ];
    _counts.remove(item.id);
    if (_items.isEmpty) _isEditing = false;
    update();
  }
}
