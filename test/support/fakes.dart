import 'dart:math';

import 'package:quran/data/repositories/dhikr_repository.dart';
import 'package:quran/data/repositories/quran_repository.dart';
import 'package:quran/data/services/app_update_service.dart';
import 'package:quran/data/services/attachment_service.dart';
import 'package:quran/data/services/database_service.dart';
import 'package:quran/data/services/feedback_api.dart';
import 'package:quran/data/services/haptics_service.dart';
import 'package:quran/data/services/key_value_store.dart';
import 'package:quran/data/services/sharing_service.dart';
import 'package:quran/domain/models/dhikr_category.dart';
import 'package:quran/data/content/mushaf_index.dart';
import 'package:quran/data/repositories/auto_scroll_repository.dart';
import 'package:quran/data/repositories/recitation_repository.dart';
import 'package:quran/data/repositories/riwayah_repository.dart';
import 'package:quran/data/repositories/surah_recitation_repository.dart';
import 'package:quran/data/repositories/tafsir_repository.dart';
import 'package:quran/data/repositories/tasmee_repository.dart';
import 'package:quran/data/repositories/word_info_repository.dart';
import 'package:quran/domain/models/ayah.dart';
import 'package:quran/domain/models/ayah_mark.dart';
import 'package:quran/domain/models/feedback.dart';
import 'package:quran/domain/models/playback.dart';
import 'package:quran/domain/models/reading_ribbon.dart';
import 'package:quran/domain/models/riwayah.dart';
import 'package:quran/domain/models/surah.dart';
import 'package:quran/domain/models/tafsir_book.dart';
import 'package:quran/domain/models/tasmee.dart';
import 'package:quran/domain/models/word_info.dart';
import 'package:quran_library/quran.dart' show AyahModel;
import 'dart:ui';

/// الخميس 24 ديسمبر 2026، الموافق 15 رجب 1448، صباحاً.
DateTime thursdayMorning() => DateTime(2026, 12, 24, 8);
DateTime thursdayEvening() => DateTime(2026, 12, 24, 17, 30);
DateTime fridayMorning() => DateTime(2026, 12, 25, 8);

class FakeStore implements KeyValueStore {
  FakeStore([Map<String, Object>? values]) : values = values ?? {};

  final Map<String, Object> values;

  @override
  T? read<T>(String key) => values[key] as T?;

  @override
  Future<void> write(String key, Object value) async => values[key] = value;
}

/// جدول الأذكار في الذاكرة، بالاستعلامين اللذين يحتاجهما المستودع.
class FakeDatabase implements DatabaseService {
  FakeDatabase([Map<DhikrCategory, List<(String, int)>> seed = const {}]) {
    for (final MapEntry(:key, :value) in seed.entries) {
      for (final (text, repetition) in value) {
        rows.add({
          'id': ++_lastId,
          'category': key.storageKey,
          'deker': text,
          'repetition': repetition,
        });
      }
    }
  }

  final List<Map<String, Object?>> rows = [];
  int _lastId = 0;

  @override
  Future<List<Map<String, Object?>>> query(
    String table, {
    List<String>? columns,
    String? where,
    List<Object?>? whereArgs,
    String? groupBy,
  }) async {
    if (groupBy != null) {
      final totals = <Object?, int>{};
      for (final row in rows) {
        totals.update(row[groupBy], (n) => n + 1, ifAbsent: () => 1);
      }
      return [
        for (final MapEntry(:key, :value) in totals.entries)
          {groupBy: key, 'total': value},
      ];
    }
    return [
      for (final row in rows)
        if (row['category'] == whereArgs!.single) {...row},
    ];
  }

  @override
  Future<int> insert(String table, Map<String, Object?> values) async {
    rows.add({'id': ++_lastId, ...values});
    return _lastId;
  }

  @override
  Future<int> update(String table, Map<String, Object?> values, int id) async {
    rows.firstWhere((row) => row['id'] == id).addAll(values);
    return 1;
  }

  @override
  Future<int> delete(String table, int id) async {
    rows.removeWhere((row) => row['id'] == id);
    return 1;
  }
}

class FakeHaptics implements HapticsService {
  int ticks = 0;

