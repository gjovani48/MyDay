import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

Entry _page(String id, DateTime at, {String? template}) => Entry(
  id: id,
  entryDate: DateTime(at.year, at.month, at.day),
  title: 'Page $id',
  templateId: template,
  blocks: [ParagraphBlock(id: '$id-p', text: 'Words on $id')],
  createdAt: at,
  updatedAt: at,
);

Future<AppDatabase> _open(WidgetTester tester, List<Entry> pages) async {
  final db = memoryDatabase();
  await tester.runAsync(() async {
    for (final page in pages) {
      await EntryRepository(db).saveEntry(page);
    }
  });
  await pumpMyDay(tester, db: db);
  await tester.tap(find.bySemanticsLabel('Journal'));
  await tester.pumpAndSettle();
  return db;
}

void main() {
  testWidgets('shows the day in order, with the newest page open', (tester) async {
    await _open(tester, [
      _page('late', DateTime(2026, 12, 20, 18, 40), template: 'travel-day'),
      _page('early', DateTime(2026, 12, 20, 7, 30)),
    ]);
    final early = tester.getTopLeft(find.text('Page early')).dy;
    final late = tester.getTopLeft(find.text('Page late')).dy;
    expect(early, lessThan(late));
    expect(find.text('Travel day · 1 min read'), findsOneWidget);
    expect(find.text('Words on late'), findsOneWidget);
    expect(find.text('Words on early'), findsNothing);

    await tester.tap(find.text('Page early'));
    await tester.pumpAndSettle();
    expect(find.text('p. 1 · Day 354'), findsOneWidget);
  });

  testWidgets('days, weeks and the month calendar change the day', (tester) async {
    // 20 December 2026 is a Sunday, the first day of a week in English (US).
    await _open(tester, [
      _page('friday', DateTime(2026, 12, 18, 9)),
      _page('november', DateTime(2026, 11, 3, 9)),
    ]);
    expect(find.text('Nothing written on this day'), findsOneWidget);

    await tester.fling(find.text('20'), const Offset(200, 0), 800);
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Friday, December 18, has a page'));
    await tester.pumpAndSettle();
    expect(find.text('Page friday'), findsOneWidget);

    expect(find.textContaining('VOL. 2026 · '), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Open December calendar'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Tuesday, November 3, 1 page'));
    await tester.pumpAndSettle();
    expect(find.text('Page november'), findsOneWidget);
    expect(find.text('November 2026'), findsOneWidget);
  });
}
