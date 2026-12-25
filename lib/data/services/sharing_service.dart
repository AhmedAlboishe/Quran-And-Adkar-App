import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

class SharingService {
  Future<void> copy(String text) =>
      Clipboard.setData(ClipboardData(text: text));

  /// [origin] موضع الزر، ويحتاجه iPad لإظهار نافذة المشاركة.
  Future<void> share(String text, {Rect? origin}) => SharePlus.instance
      .share(ShareParams(text: text, sharePositionOrigin: origin));
}
