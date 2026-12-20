import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/theme/app_theme.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/page_designs.dart';
import 'package:myday/features/story/data/story_content.dart';
import 'package:myday/features/story/presentation/story_canvas.dart';
import 'package:myday/features/templates/data/template_repository.dart';
import 'package:myday/l10n/l10n.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

final _day = DateTime(2026, 12, 20);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Entry> newPage(String templateId) async =>
      (await TemplateRepository().load(templateId))
          .createEntry(id: templateId, date: _day, now: _day);

  /// Puts a page in the database and opens it from Home.
  Future<EntryRepository> open(WidgetTester tester, Entry entry) async {
    final db = memoryDatabase();
    await tester.runAsync(() => EntryRepository(db).saveEntry(entry));
    await pumpMyDay(tester, db: db);
    final card = find.text(entry.title).first;
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byTooltip('Back'), findsOneWidget);
    return EntryRepository(db);
  }

  testWidgets('numbers, table cells and coloured hours are saved', (tester) async {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final page = (await newPage('day-in-colour')).copyWith(
      blocks: const [
        StatsBlock(id: 's', items: [(value: '', label: 'Distance')]),
        TableBlock(
          id: 't',
          columns: ['Km', 'Split'],
          rowLabels: true,
          rows: [
            ['1', ''],
          ],
        ),
        HoursBlock(id: 'h'),
      ],
    );
    final repository = await open(tester, page);

    final empty = find.byWidgetPredicate(
      (w) => w is TextField && w.controller!.text.isEmpty && w.decoration!.hintText == '–',
    );
    expect(empty, findsNWidgets(2));
    await tester.enterText(empty.first, '12.4 km');
    await tester.pump();
    await tester.enterText(empty.first, '5:42');
    await tester.pump();
    await tester.tap(find.text('Add row'));
    await tester.pump();
    await tester.tap(find.bySemanticsLabel('7:00, not coloured'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('7:00, Asleep'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));

    final saved = await readDb(tester, () => repository.getEntry(page.id));
    final [stats as StatsBlock, table as TableBlock, hours as HoursBlock] = saved!.blocks;
    expect(stats.items.single, (value: '12.4 km', label: 'Distance'));
    expect(table.rows, [
      ['1', '5:42'],
      ['', ''],
    ]);
    expect(hours.moods[7], 1);
  });

  for (final id in pageDesigns.keys) {
    testWidgets('$id fits a small phone with 200% text, and a story', (tester) async {
      // Tall at first, so the page's card on Home is on screen.
      tester.view.physicalSize = const Size(400, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final page = await newPage(id);
      await open(tester, page);
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      // Overflows anywhere on the page fail the test.
      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -3000));
      await tester.pumpAndSettle();

      for (final layout in [StoryLayout.coverAndQuote, StoryLayout.fullPage]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: FittedBox(
              child: StoryCanvas(entry: page, layout: layout, options: const StoryOptions()),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }
    });
  }
}
