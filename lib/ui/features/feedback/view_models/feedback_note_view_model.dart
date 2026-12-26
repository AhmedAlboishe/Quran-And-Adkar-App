import 'dart:async';

import 'package:get/get.dart';

import '../../../../data/repositories/feedback_repository.dart';
import '../../../../domain/models/feedback.dart';

/// محادثة ملاحظة واحدة.
class FeedbackNoteViewModel extends GetxController {
  FeedbackNoteViewModel({
    required FeedbackRepository repository,
    required this.token,
  }) : _repository = repository;

  final FeedbackRepository _repository;
  final String token;

  bool _isSending = false;

  /// null بعد حذفها من الصادر.
  FeedbackNote? get note => _repository.noteOf(token);

  bool get isSending => _isSending;

  /// الرسالة الأولى ثم الردود بترتيبها.
  List<FeedbackMessage> get messages =>
      note == null ? const [] : [note!.message, ...note!.replies];

  @override
  void onInit() {
    super.onInit();
    _repository.addListener(_changed);
    if (note?.delivery == Delivery.sent) unawaited(refreshNote());
  }

  @override
  void onReady() {
    super.onReady();
    _repository.markSeen(token);
  }

  @override
  void onClose() {
    _repository.removeListener(_changed);
    super.onClose();
  }

  Future<void> refreshNote() async {
    await _repository.refreshNote(token);
    if (!isClosed) _repository.markSeen(token);
  }

  Future<SendOutcome> reply(String text) =>
      _send(() => _repository.reply(token, text.trim()));

  Future<SendOutcome> retry(FeedbackMessage message) =>
      _send(() => _repository.retry(message.id));

  Future<void> discard(FeedbackMessage message) =>
      _repository.discard(message.id);

  Future<SendOutcome> _send(Future<SendOutcome> Function() action) async {
    _isSending = true;
    _changed();
    try {
      return await action();
    } finally {
      _isSending = false;
      _changed();
    }
  }

  void _changed() {
    if (!isClosed) update();
  }
}
