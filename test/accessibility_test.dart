import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/app.dart';
import 'package:myday/app/router.dart';
import 'package:myday/app/routes.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/settings/application/settings_providers.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import 'helpers/pump_app.dart';
import 'helpers/test_app.dart';

/// Checks every main screen, light and dark, for the rules in the brief:
/// touch targets of 48 px (44 on iPhone), a label on everything that can be
/// tapped, 4.5:1 text contrast, and text scaled to 200% without overflow.
void main() {
  final page = Entry(
    id: 'page-1',
    entryDate: DateTime(2026, 12, 20),
    title: 'A walk by the sea',
    mood: 4,
    blocks: const [
      ParagraphBlock(id: 'b1', text: 'Cold wind, warm coffee, and the tide out far.'),
      ChecklistBlock(
        id: 'b2',
        items: [ChecklistItem(id: 'c1', text: 'Call Mum', checked: true)],
      ),
    ],
    createdAt: DateTime(2026, 12, 20, 9),
    updatedAt: DateTime(2026, 12, 20, 9),
  );

  final everyBlock = Entry(
    id: 'page-2',
    entryDate: DateTime(2026, 12, 19),
    title: 'Every kind of block',
    blocks: [
      const HeadingBlock(id: 'h', text: 'Morning'),
      const ParagraphBlock(id: 'p', text: 'Short.'),
      const PromptBlock(id: 'q', prompt: 'What made you smile?', answer: 'The dog'),
      const RatingBlock(id: 'r', label: 'Energy', value: 3),
      const DividerBlock(id: 'd'),
      const StatsBlock(id: 's', items: [(value: '5 km', label: 'Run'), (value: '', label: '')]),
      const TableBlock(
        id: 't',
        columns: ['Km', 'Time'],
        rows: [
          ['1', '5:10'],
          ['2', ''],
        ],
      ),
      const HoursBlock(id: 'hours'),
    ],
    createdAt: DateTime(2026, 12, 19, 9),
    updatedAt: DateTime(2026, 12, 19, 9),
  );

  final screens = <String, String>{
    'Home': Routes.home,
    'Journal': Routes.journal,
    'Templates': Routes.templates,
    'Profile': Routes.profile,
    'Search': Routes.search,
    'Sign-in': Routes.signIn,
    'Welcome tour': Routes.welcome,
    'Editor': Routes.entryPath(page.id),
    'Editor with every kind of block': Routes.entryPath(everyBlock.id),
    'Story preview': '/entry/${page.id}/story',
  };

  Future<void> open(
    WidgetTester tester,
    String path, {
    required ThemeMode theme,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = textScale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final db = memoryDatabase();
    await tester.runAsync(() async {
      await EntryRepository(db).saveEntry(page);
      await EntryRepository(db).saveEntry(everyBlock);
      await SettingsRepository(db).set(SettingsRepository.themeModeKey, theme.name);
      await SettingsRepository(db).set(SettingsRepository.tourSeenKey, 'true');
    });
    await pumpMyDay(tester, db: db);
    final container = ProviderScope.containerOf(tester.element(find.byType(MyDayApp)));
    expect(container.read(themeModeProvider).value, theme);
    container.read(routerProvider).go(path);
    await tester.pumpAndSettle();
  }

  /// Whether [element] is inside a widget whose type is called [type].
  bool inside(Element element, String type) {
    var found = false;
    element.visitAncestorElements((e) {
      found = e.widget.runtimeType.toString() == type;
      return !found;
    });
    return found;
  }

  /// The editor's own text: the top bar, and the mood and template chips on
  /// the page.
  final editorChrome = find.byElementPredicate(
    (e) => e.widget is Text && (!inside(e, '_BoundPage') || inside(e, '_MoodAndTemplate')),
    description: 'editor text outside the page',
  );

  for (final theme in [ThemeMode.light, ThemeMode.dark]) {
    for (final MapEntry(key: name, value: path) in screens.entries) {
      testWidgets('$name (${theme.name}) meets the accessibility guidelines', (tester) async {
        final semantics = tester.ensureSemantics();
        await open(tester, path, theme: theme);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        if (name.startsWith('Editor')) {
          // The page itself is measured from its colours instead (see
          // page_contrast_test.dart): handwriting fonts draw such thin lines
          // on ruled paper that this check reads paper against the rules.
          await expectLater(
            tester,
            meetsGuideline(CustomMinimumContrastGuideline(finder: editorChrome)),
          );
        } else {
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        }
        semantics.dispose();
      });
    }
  }

  for (final MapEntry(key: name, value: path) in screens.entries) {
    testWidgets('$name works with text at 200%', (tester) async {
      await open(tester, path, theme: ThemeMode.light, textScale: 2);
      final context = tester.element(find.byType(Scaffold).last);
      expect(MediaQuery.textScalerOf(context).scale(10), 20);
      // A layout overflow is reported as an exception.
      expect(tester.takeException(), isNull);
    });
  }
}
