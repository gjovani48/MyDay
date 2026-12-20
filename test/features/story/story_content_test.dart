import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/story/data/story_content.dart';

import '../../helpers/test_app.dart';

Entry page(List<Block> blocks, {String? cover}) =>
    Entry.blank(date: testNow, now: testNow).copyWith(blocks: blocks, coverPhotoId: () => cover);

void main() {
  test('quotes are sentences from paragraphs and answers, not prompts', () {
    final quotes = storyQuotes(
      page(const [
        HeadingBlock(id: 'h', text: 'A heading is not a quote'),
        ParagraphBlock(id: 'p', text: 'We walked to the sea. It was freezing!\nOk.'),
        PromptBlock(id: 'q', prompt: 'What made you smile?', answer: 'The dog stole a chip.'),
      ]),
    );
    expect(quotes, ['We walked to the sea.', 'It was freezing!', 'The dog stole a chip.']);
  });

  test('short sentences are used when there is nothing longer', () {
    expect(storyQuotes(page(const [ParagraphBlock(id: 'p', text: 'Ok.')])), ['Ok.']);
    expect(storyQuotes(page(const [ParagraphBlock(id: 'p')])), isEmpty);
  });

  test('long quotes are cut between words', () {
    final quote = storyQuotes(page([ParagraphBlock(id: 'p', text: 'wander ' * 60)])).single;
    expect(quote, endsWith('wander…'));
    expect(quote.length, lessThanOrEqualTo(181));
  });

  test('parts left empty are dropped', () {
    final blocks = storyBlocks(
      page(const [
        ParagraphBlock(id: 'empty'),
        PromptBlock(id: 'unanswered', prompt: 'Why?'),
        PhotoBlock(id: 'no-photo'),
        RatingBlock(id: 'unrated', label: 'Sleep'),
        ChecklistBlock(
          id: 'list',
          items: [
            ChecklistItem(id: '1', text: 'Tea'),
            ChecklistItem(id: '2'),
          ],
        ),
        ParagraphBlock(id: 'written', text: 'Hello'),
      ]),
    );
    expect(blocks.map((b) => b.id), ['list', 'written']);
    expect((blocks.first as ChecklistBlock).items, hasLength(1));
  });

  test('the collage is only offered when there are photos', () {
    expect(storyLayouts(page(const [])), isNot(contains(StoryLayout.collage)));
    final withPhotos = page(const [
      PhotoBlock(id: 'a', photoId: 'one'),
      PhotoBlock(id: 'b', photoId: 'cover'),
    ], cover: 'cover');
    expect(storyLayouts(withPhotos), contains(StoryLayout.collage));
    expect(storyPhotos(withPhotos), ['cover', 'one']);
  });
}
