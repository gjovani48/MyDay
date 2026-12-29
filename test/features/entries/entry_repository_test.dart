import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/test_app.dart';

void main() {
  late AppDatabase db;
  late DateTime now;
  late EntryRepository repo;

  setUp(() {
    db = memoryDatabase();
    now = testNow;
    repo = EntryRepository(db, clock: () => now);
  });

  tearDown(() => db.close());

  Entry entry({
    required String id,
    required DateTime date,
    String title = '',
    String text = '',
    int? mood,
    DateTime? createdAt,
    String? templateId,
  }) {
    final created = createdAt ?? now;
    return Entry(
      id: id,
      entryDate: date,
      title: title,
      mood: mood,
      templateId: templateId,
      blocks: [ParagraphBlock(id: '$id-p', text: text)],
      createdAt: created,
      updatedAt: created,
    );
  }

  test('saves and reads back an entry with all its fields', () async {
    final original = Entry(
      id: 'a',
      entryDate: DateTime(2026, 12, 19),
      title: 'Beach day',
      mood: 5,
      templateId: 'day-trip',
      blocks: const [
        HeadingBlock(id: 'h', text: 'Morning'),
        ChecklistBlock(
          id: 'c',
          items: [ChecklistItem(id: 'i', text: 'Swim', checked: true)],
        ),
        RatingBlock(id: 'r', label: 'Weather', value: 5),
      ],
      createdAt: DateTime(2026, 12, 19, 20, 1, 2, 345),
      updatedAt: DateTime(2026, 12, 19, 20, 5, 6, 789),
    );
    await repo.saveEntry(original);

    final read = (await repo.getEntry('a'))!;
    expect(read.title, 'Beach day');
    expect(read.mood, 5);
    expect(read.templateId, 'day-trip');
    expect(read.entryDate, DateTime(2026, 12, 19));
    expect(read.blocks.map((b) => b.toJson()), original.blocks.map((b) => b.toJson()));
    // Milliseconds matter for "newest wins" when syncing.
    expect(read.updatedAt, original.updatedAt);
  });

  test('saving again updates the same entry', () async {
    final e = entry(id: 'a', date: DateTime(2026, 12, 20), title: 'First');
    await repo.saveEntry(e);
    await repo.saveEntry(e.copyWith(title: 'Second'));

    final all = await repo.watchAll().first;
    expect(all, hasLength(1));
    expect(all.single.title, 'Second');
  });

  test('lists newest day first, then newest written first', () async {
    await repo.saveEntry(entry(id: 'old', date: DateTime(2026, 12, 1)));
    await repo.saveEntry(
      entry(id: 'today-1', date: DateTime(2026, 12, 20), createdAt: DateTime(2026, 12, 20, 8)),
    );
    await repo.saveEntry(
      entry(id: 'today-2', date: DateTime(2026, 12, 20), createdAt: DateTime(2026, 12, 20, 21)),
    );
    await repo.saveEntry(entry(id: 'mid', date: DateTime(2026, 12, 10)));

    final ids = (await repo.watchAll().first).map((e) => e.id);
    expect(ids, ['today-2', 'today-1', 'mid', 'old']);
  });

  test('watchMonth returns only that month', () async {
    await repo.saveEntry(entry(id: 'nov', date: DateTime(2026, 11, 30)));
    await repo.saveEntry(entry(id: 'dec', date: DateTime(2026, 12, 1)));
    await repo.saveEntry(entry(id: 'jan', date: DateTime(2027, 1, 1)));

    final ids = (await repo.watchMonth(2026, 12).first).map((e) => e.id);
    expect(ids, ['dec']);
  });

  test('deleted entries disappear but are kept as tombstones', () async {
    await repo.saveEntry(entry(id: 'a', date: DateTime(2026, 12, 20)));
    await repo.deleteEntry('a');

    expect(await repo.watchAll().first, isEmpty);
    final tombstone = await repo.getEntry('a');
    expect(tombstone?.deletedAt, now);
  });

  test('Undo brings a deleted page back, and queues it for backup', () async {
    await repo.saveEntry(entry(id: 'a', date: DateTime(2026, 12, 20)));
    await repo.deleteEntry('a');
    for (final q in await repo.queue.entries()) {
      await repo.queue.remove([q.rowId]);
    }

    await repo.restoreEntry('a');

    final page = await repo.getEntry('a');
    expect(page?.deletedAt, isNull);
    expect(await repo.watchAll().first, hasLength(1));
    // Later than the deletion even within the same second, so other phones
    // take the restored page over their tombstone.
    expect(page!.updatedAt.difference(now), greaterThanOrEqualTo(const Duration(seconds: 1)));
    expect((await repo.queue.entries()).map((q) => q.entryId), ['a']);
  });

  test('Undo on a page that is not deleted changes nothing', () async {
    await repo.saveEntry(entry(id: 'a', date: DateTime(2026, 12, 20)));
    final before = await repo.getEntry('a');

    await repo.restoreEntry('a');
    await repo.restoreEntry('missing');

    expect((await repo.getEntry('a'))?.updatedAt, before?.updatedAt);
    expect(await repo.getEntry('missing'), isNull);
  });

  test(
    'recently used templates: newest first, each once, without blank or deleted pages',
    () async {
      final day = DateTime(2026, 12, 20);
      DateTime at(int hour) => DateTime(2026, 12, 20, hour);
      await repo.saveEntry(entry(id: '1', date: day, createdAt: at(1), templateId: 'gratitude'));
      await repo.saveEntry(entry(id: '2', date: day, createdAt: at(2), templateId: 'travel-day'));
      await repo.saveEntry(entry(id: '3', date: day, createdAt: at(3), templateId: 'gratitude'));
      await repo.saveEntry(
        entry(id: '4', date: day, createdAt: at(4), templateId: 'dream-journal'),
      );
      await repo.deleteEntry('4');
      await repo.saveEntry(entry(id: '5', date: day, createdAt: at(5)));

      expect(await repo.watchRecentTemplateIds().first, ['gratitude', 'travel-day']);
    },
  );

  test('recently used templates stop at the limit', () async {
    final ids = ['a', 'b', 'c', 'd', 'e', 'f'];
    for (final (i, id) in ids.indexed) {
      await repo.saveEntry(
        entry(
          id: id,
          date: DateTime(2026, 12, 20),
          createdAt: DateTime(2026, 12, 20, i),
          templateId: 'template-$id',
        ),
      );
    }
    expect(await repo.watchRecentTemplateIds().first, [
      'template-f',
      'template-e',
      'template-d',
      'template-c',
    ]);
  });

  test('tombstones older than 30 days are purged', () async {
    await repo.saveEntry(entry(id: 'old', date: DateTime(2026, 10, 1)));
    await repo.saveEntry(entry(id: 'recent', date: DateTime(2026, 12, 1)));
    now = DateTime(2026, 11, 1);
    await repo.deleteEntry('old');
    now = DateTime(2026, 12, 15);
    await repo.deleteEntry('recent');

    expect(await repo.purgeDeleted(), 1);
    expect(await repo.getEntry('old'), isNull);
    expect(await repo.getEntry('recent'), isNotNull);
  });

  test('written days feed the streak', () async {
    await repo.saveEntry(entry(id: 'a', date: DateTime(2026, 12, 20)));
    await repo.saveEntry(entry(id: 'b', date: DateTime(2026, 12, 20)));
    await repo.saveEntry(entry(id: 'c', date: DateTime(2026, 12, 19)));

    final days = await repo.watchWrittenDays().first;
    expect(days.toSet(), {DateTime(2026, 12, 20), DateTime(2026, 12, 19)});
  });

  group('search', () {
    setUp(() async {
      await repo.saveEntry(
        entry(
          id: 'beach',
          date: DateTime(2026, 12, 5),
          title: 'Beach day',
          text: 'Sun and sand',
          mood: 5,
        ),
      );
      await repo.saveEntry(
        entry(
          id: 'rain',
          date: DateTime(2026, 11, 2),
          title: 'Rainy',
          text: 'Stayed in with a book',
          mood: 2,
        ),
      );
      await repo.saveEntry(
        entry(id: 'park', date: DateTime(2026, 12, 9), title: 'Park', text: 'Sunny walk', mood: 4),
      );
    });

    Future<List<String>> ids(EntrySearch s) async =>
        (await repo.search(s).first).map((e) => e.id).toList();

    test('finds words in the title or text, ignoring case', () async {
      expect(await ids(const EntrySearch(text: 'BEACH')), ['beach']);
      expect(await ids(const EntrySearch(text: 'sun')), ['park', 'beach']);
    });

    test('needs every word, in any order', () async {
      expect(await ids(const EntrySearch(text: 'sand sun')), ['beach']);
      expect(await ids(const EntrySearch(text: 'sand book')), isEmpty);
    });

    test('does not match the JSON that stores the page', () async {
      expect(await ids(const EntrySearch(text: 'paragraph')), isEmpty);
    });

    test('treats % and _ as plain characters', () async {
      expect(await ids(const EntrySearch(text: '%')), isEmpty);
      expect(await ids(const EntrySearch(text: '_')), isEmpty);
    });

    test('filters by mood and by month', () async {
      expect(await ids(const EntrySearch(mood: 2)), ['rain']);
      expect(await ids(EntrySearch(month: DateTime(2026, 12))), ['park', 'beach']);
      expect(await ids(EntrySearch(text: 'sun', mood: 4, month: DateTime(2026, 12))), ['park']);
    });

    test('skips deleted entries', () async {
      await repo.deleteEntry('beach');
      expect(await ids(const EntrySearch(text: 'sun')), ['park']);
    });
  });

  test('pages are numbered from the oldest, without deleted ones', () async {
    await repo.saveEntry(entry(id: 'new', date: DateTime(2026, 12, 20)));
    await repo.saveEntry(entry(id: 'old', date: DateTime(2026, 12)));
    await repo.saveEntry(entry(id: 'gone', date: DateTime(2026, 12, 5)));
    await repo.deleteEntry('gone');
    expect(await repo.watchPageNumbers().first, {'old': 1, 'new': 2});
  });

  test('watchDays includes the first and last day', () async {
    for (final day in [12, 13, 19, 20]) {
      await repo.saveEntry(entry(id: '$day', date: DateTime(2026, 12, day)));
    }
    final week = await repo.watchDays(DateTime(2026, 12, 13), DateTime(2026, 12, 19)).first;
    expect(week.map((e) => e.id), ['19', '13']);
  });
}