  @override
  Future<void> tick() async => ticks++;
}

class FakeSharing implements SharingService {
  String? copied;
  String? shared;

  @override
  Future<void> copy(String text) async => copied = text;

  @override
  Future<void> share(String text, {Rect? origin}) async => shared = text;
}

class FakeUpdates implements AppUpdateService {
  @override
  Future<void> checkForUpdate() async {}
}

/// فهرس المصحف حقيقي، وما يلمس quran_library مسجَّل فقط.
class FakeQuran extends QuranRepository {
  FakeQuran(this.store) : super(store);

  final FakeStore store;
  final marked = <AyahMark>[];
  int clearedSelections = 0;
  Riwayah _riwayah = Riwayah.hafs;

  @override
  Riwayah get riwayah => _riwayah;

  void show(Riwayah riwayah) {
    _riwayah = riwayah;
    notifyListeners();
  }

  /// آخر درجة حُفظت لحجم الخط.
  int? savedTextSize;

  @override
  int textSizeStep = 0;

  @override
  void setTextSizeStep(int step) {
    textSizeStep = step;
    notifyListeners();
  }

  @override
  void saveTextSize() => savedTextSize = textSizeStep;

  /// آيات كل صفحة، فالمصحف الحقيقي لا يُحمّل في الاختبارات.
  List<Ayah> pageAyahs = const [];

  @override
  List<Ayah> ayahsOfPage(int page) => pageAyahs;

  final preparedAyahs = <(int, int)>[];

  @override
  Future<void> prepareAyah(int surahNumber, int ayahNumber) async =>
      preparedAyahs.add((surahNumber, ayahNumber));

  @override
  void goTo(int page) => markRead(page);

  @override
  void markRead(int page) {
    store.values['last_page'] = page;
    notifyListeners();
  }

  @override
  void clearSelection() => clearedSelections++;

  @override
  Future<void> showAyah(Ayah ayah) async => goTo(ayah.page);

  @override
  Ayah ayahById(int id) => ayah(id: id, number: id);

  @override
  List<Ayah> searchAyahs(String query) =>
      query.contains('رب') ? [for (var i = 1; i <= 12; i++) ayahById(i)] : [];

  @override
  List<AyahMark> get marks => marked;

  @override
  void removeMark(AyahMark mark) {
    marked.remove(mark);
    notifyListeners();
  }

  @override
  Set<ReadingRibbon> ribbonsOf(Ayah ayah) => {
        for (final mark in marked)
          if (mark.ayah == ayah) mark.ribbon,
      };

  @override
  void toggleRibbon(Ayah ayah, ReadingRibbon ribbon) {
    final before = marked.length;
    marked.removeWhere((mark) => mark.ayah == ayah && mark.ribbon == ribbon);
    if (marked.length == before) {
      marked.add(AyahMark(id: before + 1, ribbon: ribbon, ayah: ayah));
    }
    notifyListeners();
  }
}

class FakeRiwayahs extends RiwayahRepository {
  FakeRiwayahs(this.quran) : super(quran);

  final FakeQuran quran;
  final stored = {Riwayah.hafs};
  MediaOutcome outcome = MediaOutcome.done;

  @override
  Riwayah? downloading;
  @override
  double get downloadFraction => .45;
  @override
  bool isStored(Riwayah riwayah) => stored.contains(riwayah);
  @override
  int? sizeOf(Riwayah riwayah) => riwayah.isHafs ? null : 59793813;

  void startDownload(Riwayah riwayah) {
    downloading = riwayah;
    notifyListeners();
  }

  @override
  void cancelDownload() {
    downloading = null;
    notifyListeners();
  }

  @override
  Future<MediaOutcome> select(Riwayah riwayah) async {
    if (!outcome.isDone) return outcome;
    stored.add(riwayah);
    quran.show(riwayah);
    return outcome;
  }

  @override
  Future<void> delete(Riwayah riwayah) async {
    stored.remove(riwayah);
    notifyListeners();
  }
}

const _ayahText = 'رَبَّنَآ ءَاتِنَا فِي ٱلدُّنۡيَا حَسَنَةٗ وَفِي ٱلۡأٓخِرَةِ '
    'حَسَنَةٗ وَقِنَا عَذَابَ ٱلنَّارِ';

