import 'package:intl/intl.dart';

import '../../../core/utils/dates.dart';
import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_style.dart';

enum TemplateGroup { everyday, feelings, adventures, growth, moments, life, premium }

/// How a premium template feels, to narrow down the long list.
enum TemplateTag { storyReady, minimal, moody, playful }

/// A starting point for a page: a style plus starter blocks.
class PageTemplate {
  const PageTemplate({
    required this.id,
    required this.name,
    required this.group,
    required this.style,
    required this._blocks,
    this._title = '',
    this.tags = const {},
  });

  factory PageTemplate.fromJson(Map<String, dynamic> json) => PageTemplate(
    id: json['id'] as String,
    name: json['name'] as String,
    group: TemplateGroup.values.byName(json['group'] as String),
    style: EntryStyle.fromJson((json['style'] as Map).cast<String, dynamic>()),
    title: json['title'] as String? ?? '',
    tags: {
      for (final tag in json['tags'] as List? ?? const []) TemplateTag.values.byName(tag as String),
    },
    blocks: [for (final b in json['blocks'] as List) (b as Map).cast<String, dynamic>()],
  );

  final String id;
  final String name;
  final TemplateGroup group;
  final EntryStyle style;
  final Set<TemplateTag> tags;
  final String _title;
  final List<Map<String, dynamic>> _blocks;

  /// The title a page starts with, or empty.
  String titleFor(DateTime date) => _withDate(_title, date) as String;

  /// Fresh blocks with new ids each time, so two pages never share ids.
  List<Block> createBlocks(DateTime date) => [
    for (final b in _blocks) Block.fromJson(_withDate(b, date) as Map<String, dynamic>),
  ];

  /// Fills in {day}, {weekday}, {date} and {dayOfYear} wherever they appear.
  static Object? _withDate(Object? json, DateTime date) => switch (json) {
    String text when text.contains('{') =>
      text
          .replaceAll('{day}', '${date.day}')
          .replaceAll('{weekday}', DateFormat.EEEE().format(date))
          .replaceAll('{date}', DateFormat.MMMd().format(date))
          .replaceAll('{dayOfYear}', '${dayOfYear(date)}'),
    List<dynamic> list => [for (final item in list) _withDate(item, date)],
    Map<String, dynamic> map => {
      for (final MapEntry(:key, :value) in map.entries) key: _withDate(value, date),
    },
    _ => json,
  };

  Entry createEntry({required String id, required DateTime date, required DateTime now}) =>
      Entry.blank(id: id, date: date, now: now).copyWith(
        title: titleFor(date),
        templateId: () => this.id,
        style: style,
        blocks: createBlocks(date),
      );
}
