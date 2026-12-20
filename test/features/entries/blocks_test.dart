import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry_style.dart';

Block roundTrip(Block b) => Block.fromJson(b.toJson());

void main() {
  test('every block type survives a JSON round trip', () {
    final blocks = <Block>[
      const ParagraphBlock(id: 'p', text: 'Hello'),
      const HeadingBlock(id: 'h', text: 'Morning'),
      const ChecklistBlock(
        id: 'c',
        items: [
          ChecklistItem(id: 'i1', text: 'Walk', checked: true),
          ChecklistItem(id: 'i2'),
        ],
      ),
      const PhotoBlock(id: 'ph', photoId: 'photo-1', halfWidth: true),
      const PromptBlock(id: 'q', prompt: 'What made you smile?', answer: 'Coffee'),
      const RatingBlock(id: 'r', label: 'Sleep', value: 4),
      const DividerBlock(id: 'd'),
      const PhotoBlock(id: 'arch', shape: PhotoShape.arch),
      const StatsBlock(id: 's', items: [(value: '12.4', label: 'km'), (value: '', label: 'Climb')]),
      const TableBlock(
        id: 't',
        columns: ['Km', 'Split'],
        widths: [1, 3],
        rowLabels: true,
        rows: [
          ['1', '5:42'],
          ['2', ''],
        ],
      ),
      HoursBlock(id: 'hr', moods: List.generate(24, (h) => h % 7)),
    ];
    for (final block in blocks) {
      expect(roundTrip(block).toJson(), block.toJson(), reason: block.type);
    }
  });

  test('unknown block types are kept as they are', () {
    final json = {'type': 'sticker', 'id': 's1', 'name': 'heart'};
    final block = Block.fromJson(json);
    expect(block, isA<UnknownBlock>());
    expect(block.toJson(), json);
  });

  test('plainText collects the words people typed', () {
    const checklist = ChecklistBlock(
      id: 'c',
      items: [
        ChecklistItem(id: '1', text: 'Milk'),
        ChecklistItem(id: '2', text: 'Bread'),
      ],
    );
    expect(checklist.plainText, 'Milk\nBread');
    expect(const PromptBlock(id: 'q', prompt: 'Why?', answer: 'Because').plainText, 'Because');
  });

  test('labels a template filled in do not count as writing', () {
    const stats = StatsBlock(
      id: 's',
      items: [(value: '12.4', label: 'km'), (value: '', label: 'x')],
    );
    expect(stats.plainText, '12.4 km');
    const meals = TableBlock(
      id: 't',
      columns: ['Meal', 'What'],
      rowLabels: true,
      rows: [
        ['Breakfast', ''],
        ['Lunch', 'Sinigang'],
      ],
    );
    expect(meals.plainText, 'Lunch Sinigang');
    expect(meals.withCell(0, 1, 'Eggs').filled, hasLength(2));
  });

  test('tapping an hour goes through the feelings and back to none', () {
    var hours = const HoursBlock(id: 'h');
    expect(hours.isFilled, isFalse);
    hours = hours.next(5);
    expect(hours.moods[5], 1);
    for (var i = 0; i < HoursBlock.moodCount; i++) {
      hours = hours.next(5);
    }
    expect(hours.moods[5], 0);
  });

  test('entry style keeps keys it does not know', () {
    final style = EntryStyle.fromJson({'font': 'Poppins', 'gradient': 'sunset'});
    expect(style.font, 'Poppins');
    expect(style.toJson()['gradient'], 'sunset');
  });
}