Ayah ayah({
  int id = 1,
  int surah = 63,
  int number = 1,
  int page = 555,
  Riwayah riwayah = Riwayah.hafs,
}) =>
    Ayah(
      id: id,
      surah: surahs[surah - 1],
      number: number,
      page: page,
      text: _ayahText,
      riwayah: riwayah,
    );

class FakeRecitation extends RecitationRepository {
  FakeRecitation(super.quran);

  final played = <(int, bool)>[];
  MediaOutcome outcome = MediaOutcome.done;

  @override
  bool isOpen = false;
  @override
  bool isPlaying = false;
  @override
  bool isPreparing = false;
  @override
  int reciterIndex = 0;
  @override
  int? downloadingSurah;
  @override
  Ayah current = ayah();
  @override
  String get reciterName => reciters[reciterIndex].name;
  @override
  List<Reciter> get reciters => const [
        Reciter(index: 0, name: 'عبد الباسط عبد الصمد'),
        Reciter(index: 1, name: 'محمد صديق المنشاوي'),
      ];
  @override
  bool get keepsPlayed => true;
  @override
  bool get keepsOnMobileData => false;
  @override
  Stream<PlaybackProgress> get progress => Stream.value(
        const PlaybackProgress(
          position: Duration(seconds: 65),
          duration: Duration(seconds: 130),
        ),
      );

  @override
  Future<MediaOutcome> play(int ayahId, {required bool single}) async {
    if (!outcome.isDone) return outcome;
    played.add((ayahId, single));
    isOpen = isPlaying = true;
    notifyListeners();
    return outcome;
  }

  @override
  Future<void> close() async {
    isOpen = isPlaying = false;
    notifyListeners();
  }

  @override
  Future<MediaOutcome> selectReciter(int index) async {
    reciterIndex = index;
    notifyListeners();
    return outcome;
  }

  @override
  double downloadedShare(int surahNumber) =>
      surahNumber.isEven ? 1 : (surahNumber % 10) / 10;
}

class FakeSurahRecitation extends SurahRecitationRepository {
  // لا يكتمل تحميل المصحف في الاختبار، فلا يتابعه المستودع الأصلي.
  FakeSurahRecitation(this._quran) : super(_quran) {
    _quran.addListener(notifyListeners);
  }

  final QuranRepository _quran;
  final played = <(int, Duration?)>[];

  @override
  bool isPlaying = false;
  @override
  late Surah current = _quran.surahs[62];
  @override
  int? downloadingSurah;
  @override
  double get downloadFraction => .4;
  @override
  Duration get lastPosition => const Duration(seconds: 90);
  @override
  bool isReady = true;
  @override
  bool isLoaded = false;
  @override
  List<Surah> get surahs => _quran.surahs;
  @override
  int get reciterIndex => 0;
  @override
  String get reciterName => reciters.first.name;
  @override
  List<Reciter> get reciters =>
      const [Reciter(index: 0, name: 'محمد صديق المنشاوي (المصحف المرتل)')];
  @override
  bool isStored(int surahNumber) => surahNumber.isEven;
  @override
  Stream<PlaybackProgress> get progress => const Stream.empty();

  @override
  Future<MediaOutcome> play(Surah surah, {Duration? from}) async {
    played.add((surah.number, from));
    current = surah;
    isPlaying = isLoaded = true;
    notifyListeners();
    return MediaOutcome.done;
  }

  @override
  Future<void> pause() async {
    isPlaying = false;
    notifyListeners();
  }
}

class FakeAutoScroll extends AutoScrollRepository {
  FakeAutoScroll(super.quran);

  @override
  bool isActive = false;
  @override
  bool isPaused = false;
  @override
  double speed = 1;
  @override
  int pageCount = 5;
  @override
  ScrollStop stop = ScrollStop.pages;

  @override
  void setSpeed(double value) {
    speed = value;
    notifyListeners();
  }

  @override
  void setStop(ScrollStop value) {
    stop = value;
    notifyListeners();
  }

  @override
  void setPageCount(int value) {
    pageCount = value;
    notifyListeners();
  }

  @override
  void start(int page) {
    isActive = true;
    notifyListeners();
  }

