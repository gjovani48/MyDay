import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/page_palette.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('writing a new page autosaves it and shows Saved', (tester) async {
    final db = await pumpMyDay(tester);
    final repo = EntryRepository(db);

    await openBlankPage(tester);

    // A new page: title focused, nothing saved yet.
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Saved'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Quiet Sunday');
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
    await openBlankPage(tester);

    await tester.tap(find.text('Add mood'));
    await tester.pumpAndSettle();
    expect(find.text('How did today feel?'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Great'));
    await tester.pumpAndSettle();
    expect(find.text('Great'), findsOneWidget);
    expect(find.text('Add mood'), findsNothing);
  });

  testWidgets('adding a checklist block from the toolbar', (tester) async {
    await pumpMyDay(tester);
    await openBlankPage(tester);

    await tester.tap(find.byTooltip('Add block'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checklist'));
    await tester.pumpAndSettle();

    expect(find.byType(Checkbox), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, 'To do'), 'Buy flowers');
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<Checkbox>(find.byType(Checkbox)).value, isTrue);
  });

  testWidgets('leaving an untouched new page saves nothing', (tester) async {
    final db = await pumpMyDay(tester);
    await openBlankPage(tester);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(await readDb(tester, () => EntryRepository(db).watchAll().first), isEmpty);
    expect(find.text('Your first page is waiting'), findsOneWidget);
  });

  testWidgets('the style sheet changes the page as you pick', (tester) async {
    final db = await pumpMyDay(tester);
    await openBlankPage(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Styled');

    await tester.tap(find.byTooltip('Font and ink'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Poppins'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Background'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.bySemanticsLabel('Night'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('Night'));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    final entry = (await readDb(tester, () => EntryRepository(db).watchAll().first)).single;
    expect(entry.style.font, 'Poppins');
    expect(entry.style.background, PageBackground.color(pageColors['night']!));
    // Dark ink can't be read on a dark page, so it switched by itself.
    expect(entry.style.ink, pageInks['cream']);
  });

  testWidgets('deleting a page offers Undo, which brings it back', (tester) async {
    final db = await pumpMyDay(tester);
    final repo = EntryRepository(db);
    await openBlankPage(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Rainy walk');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete page'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();

    // Back on Home: the page is gone, and the message offers Undo.
    expect(find.text('Page deleted'), findsOneWidget);
    expect(await readDb(tester, () => repo.watchAll().first), isEmpty);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final pages = await readDb(tester, () => repo.watchAll().first);
    expect(pages.single.title, 'Rainy walk');
    await tester.pumpAndSettle();
    expect(find.text('Rainy walk'), findsWidgets);
  });

  testWidgets('the Undo message goes away by itself', (tester) async {
    await pumpMyDay(tester);
    await openBlankPage(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Short-lived');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('More options'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete page'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(TextButton, 'Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Page deleted'), findsOneWidget);

    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Page deleted'), findsNothing);
  });
}
