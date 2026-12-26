import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quran/data/repositories/feedback_repository.dart';
import 'package:quran/data/services/feedback_api.dart';
import 'package:quran/domain/models/feedback.dart';
import 'package:quran/ui/features/feedback/view_models/feedback_view_model.dart';

import '../support/fakes.dart';

const _offline = FeedbackApiException(null);
const _photo = Attachment(path: 'a.jpg', isVideo: false);

void main() {
  late FakeStore store;
  late FakeFeedbackApi api;
  late FakeAttachments attachments;
  late FeedbackRepository repository;

  FeedbackRepository open() => FeedbackRepository(
        store: store,
        api: api,
        attachments: attachments,
        clock: thursdayMorning,
      );

  /// كأن التطبيق أُغلق وفُتح: لا يبقى إلا ما يحفظه التخزين نصاً.
  FeedbackRepository reopen() {
    store.values
        .updateAll((_, value) => jsonDecode(jsonEncode(value)) as Object);
    return repository = open();
  }

  setUp(() {
    store = FakeStore();
    api = FakeFeedbackApi();
    attachments = FakeAttachments();
    repository = open();
  });

  test('ترفع المرفقات ثم ترسل الملاحظة وتحفظها', () async {
    final progress = <double>[];
    final outcome = await repository.send(
      message: 'أقترح وضع القراءة',
      email: 'reader@example.com',
      attachments: const [_photo, Attachment(path: 'b.mp4', isVideo: true)],
      onProgress: progress.add,
    );
    expect(outcome, SendOutcome.sent);
    expect(progress, [.5, 1]);
    expect(api.emails, ['reader@example.com']);
    expect(attachments.kept, isEmpty);

    final note = reopen().notes.single;
    expect(note.message.body, 'أقترح وضع القراءة');
    expect(note.message.mediaUrls, hasLength(2));
    expect(note.delivery, Delivery.sent);
  });

  test('دون اتصال تنتظر، ثم تُرسل عند عودته ولو أُغلق التطبيق', () async {
    api.failure = _offline;
    expect(
      await repository.send(message: 'ملاحظة', attachments: const [_photo]),
      SendOutcome.queued,
    );
    expect(repository.notes.single.delivery, Delivery.waiting);
    expect(repository.notes.single.attachmentCount, 1);

    reopen();
    final connected = StreamController<void>();
    repository.start(connected.stream);
    api.failure = null;
    connected.add(null);
    await pumpEventQueue();
    expect(repository.notes.single.delivery, Delivery.sent);
    expect(api.uploads, ['kept-a.jpg']);
    expect(attachments.kept, isEmpty);
    await connected.close();
  });

  test('إن ضاع الجواب بعد الوصول لا تُرسل مرتين', () async {
    api.losesAnswer = true;
    expect(await repository.send(message: 'ملاحظة'), SendOutcome.queued);
    api.losesAnswer = false;
    await reopen().flush();
    expect(api.posts, 1);
    expect(repository.notes.single.delivery, Delivery.sent);

    final token = repository.notes.single.token;
    await repository.reply(token, 'شكراً');
    api.losesAnswer = true;
    await repository.reply(token, 'شكراً');
    api.losesAnswer = false;
    await reopen().flush();
    expect(api.posts, 3);
    expect(repository.noteOf(token)!.replies, hasLength(2));
  });

  test('ما يرفضه الخادم يعود إلى المستخدم ولا يبقى في الصادر', () async {
    api.failure = const FeedbackApiException(400);
    expect(
      await repository.send(message: 'ملاحظة', attachments: const [_photo]),
      SendOutcome.refused,
    );
    expect(repository.notes, isEmpty);
    expect(attachments.kept, isEmpty);
  });

  test('ما يُرفض بعد الانتظار يبقى حتى يعيده المستخدم أو يحذفه', () async {
    api.failure = _offline;
    await repository.send(message: 'ملاحظة');
    api.failure = const FeedbackApiException(400);
    await repository.flush();
    final refused = repository.notes.single;
    expect(refused.delivery, Delivery.refused);

    api.failure = null;
    await repository.flush();
    expect(api.posts, 0);
    expect(await repository.retry(refused.message.id), SendOutcome.sent);

    api.failure = _offline;
    await repository.send(message: 'أخرى');
    final waiting = repository.notes
        .firstWhere((note) => note.delivery == Delivery.waiting);
    await repository.discard(waiting.message.id);
    expect(repository.notes, hasLength(1));
  });

  test('الرد الجديد يُنبَّه إليه مرة واحدة', () async {
    await repository.send(message: 'ملاحظة');
    final token = repository.notes.single.token;
    expect(repository.hasUnread, isFalse);

    api.adminReplies(token, 'وصلت، شكراً لك');
    expect(await repository.refresh(), isTrue);
    expect(repository.hasUnread, isTrue);

    repository.markSeen(token);
    expect(repository.hasUnread, isFalse);
    expect(reopen().hasUnread, isFalse);

    api.failure = _offline;
    expect(await repository.refresh(), isFalse);
    expect(repository.noteOf(token)!.replies, hasLength(1));
  });

  test('المسودة: حدود المرفقات والبريد', () async {
    final model = FeedbackViewModel(
      repository: repository,
      attachments: attachments,
    );
    attachments.images = List.filled(7, _photo);
    expect(await model.addImages(), contains('٥'));
    expect(model.attachments, hasLength(5));

    model.attachments.clear();
    attachments.images = const [Attachment(path: 'a.tiff', isVideo: false)];
    expect(await model.addImages(), 'نوع الملف غير مدعوم');
    attachments.video = const Attachment(path: 'b.mov', isVideo: true);
    attachments.size = 51 * 1024 * 1024;
    expect(await model.addVideo(), contains('٥٠'));
    expect(model.attachments, isEmpty);

    expect(FeedbackViewModel.validateEmail(''), isNull);
    expect(FeedbackViewModel.validateEmail('a.b@site.com'), isNull);
    expect(FeedbackViewModel.validateEmail('a@site'), isNotNull);
    expect(FeedbackViewModel.validateMessage('  '), isNotNull);

    model
      ..message = 'نص'
      ..email = ' a@site.com ';
    expect(await model.send(), SendOutcome.sent);
    expect(api.emails, ['a@site.com']);
    expect(model.message, isEmpty);
  });

  test('وقت الخادم بتوقيت غرينتش وإن لم يصرّح به', () {
    final expected = DateTime.utc(2026, 12, 25, 8).toLocal();
    expect(parseServerTime('2026-12-25 08:00:00'), expected);
    expect(parseServerTime('2026-12-25T08:00:00.000Z'), expected);
    expect(parseServerTime('2026-12-25T11:00:00+03:00'), expected);
  });

  group('طلبات الخادم', () {
    late _Adapter adapter;
    late FeedbackApi client;

    setUp(() {
      adapter = _Adapter();
      client = FeedbackApi(
        Dio(BaseOptions(baseUrl: 'https://server.test/api'))
          ..httpClientAdapter = adapter,
      );
    });

    test('الإرسال باسم تدبّر وبالرمز الذي اختاره التطبيق', () async {
      adapter.answer = {
        'data': {
          'id': '1',
          'token': 't',
          'message': 'نص',
          'status': 'in_progress',
          'created_at': '2026-12-25 08:00:00',
          'media_urls': <String>[],
        },
        'token': 't',
      };
      final note = await client.create(token: 't', message: 'نص');
      expect(note.status, FeedbackStatus.inProgress);
      expect(adapter.request!.method, 'POST');
      expect(adapter.request!.uri.path, '/api/feedback');
      final sent = adapter.request!.data as Map;
      expect(sent, containsPair('app_source', 'Tadabbur'));
      expect(sent, containsPair('token', 't'));
      expect(sent, isNot(contains('contact_email')));
    });

    test('العطل العارض يُعاد، والرفض لا يُعاد', () async {
      Future<bool> canRetry(int status, Object answer) async {
        adapter
          ..status = status
          ..answer = answer;
        try {
          await client.note('t');
        } on FeedbackApiException catch (error) {
          return error.canRetry;
        }
        return fail('لم يُرمَ خطأ');
      }

      expect(await canRetry(503, {'error': 'x'}), isTrue);
      expect(await canRetry(429, {'error': 'x'}), isTrue);
      expect(await canRetry(400, {'error': 'x'}), isFalse);
      // صفحة دخول شبكة عامة بدل جواب الخادم.
      expect(await canRetry(200, 'login'), isTrue);
    });
  });
}

class _Adapter implements HttpClientAdapter {
  RequestOptions? request;
  Object answer = const <String, Object?>{};
  int status = 200;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(answer),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