  @override
  void togglePause() {
    isPaused = !isPaused;
    notifyListeners();
  }

  @override
  void close() {
    isActive = isPaused = false;
    notifyListeners();
  }
}

class FakeTasmee extends TasmeeRepository {
  FakeTasmee(super.quran);

  final recordedAyahs = <int>[];

  @override
  bool isOn = false;
  @override
  TasmeePhase phase = TasmeePhase.idle;
  @override
  bool isAwaitingVoice = false;
  @override
  int readWords = 0;
  @override
  int totalWords = 120;
  @override
  bool areWordsShown = false;
  @override
  TasmeeStyleMode mode = TasmeeStyleMode.tasmee;
  @override
  TasmeeRigor rigor = TasmeeRigor.balanced;
  @override
  bool keepsGoing = false;
  @override
  bool isOnline = true;
  @override
  bool isModelReady = true;
  @override
  bool isDownloadingModel = false;
  @override
  double modelFraction = 0;
  @override
  String? problem;
  @override
  TasmeeReport? report;
  @override
  WordCorrection? correction;
  @override
  bool isHearingWord = false;
  @override
  bool? isWordRight;
  @override
  List<Ayah> get ayahs => [for (var i = 1; i <= 3; i++) ayah(id: i, number: i)];

  void changed(void Function() change) {
    change();
    notifyListeners();
  }

  @override
  Future<void> enter() async => changed(() => isOn = true);
  @override
  void exit() => changed(() => isOn = false);
  @override
  Future<void> start() async => changed(() => phase = TasmeePhase.listening);
  @override
  Future<void> stop() async => changed(() => phase = TasmeePhase.idle);
  @override
  Future<void> startAyah(int index) async {
    recordedAyahs.add(index);
    await start();
  }

  @override
  Future<void> setMode(TasmeeStyleMode mode) async =>
      changed(() => this.mode = mode);
  @override
  Future<void> closeCorrection({required bool isRight}) async =>
      changed(() => correction = null);
}

class FakeTafsir extends TafsirRepository {
  FakeTafsir(super.quran, super.store);

  Future<String?> Function(Ayah ayah) source = (ayah) async =>
      'تفسير الآية ${ayah.number} { رَبَّنَا آتِنَا } وهو من جوامع الدعاء. ' *
      12;
  int _selected = 0;

  @override
  bool hasTajweedNotes = false;
  @override
  double? get tajweedDownload => null;
  @override
  int? get downloadingBook => null;
  @override
  List<TafsirBook> get books => const [
        TafsirBook(
          index: 0,
          name: 'تفسير السعدي',
          fullName: 'تيسير الكريم الرحمن في تفسير كلام المنان',
          isTranslation: false,
          isStored: true,
          isRemovable: false,
        ),
        TafsirBook(
          index: 1,
          name: 'تفسير ابن كثير',
          fullName: 'تفسير القرآن العظيم',
          isTranslation: false,
          isStored: false,
          isRemovable: false,
        ),
        TafsirBook(
          index: 2,
          name: 'English',
          fullName: 'English',
          isTranslation: true,
          isStored: true,
          isRemovable: false,
        ),
      ];
  @override
  TafsirBook get selected => books[_selected];
  @override
  Future<MediaOutcome> select(TafsirBook book) async {
    if (!book.isStored) return MediaOutcome.offline;
    _selected = book.index;
    notifyListeners();
    return MediaOutcome.done;
  }

  @override
  Future<String?> textOf(Ayah ayah) => source(ayah);
}

class FakeWords extends WordInfoRepository {
  FakeWords(super.quran);

  final stored = {WordTopic.meaning};

  @override
  bool isStored(WordTopic topic) => stored.contains(topic);
  @override
  double? downloadOf(WordTopic topic) => null;
  @override
  Future<MediaOutcome> download(WordTopic topic) async {
    stored.add(topic);
    notifyListeners();
    return MediaOutcome.done;
  }

