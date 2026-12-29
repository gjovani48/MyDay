import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/theme/page_fonts.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/page_palette.dart';
import 'package:myday/features/templates/data/page_template.dart';
import 'package:myday/features/templates/data/template_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

final day = DateTime(2026, 12, 20);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('every template has a file: 4 per group, and 30 premium ones', () async {
    final templates = await TemplateRepository().loadAll();
    expect(templates.map((t) => t.id), templateIds);
    expect(templateIds.toSet(), hasLength(54));
    for (final group in TemplateGroup.values) {
      expect(
        templates.where((t) => t.group == group),
        hasLength(group == TemplateGroup.premium ? 30 : 4),
        reason: group.name,
      );
    }
    final files = Directory('assets/templates').listSync().map((f) => f.uri.pathSegments.last);
    expect(files.toSet(), {for (final id in templateIds) '$id.json'});
  });

  test('every template is valid and readable', () async {
    for (final t in await TemplateRepository().loadAll()) {
      expect(pageFonts, contains(t.style.font), reason: t.id);
      if (t.style.titleFont case final font?) {
        expect(titleFonts, contains(font), reason: t.id);
      }
      // An accent that's hard to read would be replaced by the ink.
      expect(t.style.readableAccent, t.style.accent ?? t.style.ink, reason: t.id);
      expect(
        isReadable(t.style.ink, t.style.background.behindText(t.style.ink)),
        isTrue,
        reason: '${t.id}: ink is hard to read',
      );
      final blocks = t.createBlocks(day);
      expect(blocks, isNotEmpty, reason: t.id);
      expect(blocks.whereType<UnknownBlock>(), isEmpty, reason: t.id);
      // Using a template twice must not give two pages the same block ids.
      final again = t.createBlocks(day).map((b) => b.id).toSet();
      expect(blocks.map((b) => b.id).toSet().intersection(again), isEmpty);
    }
  });

  for (final id in templateIds) {
    testWidgets('$id opens from the picker', (tester) async {
      // Tall enough to show every template without scrolling.
      tester.view.physicalSize = const Size(400, 9000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final template = await TemplateRepository().load(id);

      await pumpMyDay(tester);
      await tester.tap(find.bySemanticsLabel('New page'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel(template.name));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Use this template'));
      await tester.pumpAndSettle();

      expect(find.byTooltip('Back'), findsOneWidget);
      expect(find.text('Add mood'), findsOneWidget);
      for (final prompt in template.createBlocks(day).whereType<PromptBlock>()) {
        expect(find.text(prompt.prompt), findsOneWidget);
      }
    });
  }

  testWidgets('group chips filter the templates', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('New page'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Dear diary'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Feelings'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Dear diary'), findsNothing);
    expect(find.bySemanticsLabel('Blank page'), findsOneWidget);
    expect(find.bySemanticsLabel('Gratitude'), findsOneWidget);
  });

  testWidgets('templates used for recent pages come first, on the All view', (tester) async {
    final db = memoryDatabase();
    for (final (i, id) in ['gratitude', 'travel-day'].indexed) {
      final template = await TemplateRepository().load(id);
      final at = DateTime(2026, 12, 19, 10 + i);
      await tester.runAsync(
        () => EntryRepository(db).saveEntry(template.createEntry(id: 'p$i', date: at, now: at)),
      );
    }
    await pumpMyDay(tester, db: db);
    await tester.tap(find.bySemanticsLabel('New page'));
    await tester.pumpAndSettle();

    expect(find.text('Recently used'), findsOneWidget);
    final recentRow = find.ancestor(
      of: find.byKey(const ValueKey('recent-travel-day')),
      matching: find.byType(ListView),
    );
    final names = tester
        .widgetList<Text>(find.descendant(of: recentRow, matching: find.byType(Text)))
        .map((t) => t.data)
        .where((n) => n == 'Travel day' || n == 'Gratitude')
        .toList();
    expect(names, ['Travel day', 'Gratitude']);

    // Tapping one previews it, like any template.
    await tester.tap(find.byKey(const ValueKey('recent-travel-day')));
    await tester.pumpAndSettle();
    expect(find.text('Use this template'), findsOneWidget);
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();

    // A group shows only that group.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Feelings'));
    await tester.pumpAndSettle();
    expect(find.text('Recently used'), findsNothing);
  });

  testWidgets('a diary of blank pages has no Recently used row', (tester) async {
    await pumpMyDay(tester);
    await openBlankPage(tester);
    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Plain');
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('New page'));
    await tester.pumpAndSettle();
    expect(find.text('Recently used'), findsNothing);
  });

  testWidgets('premium templates can be narrowed down by feel', (tester) async {
    await pumpMyDay(tester);
    await tester.tap(find.bySemanticsLabel('New page'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'Premium'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Golden hour'), findsOneWidget);
    expect(find.bySemanticsLabel('Dear diary'), findsNothing);

    await tester.tap(find.widgetWithText(FilterChip, 'Moody'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Golden hour'), findsNothing);
    expect(find.bySemanticsLabel('Film roll'), findsOneWidget);
  });

  test('a premium page starts with its title and the day filled in', () async {
    final swiss = await TemplateRepository().load('swiss-grid');
    final entry = swiss.createEntry(id: 'e', date: day, now: day);
    expect(entry.title, 'Sunday 20');
    final ticket = await TemplateRepository().load('adventure-ticket');
    final stats = ticket.createBlocks(day).whereType<StatsBlock>().last;
    expect(stats.items.first, (value: 'Dec 20', label: 'Date'));
  });
}
