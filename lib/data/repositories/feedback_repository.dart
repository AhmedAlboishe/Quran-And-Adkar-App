import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../domain/models/feedback.dart';
import '../../utils/clock.dart';
import '../services/attachment_service.dart';
import '../services/feedback_api.dart';
import '../services/key_value_store.dart';

/// ملاحظات المستخدم وردود المشرف عليها.
///
/// كل رسالة تُحفظ في صندوق الصادر قبل إرسالها ولا تخرج منه إلا بعد وصولها،
/// فلا تضيع بانقطاع الاتصال ولا بإغلاق التطبيق.
class FeedbackRepository extends ChangeNotifier {
  FeedbackRepository({
    required KeyValueStore store,
    required FeedbackApi api,
    required AttachmentService attachments,
    Clock clock = DateTime.now,
  })  : _store = store,
        _api = api,
        _attachments = attachments,
        _clock = clock;

  static const _notesKey = 'feedback_notes';
  static const _outboxKey = 'feedback_outbox';

  final KeyValueStore _store;
  final FeedbackApi _api;
  final AttachmentService _attachments;
  final Clock _clock;
  final _random = Random.secure();

  late final List<FeedbackNote> _notes = _read(
    _notesKey,
    FeedbackNote.fromJson,
  );
  late final List<OutgoingFeedback> _outbox = _read(
    _outboxKey,
    OutgoingFeedback.fromJson,
  );

  /// معرّفات ما يُرسل الآن، فلا يُرسل مرتين معاً.
  final _sending = <String>{};
  StreamSubscription<void>? _connection;

  /// الملاحظات بردودها وبما لم يُرسل منها، الأحدث أولاً.
  List<FeedbackNote> get notes => [
        for (final entry in _outbox)
          if (!entry.isReply) entry.asNote,
        for (final note in _notes) _withWaitingReplies(note),
      ]..sort((a, b) => b.message.sentAt.compareTo(a.message.sentAt));

  FeedbackNote? noteOf(String token) =>
      notes.where((note) => note.token == token).firstOrNull;

  bool get hasUnread => _notes.any((note) => note.hasUnread);

  /// يرسل ما بقي في الصادر كلما أصدر [connected]، ويجلب الردود الجديدة.
  void start(Stream<void> connected) {
    _connection = connected.listen((_) => flush());
    if (_notes.isNotEmpty) unawaited(refresh());
  }

  @override
  void dispose() {
    _connection?.cancel();
    super.dispose();
  }

  /// يجلب حالات الملاحظات وردودها. يعيد false إن تعذّر جلب بعضها، ويُبقي
  /// المحفوظ منها كما هو.
  Future<bool> refresh() async {
    final results = await Future.wait([
      for (final note in _notes.toList()) refreshNote(note.token),
    ]);
    return !results.contains(false);
  }

  Future<bool> refreshNote(String token) async {
    try {
      _keepNote(await _api.note(token));
      return true;
    } on FeedbackApiException {
      return false;
    }
  }

  void markSeen(String token) {
    final index = _notes.indexWhere((note) => note.token == token);
    if (index < 0 || !_notes[index].hasUnread) return;
    final note = _notes[index];
    _notes[index] = note.copyWith(seenReplies: note.adminReplies);
    _saveNotes();
  }

  Future<SendOutcome> send({
    required String message,
    String? email,
    List<Attachment> attachments = const [],
    void Function(double fraction)? onProgress,
  }) async {
    final files = <String>[];
    for (final attachment in attachments) {
      files.add(await _attachments.keep(attachment.path, _uuid()));
    }
    return _sendNow(
      OutgoingFeedback(
        id: _uuid(),
        // يختاره التطبيق لا الخادم، فيُعرف به إن وصلت الملاحظة ثم انقطع
        // الاتصال قبل الجواب.
        token: _uuid(),
        body: message,
        isReply: false,
        createdAt: _clock(),
        email: email,
        files: files,
      ),
      onProgress,
    );
  }

  Future<SendOutcome> reply(String token, String text) => _sendNow(
        OutgoingFeedback(
          id: _uuid(),
          token: token,
          body: text,
          isReply: true,
          createdAt: _clock(),
          sameReplies: _sameReplies(
            _notes.firstWhere((note) => note.token == token),
            text,
          ),
        ),
      );

  /// يحاول إرسال ما ينتظر في الصادر، دون ما رفضه الخادم.
  Future<void> flush() async {
    for (final entry in _outbox.reversed.toList()) {
      if (entry.isRefused) continue;
      await _deliver(entry);
    }
  }

  /// يعيد إرسال رسالة من الصادر بمعرّفها.
  Future<SendOutcome> retry(String messageId) async {
    final entry = _waiting(messageId);
    if (entry == null) return SendOutcome.sent;
    entry.isRefused = false;
    return _deliver(entry);
  }

  /// يحذف رسالة لم تُرسل بعد. لا أثر له أثناء إرسالها.
  Future<void> discard(String messageId) async {
    final entry = _waiting(messageId);
    if (entry == null || _sending.contains(entry.id)) return;
    await _drop(entry);
  }

