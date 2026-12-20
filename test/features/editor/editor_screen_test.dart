import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('writing a new page autosaves it and shows Saved', (
    tester,
  ) async {
    final db = await pumpMyDay(tester);
    final repo = EntryRepository(db);

    await tester.tap(find.bySemanticsLabel('New entry'));
    await tester.pumpAndSettle();

    // A new page: title focused, nothing saved yet.
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Quiet Sunday',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Write about your day…'),
      'Read in the park.',
    );
    await tester.pump();
    expect(find.text('Saving…'), findsOneWidget);

    // Autosave fires 500 ms after the last change.
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);

    final all = await readDb(tester, () => repo.watchAll().first);
    expect(all.single.title, 'Quiet Sunday');
    expect(all.single.bodyText, 'Read in the park.');
  });

  testWidgets('picking a mood updates the chip', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('New entry'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add mood'));
    await tester.pumpAndSettle();
    expect(find.text('How did today feel?'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Great'));
    await tester.pumpAndSettle();
    expect(find.text('Great'), findsOneWidget);
    expect(find.text('😄'), findsOneWidget);
  });

  testWidgets('adding a checklist block from the toolbar', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('New entry'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'To do'),
      'Buy flowers',
    );
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('leaving an untouched new page saves nothing', (tester) async {
    final db = await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('New entry'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(
      await readDb(tester, () => EntryRepository(db).watchAll().first),
      isEmpty,
    );
    expect(find.text('Your diary is empty'), findsOneWidget);
  });
}
