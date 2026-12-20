import '../../entries/data/blocks.dart';
import '../../entries/data/entry.dart';

enum StoryLayout { coverAndQuote, fullPage, collage }

/// What the user chose to show on a story.
class StoryOptions {
  const StoryOptions({
    this.showDate = true,
    this.showMood = true,
    this.showTag = true,
    this.quoteIndex = 0,
  });

  final bool showDate;
  final bool showMood;
  final bool showTag;

  /// Which of [storyQuotes] to show.
  final int quoteIndex;

  StoryOptions copyWith({bool? showDate, bool? showMood, bool? showTag, int? quoteIndex}) =>
      StoryOptions(
        showDate: showDate ?? this.showDate,
        showMood: showMood ?? this.showMood,
        showTag: showTag ?? this.showTag,
        quoteIndex: quoteIndex ?? this.quoteIndex,
      );
}

/// The layouts that suit a page. A collage needs at least one photo.
List<StoryLayout> storyLayouts(Entry entry) => [
  StoryLayout.coverAndQuote,
  StoryLayout.fullPage,
  if (storyPhotos(entry).isNotEmpty) StoryLayout.collage,
];

/// Photos for a story: the cover first, then those in the page.
List<String> storyPhotos(Entry entry) => {
  ?entry.coverPhotoId,
  for (final b in entry.blocks)
    if (b is PhotoBlock && b.hasPhoto) b.photoId,
}.toList();

const _maxQuoteLength = 180;
const _minQuoteLength = 12;

/// Sentences from the page that could be the quote, in page order. Very short
/// ones are only used when there's nothing longer.
List<String> storyQuotes(Entry entry) {
  final sentences = [
    for (final b in entry.blocks)
      if (b is ParagraphBlock || b is PromptBlock)
        for (final s in b.plainText.split(RegExp(r'(?<=[.!?…])\s+|\n+')))
          if (s.trim().isNotEmpty) _shorten(s.trim()),
  ];
  final longer = sentences.where((s) => s.length >= _minQuoteLength).toList();
  return longer.isEmpty ? sentences : longer;
}

String _shorten(String text) {
  if (text.length <= _maxQuoteLength) return text;
  final space = text.lastIndexOf(' ', _maxQuoteLength);
  if (space > 0) return '${text.substring(0, space)}…';
  // No spaces to cut at: cut by code point, so an emoji is never split.
  return '${String.fromCharCodes(text.runes.take(_maxQuoteLength))}…';
}

/// The page's blocks without the parts left empty, such as unanswered prompts.
List<Block> storyBlocks(Entry entry) => [
  for (final b in entry.blocks)
    if (b case ChecklistBlock(:final items))
      if (items.any((i) => i.text.trim().isNotEmpty))
        b.copyWith(items: [...items.where((i) => i.text.trim().isNotEmpty)])
      else
        ...const <Block>[]
    else if (b case StatsBlock(:final filled)) ...[
      if (filled.isNotEmpty) b.copyWith(items: filled),
    ] else if (b case TableBlock(:final filled)) ...[
      if (filled.isNotEmpty) b.copyWith(rows: filled),
    ] else if (switch (b) {
      ParagraphBlock(:final text) || HeadingBlock(:final text) => text.trim().isNotEmpty,
      PromptBlock(:final answer) => answer.trim().isNotEmpty,
      RatingBlock(:final value) => value > 0,
      PhotoBlock(:final hasPhoto) => hasPhoto,
      HoursBlock(:final isFilled) => isFilled,
      DividerBlock() => true,
      _ => false,
    })
      b,
];
