import 'package:flutter_test/flutter_test.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('empty diary shows the greeting and a start button', (
    tester,
  ) async {
    await pumpMyDay(tester);
    expect(find.text('Good morning'), findsOneWidget); // testNow is 9:30
    expect(find.text('How was your day?'), findsOneWidget);
    expect(find.text('Your diary is empty'), findsOneWidget);
  });

  testWidgets('recent pages and the streak appear, and a page opens', (
    tester,
  ) async {
    final db = memoryDatabase();
    final repo = EntryRepository(db);
    // Fill the database before the fake test clock takes over.
    await tester.runAsync(() async {
      for (final (id, day, title) in [
        ('a', 20, 'Sunday walk'),
        ('b', 19, 'Movie night'),
      ]) {
        await repo.saveEntry(
          Entry(
            id: id,
            entryDate: DateTime(2026, 12, day),
            title: title,
            mood: 4,
            blocks: [ParagraphBlock(id: '$id-p', text: 'Notes for $title')],
            createdAt: testNow,
            updatedAt: testNow,
          ),
        );
      }
    });
    await pumpMyDay(tester, db: db);

    expect(find.text('Sunday walk'), findsOneWidget);
    expect(find.text('Movie night'), findsOneWidget);
    expect(find.textContaining('2-day streak'), findsOneWidget);

    await tester.tap(find.text('Movie night'));
    await tester.pumpAndSettle();
    expect(find.text('Notes for Movie night'), findsOneWidget);
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('tabs switch between screens', (tester) async {
    await pumpMyDay(tester);

    await tester.tap(find.bySemanticsLabel('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Search'));
    await tester.pumpAndSettle();
    expect(
      find.text('Search by word, or filter by mood or month.'),
      findsOneWidget,
    );

    await tester.tap(find.bySemanticsLabel('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });
}
