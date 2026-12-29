import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/entries/application/default_style.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/page_palette.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

void main() {
  group('a default style', () {
    test('keeps font, size, ink, paper and cover frame', () {
      const style = EntryStyle(
        font: 'Space Mono',
        fontSize: 18,
        ink: 0xFF1F3A5F,
        background: PageBackground.paper('grid'),
        coverStyle: CoverStyle.rounded,
      );
      expect(jsonEncode(style.asDefault().toJson()), jsonEncode(style.toJson()));
    });

    test("leaves out a designed template's own parts", () {
      const style = EntryStyle(
        font: 'Poppins',
        titleFont: 'Syne',
        titleItalic: true,
        titleScale: 1.4,
        accent: 0xFF7A2E1F,
        centered: true,
        background: PageBackground.design('golden-hour'),
      );
      final plain = style.asDefault();
      expect(plain.font, 'Poppins');
      expect(plain.titleFont, isNull);
      expect(plain.titleItalic, isFalse);
      expect(plain.titleScale, 1);
      expect(plain.accent, isNull);
      expect(plain.centered, isFalse);
      expect(plain.background, const PageBackground.paper('lined'));
    });

    test('swaps a photo background for lined paper, with ink that reads on it', () {
      final style = const EntryStyle(background: PageBackground.photo('p1'))
          .copyWith(ink: pageInks['cream']);
      final plain = style.asDefault();
      expect(plain.background, const PageBackground.paper('lined'));
      expect(isReadable(plain.ink, plain.background.behindText(plain.ink)), isTrue);
    });

    test("a damaged setting gives MyDay's own style", () async {
      final db = memoryDatabase();
      addTearDown(db.close);
      final settings = SettingsRepository(db);
      await settings.set(SettingsRepository.defaultStyleKey, 'not json');
      expect((await readDefaultStyle(settings)).font, const EntryStyle().font);
    });
  });

  group('Save as my default style', () {
    Future<void> openFontTab(WidgetTester tester) async {
      await tester.tap(find.byTooltip('Font and ink'));
      await tester.pumpAndSettle();
    }

    Future<void> closeSheetAndPage(WidgetTester tester) async {
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
    }

    Finder button(String label) => find.widgetWithText(OutlinedButton, label);

    Future<void> scrollToButton(WidgetTester tester) async {
      // The Font tab's list, which builds the button once it's scrolled to.
      final fontList = find.ancestor(
        of: find.widgetWithText(ChoiceChip, 'Space Mono'),
        matching: find.byType(Scrollable),
      );
      await tester.scrollUntilVisible(
        find.textContaining('default style'),
        200,
        scrollable: fontList.first,
      );
      await tester.pumpAndSettle();
    }

    Future<String?> savedSetting(WidgetTester tester, AppDatabase db) =>
        readDb(tester, () => SettingsRepository(db).get(SettingsRepository.defaultStyleKey));

    testWidgets('new blank pages start with the saved style; templates keep theirs', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = await pumpMyDay(tester);

      // Style a page, and save its style as the default.
      await openBlankPage(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Styled');
      await openFontTab(tester);
      await tester.tap(find.widgetWithText(ChoiceChip, 'Space Mono'));
      await tester.pumpAndSettle();
      await scrollToButton(tester);
      await tester.tap(button('Save as my default style'));
      await tester.pumpAndSettle();
      expect(button('This is your default style'), findsOneWidget);
      expect(await savedSetting(tester, db), contains('Space Mono'));
      await closeSheetAndPage(tester);

      // The next blank page has it.
      await openBlankPage(tester);
      await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Next');
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      final pages = await readDb(tester, () => EntryRepository(db).watchAll().first);
      expect(pages.firstWhere((p) => p.title == 'Next').style.font, 'Space Mono');

      // A template keeps its own font.
      await tester.tap(find.bySemanticsLabel('New page'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Dear diary').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use this template'));
      await tester.pumpAndSettle();
      await openFontTab(tester);
      final chip = tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Space Mono'));
      expect(chip.selected, isFalse);
    });

    testWidgets("Profile can reset it to MyDay's style", (tester) async {
      tester.view.physicalSize = const Size(390, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = memoryDatabase();
      await tester.runAsync(
        () => saveDefaultStyle(SettingsRepository(db), const EntryStyle(font: 'Space Mono')),
      );
      await pumpMyDay(tester, db: db);
      await tester.tap(find.bySemanticsLabel('Profile').last);
      await tester.pumpAndSettle();

      expect(find.text('Default page style'), findsOneWidget);
      await tester.tap(find.widgetWithText(TextButton, 'Reset'));
      await tester.pumpAndSettle();

      expect(find.text("Blank pages use MyDay's style again."), findsOneWidget);
      expect(find.text('Default page style'), findsNothing);
      expect(await savedSetting(tester, db), isNull);
    });

    testWidgets('Profile has no reset row until a style is saved', (tester) async {
      await pumpMyDay(tester);
      await tester.tap(find.bySemanticsLabel('Profile').last);
      await tester.pumpAndSettle();
      expect(find.text('Default page style'), findsNothing);
    });
  });
}