  @override
  Future<List<WordInfo?>> wordsOf(Ayah ayah, WordTopic topic) async => [
        const WordInfo(word: 'رَبَّنَآ', content: '(الرب) المالك المدبّر'),
        null,
        const WordInfo(word: 'حَسَنَةٗ', content: 'ما يسرّ ويحسن'),
      ];
  @override
  int? playingWord(Ayah ayah) => null;
  @override
  Future<MediaOutcome> pronounce(Ayah ayah, int number) async =>
      MediaOutcome.offline;
  @override
  Future<void> stopPronouncing() async {}
}

AyahModel ayahModel({required int surah, required int number}) => AyahModel(
      ayahUQNumber: number,
      ayahNumber: number,
      text: 'نص',
      ayaTextEmlaey: 'نص',
      juz: 1,
      page: 1,
      surahNumber: surah,
    );

const wakingSeed = {
  DhikrCategory.waking: [('ذكر أول', 1), ('ذكر ثان', 2)],
};

DhikrRepository dhikrRepository({
  Map<DhikrCategory, List<(String, int)>> seed = wakingSeed,
  FakeStore? store,
  FakeDatabase? database,
}) =>
    DhikrRepository(database ?? FakeDatabase(seed), store ?? FakeStore());

/// يعيد دائماً العنصر ذا الترتيب [index].
class FixedRandom implements Random {
  const FixedRandom(this.index);

  final int index;

  @override
  int nextInt(int max) => index % max;

  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;
}

/// خادم الملاحظات في الذاكرة. لا يصل شيء من الاختبارات إلى الخادم الحقيقي.
class FakeFeedbackApi implements FeedbackApi {
  final Map<String, FeedbackNote> stored = {};
  final uploads = <String>[];
  final emails = <String?>[];
  int posts = 0;

  /// يُرمى بدل تنفيذ الطلب.
  FeedbackApiException? failure;

  /// يصل الطلب ثم ينقطع الاتصال قبل الجواب.
  bool losesAnswer = false;

  void _check() {
    if (failure case final failure?) throw failure;
  }

  void _answer() {
    if (losesAnswer) throw const FeedbackApiException(null);
  }

  @override
  Future<FeedbackNote> create({
    required String token,
    required String message,
    String? email,
    List<String> mediaUrls = const [],
  }) async {
    _check();
    posts++;
    emails.add(email);
    final note = stored[token] = FeedbackNote(
      token: token,
      message: FeedbackMessage(
        id: 'note-$posts',
        body: message,
        isFromAdmin: false,
        sentAt: thursdayMorning(),
        mediaUrls: mediaUrls,
      ),
      status: FeedbackStatus.planned,
    );
    _answer();
    return note;
  }

  @override
  Future<FeedbackNote> note(String token) async {
    _check();
    return stored[token] ?? (throw const FeedbackApiException(404));
  }

  @override
  Future<FeedbackMessage> reply(String token, String text) async {
    _check();
    posts++;
    final reply = _add(token, text, isFromAdmin: false);
    _answer();
    return reply;
  }

  FeedbackMessage adminReplies(String token, String text) =>
      _add(token, text, isFromAdmin: true);

  FeedbackMessage _add(String token, String text, {required bool isFromAdmin}) {
    final note = stored[token]!;
    final reply = FeedbackMessage(
      id: 'reply-${note.replies.length}',
      body: text,
      isFromAdmin: isFromAdmin,
      sentAt: thursdayMorning(),
    );
    stored[token] = note.copyWith(replies: [...note.replies, reply]);
    return reply;
  }

  @override
  Future<String> upload(
    String path, {
    void Function(double fraction)? onProgress,
  }) async {
    _check();
    uploads.add(path);
    onProgress?.call(1);
    return 'https://media.test/$path';
  }
}

class FakeAttachments implements AttachmentService {
  final kept = <String>{};
  List<Attachment> images = const [];
  Attachment? video;
  int size = 1000;

  @override
  Future<List<Attachment>> pickImages() async => images;
  @override
  Future<Attachment?> pickVideo() async => video;
  @override
  Future<int> sizeOf(String path) async => size;
  @override
  Future<String> keep(String path, String name) async {
    kept.add('kept-$path');
    return 'kept-$path';
  }

  @override
  Future<String> pathOf(String name) async => name;
  @override
  Future<bool> exists(String name) async => kept.contains(name);
  @override
  Future<void> discard(Iterable<String> names) async => kept.removeAll(names);
}
