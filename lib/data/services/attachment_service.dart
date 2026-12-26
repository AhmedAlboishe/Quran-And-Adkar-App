import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/feedback.dart';
import '../../utils/media_privacy.dart';

/// يختار المرفقات من الجهاز، ويحفظ نسخها إلى أن تُرفع.
class AttachmentService {
  AttachmentService([ImagePicker? picker]) : _picker = picker ?? ImagePicker();

  /// أوسع من أي شاشة هاتف، ولا يُثقل الرفع.
  static const _maxImageSide = 2400.0;

  final ImagePicker _picker;

  Future<List<Attachment>> pickImages() async => [
        for (final file in await _picker.pickMultiImage(
          maxWidth: _maxImageSide,
          maxHeight: _maxImageSide,
          imageQuality: 88,
          requestFullMetadata: false,
        ))
          Attachment(path: file.path, isVideo: false),
      ];

  Future<Attachment?> pickVideo() async {
    final file = await _picker.pickVideo(source: ImageSource.gallery);
    return file == null ? null : Attachment(path: file.path, isVideo: true);
  }

  Future<int> sizeOf(String path) => File(path).length();

  /// ينسخ الملف إلى مجلد دائم دون مكان تصويره، ويعيد اسمه. الاسم لا المسار، لأن iOS يغيّر
  /// مسار التطبيق مع كل تحديث.
  Future<String> keep(String path, String name) async {
    final kept = '$name${p.extension(path).toLowerCase()}';
    await removePrivateMetadata(await File(path).copy(await pathOf(kept)));
    return kept;
  }

  Future<String> pathOf(String name) async =>
      p.join((await _folder()).path, name);

  Future<bool> exists(String name) async => File(await pathOf(name)).exists();

  Future<void> discard(Iterable<String> names) async {
    for (final name in names) {
      final file = File(await pathOf(name));
      if (await file.exists()) await file.delete();
    }
  }

  Future<Directory> _folder() async {
    final support = await getApplicationSupportDirectory();
    return Directory(p.join(support.path, 'feedback_attachments'))
        .create(recursive: true);
  }
}
