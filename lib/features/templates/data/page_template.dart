import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_style.dart';

enum TemplateGroup { everyday, feelings, adventures, growth, moments, life }

/// A starting point for a page: a style plus starter blocks.
class PageTemplate {
  const PageTemplate({
    required this.id,
    required this.name,
    required this.group,
    required this.style,
    required this._blocks,
  });

  factory PageTemplate.fromJson(Map<String, dynamic> json) => PageTemplate(
    id: json['id'] as String,
    name: json['name'] as String,
    group: TemplateGroup.values.byName(json['group'] as String),
    style: EntryStyle.fromJson((json['style'] as Map).cast<String, dynamic>()),
    blocks: [for (final b in json['blocks'] as List) (b as Map).cast<String, dynamic>()],
  );

  final String id;
  final String name;
  final TemplateGroup group;
  final EntryStyle style;
  final List<Map<String, dynamic>> _blocks;

  /// Fresh blocks with new ids each time, so two pages never share ids.
  List<Block> createBlocks() => [for (final b in _blocks) Block.fromJson(b)];

  Entry createEntry({required String id, required DateTime date, required DateTime now}) =>
      Entry.blank(
        id: id,
        date: date,
        now: now,
      ).copyWith(templateId: () => this.id, style: style, blocks: createBlocks());
}
