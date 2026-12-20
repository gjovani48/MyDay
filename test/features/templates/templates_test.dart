import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/theme/page_fonts.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/page_palette.dart';
import 'package:myday/features/templates/data/page_template.dart';
import 'package:myday/features/templates/data/template_repository.dart';

import '../../helpers/pump_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('there are 24 templates, 4 per group, one file each', () async {
    final templates = await TemplateRepository().loadAll();
    expect(templates.map((t) => t.id), templateIds);
    expect(templateIds.toSet(), hasLength(24));
    for (final group in TemplateGroup.values) {
      expect(templates.where((t) => t.group == group), hasLength(4), reason: group.name);
    }
    final files = Directory('assets/templates').listSync().map((f) => f.uri.pathSegments.last);
    expect(files.toSet(), {for (final id in templateIds) '$id.json'});
  });

  test('every template is valid and readable', () async {
    for (final t in await TemplateRepository().loadAll()) {
      expect(pageFonts, contains(t.style.font), reason: t.id);
      expect(
        isReadable(t.style.ink, t.style.background.behindText(t.style.ink)),
        isTrue,
        reason: '${t.id}: ink is hard to read',
      );
      final blocks = t.createBlocks();
      expect(blocks, isNotEmpty, reason: t.id);
      expect(blocks.whereType<UnknownBlock>(), isEmpty, reason: t.id);
      // Using a template twice must not give two pages the same block ids.
      final again = t.createBlocks().map((b) => b.id).toSet();
      expect(blocks.map((b) => b.id).toSet().intersection(again), isEmpty);
    }
  });

  for (final id in templateIds) {
    testWidgets('$id opens from the picker', (tester) async {
      // Tall enough to show every template without scrolling.
      tester.view.physicalSize = const Size(400, 5000);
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
      for (final prompt in template.createBlocks().whereType<PromptBlock>()) {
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
}
