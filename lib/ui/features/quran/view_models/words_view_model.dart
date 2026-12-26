import 'package:get/get.dart';

import '../../../../data/repositories/word_info_repository.dart';
import '../../../../domain/models/ayah.dart';
import '../../../../domain/models/playback.dart';
import '../../../../domain/models/word_info.dart';

/// كلمات آية: معانيها وإعرابها وتصريفها وقراءاتها.
class WordsViewModel extends GetxController {
  WordsViewModel(this._words, {required this.ayah});

  final WordInfoRepository _words;
  final Ayah ayah;

  WordTopic _topic = WordTopic.meaning;
  List<WordInfo?> _items = const [];
  bool _isLoading = false;

  WordTopic get topic => _topic;
  bool get isLoading => _isLoading;
  bool get isStored => _words.isStored(_topic);
  double? get download => _words.downloadOf(_topic);
  int? get playingWord => _words.playingWord(ayah);

  /// الكلمات التي لها بيان، مع ترتيب كلٍّ منها في الآية.
  List<(int, WordInfo)> get items => [
        for (final (index, item) in _items.indexed)
          if (item != null && item.content.trim().isNotEmpty) (index + 1, item),
      ];

  @override
  void onInit() {
    super.onInit();
    _words.addListener(update);
    _load();
  }

  @override
  void onClose() {
    _words
      ..removeListener(update)
      ..stopPronouncing();
    super.onClose();
  }

  void openTopic(WordTopic topic) {
    if (_topic == topic) return;
    _topic = topic;
    _load();
  }

  Future<void> _load() async {
    final topic = _topic;
    _items = const [];
    _isLoading = isStored;
    update();
    if (!isStored) return;
    final items = await _words.wordsOf(ayah, topic);
    if (topic != _topic || isClosed) return;
    _items = items;
    _isLoading = false;
    update();
  }

  Future<MediaOutcome> downloadTopic() async {
    final outcome = await _words.download(_topic);
    if (outcome.isDone && !isClosed) await _load();
    return outcome;
  }

  Future<MediaOutcome> pronounce(int number) => _words.pronounce(ayah, number);
}
