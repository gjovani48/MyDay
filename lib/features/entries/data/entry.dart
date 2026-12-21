import '../../../core/utils/dates.dart';
import '../../../core/utils/ids.dart';
import 'blocks.dart';
import 'entry_style.dart';

/// One diary page.
class Entry {
  const Entry({
    required this.id,
    required this.entryDate,
    required this.createdAt,
    required this.updatedAt,
    this.title = '',
    this.mood,
    this.templateId,
    this.style = const EntryStyle(),
    this.coverPhotoId,
    this.blocks = const [],
    this.deletedAt,
  });

  /// A blank page for [date], starting with one empty paragraph.
  factory Entry.blank({String? id, required DateTime date, required DateTime now}) => Entry(
    id: id ?? newId(),
    entryDate: dateOnly(date),
    createdAt: now,
    updatedAt: now,
    blocks: [ParagraphBlock.empty()],
  );

  final String id;

  /// The day the entry is about (no time part). Can differ from [createdAt]
  /// when writing about an earlier day.
  final DateTime entryDate;
  final String title;

  /// 1 (awful) to 5 (great), or null when not picked yet.
  final int? mood;
  final String? templateId;
  final EntryStyle style;
  final String? coverPhotoId;
  final List<Block> blocks;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Set when the entry is deleted. The row is kept for 30 days (a tombstone)
  /// so the deletion can reach other devices through sync.
  final DateTime? deletedAt;

  /// All the words on the page, for search and previews.
  String get bodyText =>
      blocks.map((b) => b.plainText.trim()).where((t) => t.isNotEmpty).join('\n');

  /// True when the user hasn't written or picked anything yet.
  bool get isEmpty =>
      title.trim().isEmpty &&
      mood == null &&
      coverPhotoId == null &&
      bodyText.isEmpty &&
      !blocks.any(
        (b) => switch (b) {
          PhotoBlock(:final hasPhoto) => hasPhoto,
          RatingBlock(:final value) => value > 0,
          ChecklistBlock(:final items) => items.any((i) => i.checked),
          HoursBlock(:final isFilled) => isFilled,
          UnknownBlock() => true,
          _ => false,
        },
      );

  /// Ids of every photo this page uses: cover, background and in the text.
  Set<String> get photoIds => {
    ?coverPhotoId,
    ?style.background.photoId,
    for (final b in blocks)
      if (b is PhotoBlock && b.hasPhoto) b.photoId,
  };

  /// The page as plain JSON, for backup files. Times are UTC.
  Map<String, dynamic> toJson() => {
    'id': id,
    'entryDate': toDayKey(entryDate),
    'title': title,
    'mood': mood,
    'templateId': templateId,
    'style': style.toJson(),
    'coverPhotoId': coverPhotoId,
    'blocks': [for (final b in blocks) b.toJson()],
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
    'deletedAt': deletedAt?.toUtc().toIso8601String(),
  };

  /// Reads [toJson]'s output. Throws if a required value is missing.
  factory Entry.fromJson(Map<String, dynamic> json) {
    DateTime time(String key) => DateTime.parse(json[key] as String).toLocal();
    return Entry(
      id: json['id'] as String,
      entryDate: fromDayKey(json['entryDate'] as String),
      title: json['title'] as String? ?? '',
      mood: (json['mood'] as num?)?.toInt(),
      templateId: json['templateId'] as String?,
      style: EntryStyle.fromJson((json['style'] as Map? ?? const {}).cast<String, dynamic>()),
      coverPhotoId: json['coverPhotoId'] as String?,
      blocks: [
        for (final b in json['blocks'] as List? ?? const [])
          Block.fromJson((b as Map).cast<String, dynamic>()),
      ],
      createdAt: time('createdAt'),
      updatedAt: time('updatedAt'),
      deletedAt: json['deletedAt'] == null ? null : time('deletedAt'),
    );
  }

  Entry copyWith({
    DateTime? entryDate,
    String? title,
    int? Function()? mood,
    String? Function()? templateId,
    EntryStyle? style,
    String? Function()? coverPhotoId,
    List<Block>? blocks,
    DateTime? updatedAt,
    DateTime? Function()? deletedAt,
  }) {
    return Entry(
      id: id,
      entryDate: entryDate != null ? dateOnly(entryDate) : this.entryDate,
      title: title ?? this.title,
      mood: mood != null ? mood() : this.mood,
      templateId: templateId != null ? templateId() : this.templateId,
      style: style ?? this.style,
      coverPhotoId: coverPhotoId != null ? coverPhotoId() : this.coverPhotoId,
      blocks: blocks ?? this.blocks,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt != null ? deletedAt() : this.deletedAt,
    );
  }
}