  OutgoingFeedback? _waiting(String id) =>
      _outbox.where((entry) => entry.id == id).firstOrNull;

  /// ما يرفضه الخادم فوراً لا يبقى في الصادر، بل يعود إلى يد المستخدم
  /// ليصححه.
  Future<SendOutcome> _sendNow(
    OutgoingFeedback entry, [
    void Function(double fraction)? onProgress,
  ]) async {
    _outbox.insert(0, entry);
    _saveOutbox();
    final outcome = await _deliver(entry, onProgress);
    if (outcome == SendOutcome.refused) await _drop(entry);
    return outcome;
  }

  Future<SendOutcome> _deliver(
    OutgoingFeedback entry, [
    void Function(double fraction)? onProgress,
  ]) async {
    if (!_sending.add(entry.id)) return SendOutcome.queued;
    try {
      if (!await _hasArrived(entry)) {
        await _upload(entry, onProgress);
        entry.wasAttempted = true;
        _saveOutbox();
        await _post(entry);
      }
      await _drop(entry);
      return SendOutcome.sent;
    } on FeedbackApiException catch (error) {
      if (error.canRetry) return SendOutcome.queued;
      entry.isRefused = true;
      _saveOutbox();
      return SendOutcome.refused;
    } finally {
      _sending.remove(entry.id);
    }
  }

  /// هل وصلت الرسالة في محاولة سابقة انقطعت قبل الجواب؟
  Future<bool> _hasArrived(OutgoingFeedback entry) async {
    if (!entry.wasAttempted) return false;
    try {
      final note = await _api.note(entry.token);
      if (entry.isReply &&
          _sameReplies(note, entry.body) <= entry.sameReplies) {
        return false;
      }
      _keepNote(note);
      return true;
    } on FeedbackApiException catch (error) {
      if (error.isNotFound) return false;
      rethrow;
    }
  }

  Future<void> _upload(
    OutgoingFeedback entry,
    void Function(double fraction)? onProgress,
  ) async {
    final total = entry.files.length;
    while (entry.files.isNotEmpty) {
      final name = entry.files.first;
      final done = total - entry.files.length;
      // قد يحذف النظام الملف إن ضاقت المساحة؛ فتُرسل الملاحظة دونه.
      if (await _attachments.exists(name)) {
        entry.mediaUrls.add(
          await _api.upload(
            await _attachments.pathOf(name),
            onProgress: (fraction) =>
                onProgress?.call((done + fraction) / total),
          ),
        );
      }
      entry.files.removeAt(0);
      _saveOutbox();
      await _attachments.discard([name]);
    }
  }

  Future<void> _post(OutgoingFeedback entry) async {
    if (!entry.isReply) {
      _keepNote(
        await _api.create(
          token: entry.token,
          message: entry.body,
          email: entry.email,
          mediaUrls: entry.mediaUrls,
        ),
      );
      return;
    }
    final reply = await _api.reply(entry.token, entry.body);
    final note = _notes.firstWhere((note) => note.token == entry.token);
    _keepNote(note.copyWith(replies: [...note.replies, reply]));
  }

  Future<void> _drop(OutgoingFeedback entry) async {
    _outbox.remove(entry);
    _saveOutbox();
    await _attachments.discard(entry.files);
  }

  void _keepNote(FeedbackNote note) {
    final index = _notes.indexWhere((known) => known.token == note.token);
    if (index < 0) {
      _notes.add(note);
    } else {
      _notes[index] = note.copyWith(seenReplies: _notes[index].seenReplies);
    }
    _saveNotes();
  }

  FeedbackNote _withWaitingReplies(FeedbackNote note) => note.copyWith(
        replies: [
          ...note.replies,
          for (final entry in _outbox.reversed)
            if (entry.isReply && entry.token == note.token) entry.asMessage,
        ],
      );

  static int _sameReplies(FeedbackNote note, String text) => note.replies
      .where((reply) => !reply.isFromAdmin && reply.body == text)
      .length;

  List<T> _read<T>(String key, T Function(Map<String, Object?>) parse) => [
        for (final json in _store.read<List<Object?>>(key) ?? const [])
          parse(Map.from(json! as Map)),
      ];

  void _saveNotes() {
    _store.write(_notesKey, [for (final note in _notes) note.toJson()]);
    notifyListeners();
  }

  void _saveOutbox() {
    _store.write(_outboxKey, [for (final entry in _outbox) entry.toJson()]);
    notifyListeners();
  }

  /// UUID من الإصدار الرابع؛ الخادم لا يقبل غيره.
  String _uuid() {
    final bytes = List.generate(16, (_) => _random.nextInt(256));
    bytes[6] = bytes[6] & 0x0f | 0x40;
    bytes[8] = bytes[8] & 0x3f | 0x80;
    final hex = [for (final b in bytes) b.toRadixString(16).padLeft(2, '0')];
    return [
      hex.sublist(0, 4),
      hex.sublist(4, 6),
      hex.sublist(6, 8),
      hex.sublist(8, 10),
      hex.sublist(10),
    ].map((part) => part.join()).join('-');
  }
}
