import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/onboarding/application/tips.dart';
import 'package:myday/features/settings/data/settings_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

const newPageTip = 'Tap here to write your first page.';
const fontTip = 'Tap here to change the font, size and ink colour.';
const savedTip = "Saved. Every change is kept as you write, so there's no Save button.";
const shareTip = 'Share this page as a story, or save it to Photos.';

/// Lets the tip timers run and the tip appear.
Future<void> waitForTip(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
}

Future<TipsState> savedTips(WidgetTester tester, AppDatabase db) async => TipsState.parse(
  await tester.runAsync<String?>(() => SettingsRepository(db).get(SettingsRepository.tipsKey)),
);

void main() {
  group('TipsState', () {
    test('starts with every tip due, and remembers seen and skipped', () {
      const fresh = TipsState();
      expect(Tip.values.every(fresh.shouldShow), isTrue);

      final seen = TipsState.parse(const TipsState(seen: {Tip.font}).encode());
      expect(seen.shouldShow(Tip.font), isFalse);
      expect(seen.shouldShow(Tip.share), isTrue);

      final off = TipsState.parse(const TipsState(off: true).encode());
      expect(Tip.values.any(off.shouldShow), isFalse);
    });

    test('a damaged setting starts over instead of failing', () {
      expect(TipsState.parse('not json').shouldShow(Tip.font), isTrue);
    });
  });

  testWidgets('an empty diary points at New page, once', (tester) async {
    final db = await pumpMyDay(tester, tips: true);
    await waitForTip(tester);

    expect(find.text(newPageTip), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    expect(find.text(newPageTip), findsNothing);
    expect((await savedTips(tester, db)).seen, {Tip.newPage});
  });

  testWidgets('a diary with pages gets no New page tip', (tester) async {
    final db = memoryDatabase();
    await tester.runAsync(
      () => EntryRepository(db).saveEntry(
        Entry(
          id: 'p1',
          entryDate: testNow,
          title: 'Hello',
          blocks: const [ParagraphBlock(id: 'b1', text: 'Hi')],
          createdAt: testNow,
          updatedAt: testNow,
        ),
      ),
    );
    await pumpMyDay(tester, db: db, tips: true);
    await waitForTip(tester);

    expect(find.text(newPageTip), findsNothing);
  });

  testWidgets('the first page shows Aa, then Saved, then share, one at a time', (tester) async {
    final db = await pumpMyDay(tester, tips: true);
    await waitForTip(tester);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await openBlankPage(tester);
    await waitForTip(tester);
    expect(find.text(fontTip), findsOneWidget);
    expect(find.text(savedTip), findsNothing);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    // Nothing more until a save happens.
    await waitForTip(tester);
    expect(find.text('Got it'), findsNothing);

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'First page');
    await tester.pump(const Duration(seconds: 1));
    await waitForTip(tester);
    expect(find.text(savedTip), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await waitForTip(tester);
    expect(find.text(shareTip), findsOneWidget);
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();

    await waitForTip(tester);
    expect(find.text('Got it'), findsNothing);
    expect((await savedTips(tester, db)).seen, Tip.values.toSet());
  });

  testWidgets('Skip tips stops every tip', (tester) async {
    final db = await pumpMyDay(tester, tips: true);
    await waitForTip(tester);

    await tester.tap(find.text('Skip tips'));
    await tester.pumpAndSettle();
    await openBlankPage(tester);
    await waitForTip(tester);

    expect(find.text(fontTip), findsNothing);
    expect((await savedTips(tester, db)).off, isTrue);
  });

  testWidgets('tapping outside a tip counts as seen', (tester) async {
    final db = await pumpMyDay(tester, tips: true);
    await waitForTip(tester);

    await tester.tapAt(const Offset(20, 200));
    await tester.pumpAndSettle();

    expect(find.text(newPageTip), findsNothing);
    expect((await savedTips(tester, db)).seen, contains(Tip.newPage));
  });

  testWidgets('replaying the tour plays the tips again', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = await pumpMyDay(tester, tips: true);
    await waitForTip(tester);
    await tester.tap(find.text('Skip tips'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Replay welcome tour'));
    await tester.pumpAndSettle();

    expect((await savedTips(tester, db)).off, isFalse);
  });

  testWidgets('a tip fits a small phone with text at 200%', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpMyDay(tester, tips: true);
    await waitForTip(tester);

    expect(find.text(newPageTip), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
