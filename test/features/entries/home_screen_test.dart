import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

void main() {
  testWidgets('empty diary shows the greeting and a start button', (tester) async {
    await pumpMyDay(tester);
    expect(find.text('Good morning'), findsOneWidget); // testNow is 9:30
    expect(find.text('Day 354'), findsOneWidget);
    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Your story starts today'), findsOneWidget);
    expect(find.bySemanticsLabel('Sunday, December 20'), findsOneWidget);
    expect(find.text('Your first page is waiting'), findsOneWidget);
  });

  testWidgets('recent pages and the streak appear, and a page opens', (tester) async {
    final db = memoryDatabase();
    final repo = EntryRepository(db);
    // Fill the database before the fake test clock takes over.
    await tester.runAsync(() async {
      for (final (id, day, title) in [('a', 20, 'Sunday walk'), ('b', 19, 'Movie night')]) {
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

    await tester.tap(find.bySemanticsLabel('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('December 2026'), findsOneWidget);

    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();
    expect(find.text('Search by word, or filter by mood or month.'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Templates'));
    await tester.pumpAndSettle();
    expect(find.text('Start a page'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Appearance'), findsOneWidget);
  });

  testWidgets('a page started on the Templates tab goes back to the tab', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('Templates'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Blank page'));
    await tester.pumpAndSettle();
    expect(find.text('Sun, Dec 20'), findsOneWidget);
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Start a page'), findsOneWidget);
  });

  testWidgets('the name from Profile is used in the greeting', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Sam');
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Home'));
    await tester.pumpAndSettle();
    expect(find.text('Good morning,'), findsOneWidget);
    expect(find.text('Sam'), findsOneWidget);
  });

  testWidgets("today's pages are ticked once written", (tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpMyDay(tester);
    expect(find.text('0 of 3'), findsOneWidget);

    await tester.tap(find.text('Morning pages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Up early');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3'), findsOneWidget);
    expect(find.text('Up early'), findsOneWidget);
    expect(find.text('p. 1'), findsOneWidget);
  });

  testWidgets('every tab fits a small phone with text at 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpMyDay(tester);
    for (final tab in ['Journal', 'Templates', 'Profile']) {
      await tester.tap(find.bySemanticsLabel(tab).last);
      await tester.pumpAndSettle();
      // Anything that doesn't fit is reported as an exception.
      expect(tester.takeException(), isNull, reason: tab);
    }
    await openBlankPage(tester);
    expect(tester.takeException(), isNull, reason: 'editor');
  });
}
