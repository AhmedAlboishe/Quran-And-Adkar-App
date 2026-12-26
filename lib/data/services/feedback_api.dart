import 'dart:io';

import 'package:dio/dio.dart';

import '../../domain/models/feedback.dart';
import '../../utils/app_info.dart';

/// تعذّر تنفيذ الطلب. مع [canRetry] يكون السبب عارضاً: انقطاعاً أو عطلاً
/// في الخادم.
class FeedbackApiException implements Exception {
  const FeedbackApiException(this.statusCode);

  final int? statusCode;

  bool get isNotFound => statusCode == 404;
  bool get canRetry => switch (statusCode) {
        null || 408 || 429 => true,
        final code => code >= 500,
      };

  @override
  String toString() => 'FeedbackApiException($statusCode)';
}

/// خادم الملاحظات المشترك بين تطبيقات مكتبة الحكمة.
class FeedbackApi {
  FeedbackApi([Dio? dio])
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: _baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 30),
              ),
            );

  static const _baseUrl = 'https://vexaltech.dev/api/feedback';

  /// الاسم الذي تظهر به ملاحظات تدبّر في لوحة التحكم.
  static const appSource = 'Tadabbur';

  final Dio _dio;

  Future<FeedbackNote> create({
    required String token,
    required String message,
    String? email,
    List<String> mediaUrls = const [],
  }) async {
    final body = await _request(
      () => _dio.post(
        '/feedback',
        data: {
          'token': token,
          'message': message,
          'app_source': appSource,
          if (email != null) 'contact_email': email,
          if (mediaUrls.isNotEmpty) 'media_urls': mediaUrls,
          'user_meta': {
            'platform': Platform.operatingSystem,
            'os_name': Platform.operatingSystem,
            'os_version': Platform.operatingSystemVersion,
            'app_version': appVersion,
            'language': 'ar',
          },
        },
      ),
    );
    return _parse(() => FeedbackNote.fromJson({'feedback': body['data']}));
  }

  Future<FeedbackNote> note(String token) async {
    final body = await _request(() => _dio.get('/feedback/$token'));
    return _parse(() => FeedbackNote.fromJson(body));
  }

  Future<FeedbackMessage> reply(String token, String text) async {
    final body = await _request(
      () => _dio.post('/feedback/$token/reply', data: {'body': text}),
    );
    return _parse(
      () => FeedbackMessage.fromJson(Map.from(body['data']! as Map)),
    );
  }

  /// يرفع الملف ويعيد رابطه.
  Future<String> upload(
    String path, {
    void Function(double fraction)? onProgress,
  }) async {
    final file = await MultipartFile.fromFile(path);
    final body = await _request(
      () => _dio.post(
        '/upload',
        data: FormData.fromMap({'file': file}),
        onSendProgress: (sent, total) {
          if (total > 0) onProgress?.call(sent / total);
        },
      ),
    );
    return _parse(() => body['url']! as String);
  }

  Future<Map<String, Object?>> _request(
    Future<Response<Object?>> Function() send,
  ) async {
    final Object? body;
    try {
      final response = await send();
      body = response.data;
    } on DioException catch (error) {
      throw FeedbackApiException(error.response?.statusCode);
    }
    return _parse(() => Map.from(body! as Map));
  }

  /// استجابة لا تُفهم ليست من خادمنا، كصفحة دخول شبكة عامة؛ فتُعاد لاحقاً.
  static T _parse<T>(T Function() read) {
    try {
      return read();
    } on TypeError {
      throw const FeedbackApiException(null);
    }
  }
}
