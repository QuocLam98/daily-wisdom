/// Mô hình nội dung theo schema CD-01–CD-20 (06_Master_Business_Rules.md).
class Quote {
  final String id; // CD-01
  final String text; // CD-02 nguyên văn
  final String widgetExcerpt; // CD-03 trích widget đã duyệt
  final String author; // CD-04
  final String topic; // CD-05 một chủ đề chính
  final List<String> tags; // CD-06
  final String source; // CD-07
  final String sourceLocator; // CD-08 tập/trang/ấn bản hoặc định danh
  final String? date; // CD-09
  final String? context; // CD-10 bối cảnh (tách nguyên văn)
  final String? explanation; // CD-11 giải thích đã duyệt (tách nguyên văn)
  final String? link; // CD-12
  final String? event; // CD-13
  final String reviewStatus; // CD-14: approved | placeholder | ...
  final List<String> reviewers; // CD-15 (>= 2 người, DEC-PS-010)
  final String? reviewDate; // CD-16
  final int version; // CD-17
  final String usageRights; // CD-18
  final String? lockExcerpt; // CD-19 (có điều kiện)
  final String? inlineExcerpt; // CD-20 (có điều kiện)
  final int order; // thứ tự trong lịch chung

  const Quote({
    required this.id,
    required this.text,
    required this.widgetExcerpt,
    required this.author,
    required this.topic,
    required this.tags,
    required this.source,
    required this.sourceLocator,
    this.date,
    this.context,
    this.explanation,
    this.link,
    this.event,
    required this.reviewStatus,
    required this.reviewers,
    this.reviewDate,
    required this.version,
    required this.usageRights,
    this.lockExcerpt,
    this.inlineExcerpt,
    required this.order,
  });

  bool get isPlaceholder => reviewStatus == 'placeholder';

  factory Quote.fromJson(Map<String, dynamic> j) => Quote(
        id: j['id'] as String,
        text: j['text'] as String,
        widgetExcerpt: (j['widgetExcerpt'] as String?) ?? j['text'] as String,
        author: j['author'] as String,
        topic: j['topic'] as String,
        tags: List<String>.from(j['tags'] as List? ?? const []),
        source: j['source'] as String,
        sourceLocator: (j['sourceLocator'] as String?) ?? '',
        date: j['date'] as String?,
        context: j['context'] as String?,
        explanation: j['explanation'] as String?,
        link: j['link'] as String?,
        event: j['event'] as String?,
        reviewStatus: j['reviewStatus'] as String,
        reviewers: List<String>.from(j['reviewers'] as List? ?? const []),
        reviewDate: j['reviewDate'] as String?,
        version: (j['version'] as num?)?.toInt() ?? 1,
        usageRights: (j['usageRights'] as String?) ?? '',
        lockExcerpt: j['lockExcerpt'] as String?,
        inlineExcerpt: j['inlineExcerpt'] as String?,
        order: (j['order'] as num).toInt(),
      );
}

/// Ngày kỷ niệm: thay nội dung, không tăng tần suất (DEC-NTF-011, DEC-HSW-007).
class SpecialDay {
  final String monthDay; // "MM-dd"
  final String quoteId;
  final String? label;

  const SpecialDay({required this.monthDay, required this.quoteId, this.label});

  factory SpecialDay.fromJson(Map<String, dynamic> j) => SpecialDay(
        monthDay: j['monthDay'] as String,
        quoteId: j['quoteId'] as String,
        label: j['label'] as String?,
      );
}

class Topic {
  final String id;
  final String name;
  const Topic(this.id, this.name);

  factory Topic.fromJson(Map<String, dynamic> j) => Topic(j['id'] as String, j['name'] as String);
}

/// Gói nội dung đầy đủ (DEC-DS-004). App/Content/Schema version độc lập (DEC-DS-010).
class ContentPack {
  static const supportedSchema = 1;

  final int schemaVersion;
  final String contentVersion;
  final int sequence; // tăng dần, chống hạ cấp gói (downgrade)
  final String publishedAt;
  final List<Topic> topics;
  final List<Quote> quotes;
  final List<SpecialDay> specialDays;
  final Set<String> revoked; // DS-11: danh sách thu hồi
  final Map<String, String> replacements; // id thu hồi -> id thay thế
  final int sizeBytes;

  ContentPack({
    required this.schemaVersion,
    required this.contentVersion,
    required this.sequence,
    required this.publishedAt,
    required this.topics,
    required this.quotes,
    required this.specialDays,
    required this.revoked,
    required this.replacements,
    required this.sizeBytes,
  });

  late final Map<String, Quote> _byId = {for (final q in quotes) q.id: q};

  /// Các câu được phép hiển thị: không bị thu hồi.
  late final List<Quote> active =
      quotes.where((q) => !revoked.contains(q.id)).toList()..sort((a, b) => a.order.compareTo(b.order));

  Quote? byId(String id) => revoked.contains(id) ? null : _byId[id];

  bool isRevoked(String id) => revoked.contains(id);

  String topicName(String id) => topics.firstWhere((t) => t.id == id, orElse: () => Topic(id, id)).name;

  factory ContentPack.fromJson(Map<String, dynamic> j, {required int sizeBytes}) {
    final schema = (j['schemaVersion'] as num).toInt();
    if (schema > supportedSchema) {
      throw FormatException('Schema $schema chưa được hỗ trợ bởi phiên bản app này');
    }
    final pack = ContentPack(
      schemaVersion: schema,
      contentVersion: j['contentVersion'] as String,
      sequence: (j['sequence'] as num).toInt(),
      publishedAt: (j['publishedAt'] as String?) ?? '',
      topics: (j['topics'] as List).map((e) => Topic.fromJson(e as Map<String, dynamic>)).toList(),
      quotes: (j['quotes'] as List).map((e) => Quote.fromJson(e as Map<String, dynamic>)).toList(),
      specialDays:
          (j['specialDays'] as List? ?? const []).map((e) => SpecialDay.fromJson(e as Map<String, dynamic>)).toList(),
      revoked: Set<String>.from(j['revoked'] as List? ?? const []),
      replacements: Map<String, String>.from(j['replacements'] as Map? ?? const {}),
      sizeBytes: sizeBytes,
    );
    pack.validate();
    return pack;
  }

  /// Kiểm tra tối thiểu để không cài gói hỏng.
  void validate() {
    if (active.isEmpty) throw const FormatException('Gói nội dung không có lời dạy hợp lệ');
    final ids = <String>{};
    for (final q in quotes) {
      if (!ids.add(q.id)) throw FormatException('Trùng ID ${q.id}');
      if (q.text.trim().isEmpty || q.source.trim().isEmpty) {
        throw FormatException('Thiếu nguyên văn hoặc nguồn: ${q.id}');
      }
    }
  }
}
