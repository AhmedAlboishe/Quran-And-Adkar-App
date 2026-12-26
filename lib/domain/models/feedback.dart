/// حالة الملاحظة كما يضبطها المشرف.
enum FeedbackStatus {
  planned('planned', 'مُخطّط'),
  inProgress('in_progress', 'قيد التنفيذ'),
  complete('complete', 'مكتمل');

  const FeedbackStatus(this.code, this.label);

  final String code;
  final String label;

  static FeedbackStatus parse(Object? code) => values.firstWhere(
        (status) => status.code == code,
        orElse: () => planned,
      );
}

/// موضع الرسالة من الإرسال.
enum Delivery {
  sent,

  /// تنتظر عودة الاتصال، وتُرسل من تلقاء نفسها.
  waiting,

  /// رفضها الخادم، ولا تُعاد إلا بطلب المستخدم.
  refused,
}

enum SendOutcome { sent, queued, refused }

/// رسالة في محادثة، من المستخدم أو من المشرف.
class FeedbackMessage {
  const FeedbackMessage({
    required this.id,
    required this.body,
    required this.isFromAdmin,
    required this.sentAt,
    this.mediaUrls = const [],
    this.delivery = Delivery.sent,
  });

  factory FeedbackMessage.fromJson(Map<String, Object?> json) =>
      FeedbackMessage(
        id: '${json['id'] ?? ''}',
        body: '${json['body'] ?? ''}',
        isFromAdmin: json['author_role'] == 'admin',
        sentAt: parseServerTime(json['created_at']),
        mediaUrls: _urls(json['media_urls']),
      );

  final String id;
  final String body;
  final bool isFromAdmin;
  final DateTime sentAt;
  final List<String> mediaUrls;
  final Delivery delivery;

  Map<String, Object?> toJson() => {
        'id': id,
        'body': body,
        'author_role': isFromAdmin ? 'admin' : 'user',
        'created_at': sentAt.toUtc().toIso8601String(),
        'media_urls': mediaUrls,
      };
}

/// ملاحظة أرسلها المستخدم وما تلاها من ردود.
class FeedbackNote {
  const FeedbackNote({
    required this.token,
    required this.message,
    required this.status,
    this.replies = const [],
    this.seenReplies = 0,
    this.attachmentCount = 0,
  });

  /// [json] بصيغة استجابة الخادم: الملاحظة في `feedback` والردود في `replies`.
  factory FeedbackNote.fromJson(Map<String, Object?> json) {
    final note = json['feedback']! as Map;
    return FeedbackNote(
      token: '${note['token']}',
      message: FeedbackMessage(
        id: '${note['id'] ?? ''}',
        body: '${note['message'] ?? ''}',
        isFromAdmin: false,
        sentAt: parseServerTime(note['created_at']),
        mediaUrls: _urls(note['media_urls']),
      ),
      status: FeedbackStatus.parse(note['status']),
      replies: [
        for (final reply in json['replies'] as List? ?? const [])
          FeedbackMessage.fromJson(Map.from(reply as Map)),
      ],
      seenReplies: json['seen'] as int? ?? 0,
    );
  }

  /// سرّ يُقرأ به خيط الملاحظة ويُردّ عليه.
  final String token;
  final FeedbackMessage message;
  final FeedbackStatus status;
  final List<FeedbackMessage> replies;

  /// ما اطّلع عليه المستخدم من ردود المشرف.
  final int seenReplies;

  /// مرفقات لم تُرفع بعد.
  final int attachmentCount;

  int get adminReplies => replies.where((reply) => reply.isFromAdmin).length;
  bool get hasUnread => adminReplies > seenReplies;
  Delivery get delivery => message.delivery;

  FeedbackNote copyWith({List<FeedbackMessage>? replies, int? seenReplies}) =>
      FeedbackNote(
        token: token,
        message: message,
        status: status,
        replies: replies ?? this.replies,
        seenReplies: seenReplies ?? this.seenReplies,
        attachmentCount: attachmentCount,
      );

  Map<String, Object?> toJson() => {
        'feedback': {
          'id': message.id,
          'token': token,
          'message': message.body,
          'status': status.code,
          'created_at': message.sentAt.toUtc().toIso8601String(),
          'media_urls': message.mediaUrls,
        },
        'replies': [for (final reply in replies) reply.toJson()],
        'seen': seenReplies,
      };
}

/// ملف اختاره المستخدم ليُرفق بالملاحظة.
class Attachment {
  const Attachment({required this.path, required this.isVideo});

  final String path;
  final bool isVideo;
}

/// رسالة في صندوق الصادر: ملاحظة جديدة، أو رد على [token].
class OutgoingFeedback {
  OutgoingFeedback({
    required this.id,
    required this.token,
    required this.body,
    required this.isReply,
    required this.createdAt,
    this.email,
    List<String>? files,
    List<String>? mediaUrls,
    this.sameReplies = 0,
    this.wasAttempted = false,
    this.isRefused = false,
  })  : files = files ?? [],
        mediaUrls = mediaUrls ?? [];

  factory OutgoingFeedback.fromJson(Map<String, Object?> json) =>
      OutgoingFeedback(
        id: json['id']! as String,
        token: json['token']! as String,
        body: json['body']! as String,
        isReply: json['is_reply']! as bool,
        createdAt: DateTime.parse(json['created_at']! as String),
        email: json['email'] as String?,
        files: _urls(json['files']),
        mediaUrls: _urls(json['media_urls']),
        sameReplies: json['same_replies'] as int? ?? 0,
        wasAttempted: json['attempted'] as bool? ?? false,
        isRefused: json['refused'] as bool? ?? false,
      );

  final String id;
  final String token;
  final String body;
  final bool isReply;
  final DateTime createdAt;
  final String? email;

  /// أسماء النسخ المحفوظة للمرفقات التي لم تُرفع بعد.
  final List<String> files;
  final List<String> mediaUrls;

  /// ردود المستخدم المطابقة لهذا الرد قبل إرساله، وبها يُعرف أنه وصل.
  final int sameReplies;

  /// أُرسلت من قبل ولم يُعرف أوصلت أم لا.
  bool wasAttempted;
  bool isRefused;

  FeedbackMessage get asMessage => FeedbackMessage(
        id: id,
        body: body,
        isFromAdmin: false,
        sentAt: createdAt,
        delivery: isRefused ? Delivery.refused : Delivery.waiting,
      );

  FeedbackNote get asNote => FeedbackNote(
        token: token,
        message: asMessage,
        status: FeedbackStatus.planned,
        attachmentCount: files.length + mediaUrls.length,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'token': token,
        'body': body,
        'is_reply': isReply,
        'created_at': createdAt.toIso8601String(),
        if (email != null) 'email': email,
        'files': files,
        'media_urls': mediaUrls,
        'same_replies': sameReplies,
        'attempted': wasAttempted,
        'refused': isRefused,
      };
}

/// الخادم يكتب الوقت بتوقيت غرينتش دون أن يصرّح به: «2026-12-25 08:00:00».
DateTime parseServerTime(Object? value) {
  final text = '${value ?? ''}'.trim();
  final hasZone = RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(text);
  return (DateTime.tryParse(hasZone ? text : '${text}Z') ??
          DateTime.fromMillisecondsSinceEpoch(0))
      .toLocal();
}

List<String> _urls(Object? raw) =>
    raw is List ? [for (final url in raw) '$url'] : [];
