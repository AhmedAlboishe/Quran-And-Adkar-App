import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:get/get.dart';

import '../../../../data/repositories/feedback_repository.dart';
import '../../../../data/services/attachment_service.dart';
import '../../../../domain/models/feedback.dart';

/// قائمة الملاحظات، ومسودة الملاحظة الجديدة. تبقى المسودة إن أُغلقت ورقتها
/// قبل الإرسال.
class FeedbackViewModel extends GetxController {
  FeedbackViewModel({
    required FeedbackRepository repository,
    required AttachmentService attachments,
  })  : _repository = repository,
        _attachments = attachments;

  /// حدود الخادم.
  static const maxLength = 8000;
  static const maxAttachments = 5;
  static const _maxImageBytes = 10 * 1024 * 1024;
  static const _maxVideoBytes = 50 * 1024 * 1024;
  static const _extensions = {
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'mp4',
    'webm',
    'mov',
  };
  static final _email =
      RegExp(r'^[\w%+-]+(\.[\w%+-]+)*@([a-zA-Z\d-]+\.)+[a-zA-Z]{2,}$');

  final FeedbackRepository _repository;
  final AttachmentService _attachments;

  final attachments = <Attachment>[];
  String message = '';
  String email = '';

  bool _isSending = false;
  double? _uploadFraction;
  bool _isOutdated = false;

  List<FeedbackNote> get notes => _repository.notes;
  bool get isSending => _isSending;

  /// ما رُفع من المرفقات، أو null إن لم يبدأ رفع.
  double? get uploadFraction => _uploadFraction;

  /// تعذّر جلب آخر الردود، والمعروض ما حُفظ قبلها.
  bool get isOutdated => _isOutdated;

  bool get canAttach => !_isSending && attachments.length < maxAttachments;

  @override
  void onInit() {
    super.onInit();
    _repository.addListener(update);
    unawaited(refreshNotes());
  }

  @override
  void onClose() {
    _repository.removeListener(update);
    super.onClose();
  }

  Future<void> refreshNotes() async {
    await _repository.flush();
    _isOutdated = !await _repository.refresh();
    _changed();
  }

  static String? validateMessage(String? value) =>
      (value ?? '').trim().isEmpty ? 'اكتب ملاحظتك أولاً' : null;

  static String? validateEmail(String? value) {
    final text = (value ?? '').trim();
    return text.isEmpty || _email.hasMatch(text)
        ? null
        : 'تحقق من كتابة البريد';
  }

  /// يعيد سبب التعذّر إن لم يُضف بعض المختار.
  Future<String?> addImages() => _add(_attachments.pickImages);

  Future<String?> addVideo() => _add(
        () async => [
          if (await _attachments.pickVideo() case final video?) video,
        ],
      );

  Future<String?> _add(Future<List<Attachment>> Function() pick) async {
    final List<Attachment> picked;
    try {
      picked = await pick();
    } on PlatformException {
      return 'تعذّر فتح الصور. تحقق من إذن الوصول إليها';
    }
    String? problem;
    for (final attachment in picked) {
      if (attachments.length == maxAttachments) {
        problem = 'أقصى عدد للمرفقات ٥';
        break;
      }
      if (await _problemWith(attachment) case final found?) {
        problem = found;
      } else {
        attachments.add(attachment);
      }
    }
    _changed();
    return problem;
  }

  Future<String?> _problemWith(Attachment attachment) async {
    final extension = attachment.path.split('.').last.toLowerCase();
    if (!_extensions.contains(extension)) return 'نوع الملف غير مدعوم';
    final size = await _attachments.sizeOf(attachment.path);
    if (attachment.isVideo) {
      return size > _maxVideoBytes ? 'أقصى حجم للفيديو ٥٠ ميغابايت' : null;
    }
    return size > _maxImageBytes ? 'أقصى حجم للصورة ١٠ ميغابايت' : null;
  }

  void removeAttachment(Attachment attachment) {
    attachments.remove(attachment);
    _changed();
  }

  /// يرسل المسودة، ويمسحها ما لم يرفضها الخادم.
  Future<SendOutcome> send() async {
    _isSending = true;
    _changed();
    final contact = email.trim();
    try {
      final outcome = await _repository.send(
        message: message.trim(),
        email: contact.isEmpty ? null : contact,
        attachments: attachments.toList(),
        onProgress: (fraction) {
          _uploadFraction = fraction;
          _changed();
        },
      );
      if (outcome != SendOutcome.refused) {
        message = email = '';
        attachments.clear();
      }
      return outcome;
    } finally {
      _isSending = false;
      _uploadFraction = null;
      _changed();
    }
  }

  /// قد تُغلق الصفحة قبل انتهاء الإرسال.
  void _changed() {
    if (!isClosed) update();
  }
}
