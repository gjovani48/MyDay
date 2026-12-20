import '../../../core/utils/ids.dart';

/// One piece of a page. A page is an ordered list of blocks, saved as JSON.
///
/// Each block has a stable [id] so the editor can keep focus and text cursors
/// in place while blocks are added, removed or moved.
sealed class Block {
  const Block({required this.id});

  final String id;

  String get type;

  /// The words in this block, for search and previews.
  String get plainText;

  Map<String, dynamic> toJson();

  /// Reads a block from JSON. Unknown types (from a newer app version) are
  /// kept as [UnknownBlock] so their data survives a round trip.
  static Block fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String? ?? newId();
    return switch (json['type']) {
      'paragraph' => ParagraphBlock(id: id, text: json['text'] as String? ?? ''),
      'heading' => HeadingBlock(id: id, text: json['text'] as String? ?? ''),
      'checklist' => ChecklistBlock(
        id: id,
        items: [
          for (final item in (json['items'] as List? ?? const []))
            ChecklistItem.fromJson((item as Map).cast<String, dynamic>()),
        ],
      ),
      'photo' => PhotoBlock(
        id: id,
        photoId: json['photoId'] as String? ?? '',
        caption: json['caption'] as String? ?? '',
        halfWidth: json['halfWidth'] as bool? ?? false,
      ),
      'prompt' => PromptBlock(
        id: id,
        prompt: json['prompt'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
      ),
      'rating' => RatingBlock(
        id: id,
        label: json['label'] as String? ?? '',
        value: json['value'] as int? ?? 0,
      ),
      'divider' => DividerBlock(id: id),
      _ => UnknownBlock(id: id, json: json),
    };
  }
}

final class ParagraphBlock extends Block {
  const ParagraphBlock({required super.id, this.text = ''});

  ParagraphBlock.empty() : this(id: newId());

  final String text;

  @override
  String get type => 'paragraph';

  @override
  String get plainText => text;

  ParagraphBlock copyWith({String? text}) => ParagraphBlock(id: id, text: text ?? this.text);

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id, 'text': text};
}

final class HeadingBlock extends Block {
  const HeadingBlock({required super.id, this.text = ''});

  HeadingBlock.empty() : this(id: newId());

  final String text;

  @override
  String get type => 'heading';

  @override
  String get plainText => text;

  HeadingBlock copyWith({String? text}) => HeadingBlock(id: id, text: text ?? this.text);

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id, 'text': text};
}

final class ChecklistItem {
  const ChecklistItem({required this.id, this.text = '', this.checked = false});

  ChecklistItem.empty() : this(id: newId());

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
    id: json['id'] as String? ?? newId(),
    text: json['text'] as String? ?? '',
    checked: json['checked'] as bool? ?? false,
  );

  final String id;
  final String text;
  final bool checked;

  ChecklistItem copyWith({String? text, bool? checked}) =>
      ChecklistItem(id: id, text: text ?? this.text, checked: checked ?? this.checked);

  Map<String, dynamic> toJson() => {'id': id, 'text': text, 'checked': checked};
}

final class ChecklistBlock extends Block {
  const ChecklistBlock({required super.id, this.items = const []});

  ChecklistBlock.empty() : this(id: newId(), items: [ChecklistItem.empty()]);

  final List<ChecklistItem> items;

  @override
  String get type => 'checklist';

  @override
  String get plainText => items.map((i) => i.text).join('\n');

  ChecklistBlock copyWith({List<ChecklistItem>? items}) =>
      ChecklistBlock(id: id, items: items ?? this.items);

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'id': id,
    'items': [for (final i in items) i.toJson()],
  };
}

/// A photo placed between paragraphs. Templates can include one with no
/// [photoId] yet, which the editor shows as an "Add photo" box.
final class PhotoBlock extends Block {
  const PhotoBlock({
    required super.id,
    this.photoId = '',
    this.caption = '',
    this.halfWidth = false,
  });

  final String photoId;

  /// Kept on the block so it autosaves and is searchable with the page. The
  /// repository copies it to the photo's row.
  final String caption;
  final bool halfWidth;

  bool get hasPhoto => photoId.isNotEmpty;

  @override
  String get type => 'photo';

  @override
  String get plainText => caption;

  PhotoBlock copyWith({String? photoId, String? caption, bool? halfWidth}) => PhotoBlock(
    id: id,
    photoId: photoId ?? this.photoId,
    caption: caption ?? this.caption,
    halfWidth: halfWidth ?? this.halfWidth,
  );

  @override
  Map<String, dynamic> toJson() => {
    'type': type,
    'id': id,
    'photoId': photoId,
    'caption': caption,
    'halfWidth': halfWidth,
  };
}

/// A question from a template ("What made you smile today?") and the user's
/// answer.
final class PromptBlock extends Block {
  const PromptBlock({required super.id, required this.prompt, this.answer = ''});

  final String prompt;
  final String answer;

  @override
  String get type => 'prompt';

  @override
  String get plainText => answer;

  PromptBlock copyWith({String? answer}) =>
      PromptBlock(id: id, prompt: prompt, answer: answer ?? this.answer);

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id, 'prompt': prompt, 'answer': answer};
}

/// A 0–5 star rating with a label, e.g. "Sleep".
final class RatingBlock extends Block {
  const RatingBlock({required super.id, this.label = '', this.value = 0});

  RatingBlock.empty() : this(id: newId());

  final String label;
  final int value;

  @override
  String get type => 'rating';

  @override
  String get plainText => label;

  RatingBlock copyWith({String? label, int? value}) =>
      RatingBlock(id: id, label: label ?? this.label, value: value ?? this.value);

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id, 'label': label, 'value': value};
}

final class DividerBlock extends Block {
  const DividerBlock({required super.id});

  DividerBlock.create() : this(id: newId());

  @override
  String get type => 'divider';

  @override
  String get plainText => '';

  @override
  Map<String, dynamic> toJson() => {'type': type, 'id': id};
}

/// A block type this version doesn't know. Kept as-is and not shown.
final class UnknownBlock extends Block {
  const UnknownBlock({required super.id, required this.json});

  final Map<String, dynamic> json;

  @override
  String get type => json['type'] as String? ?? 'unknown';

  @override
  String get plainText => '';

  @override
  Map<String, dynamic> toJson() => json;
}
