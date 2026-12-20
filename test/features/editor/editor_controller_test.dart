import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/editor/application/editor_controller.dart';
import 'package:myday/features/entries/application/entries_providers.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/test_app.dart';

/// Autosave delay used in these tests, kept short so they run fast.
const delay = Duration(milliseconds: 40);

/// Comfortably longer than [delay], for the timer and the write to finish.
Future<void> waitForAutosave() => Future<void>.delayed(delay * 4);

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late EntryRepository repo;
  const args = EditorArgs(id: 'entry-1');

  setUp(() {
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        ...testOverrides(db),
        autosaveDelayProvider.overrideWithValue(delay),
      ],
    );
    repo = container.read(entryRepositoryProvider);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  /// Keeps the editor provider alive like an open screen does, and returns
  /// its controller once the entry has loaded.
  Future<EditorController> openEditor([EditorArgs editorArgs = args]) async {
    container.listen(editorControllerProvider(editorArgs), (_, _) {});
    await container.read(editorControllerProvider(editorArgs).future);
    return container.read(editorControllerProvider(editorArgs).notifier);
  }

  EditorState stateOf([EditorArgs editorArgs = args]) =>
      container.read(editorControllerProvider(editorArgs)).requireValue;

  test(
    'a new page starts blank on the requested day and is not saved',
    () async {
      await openEditor(
        EditorArgs(id: 'entry-1', newEntryDate: DateTime(2026, 12, 18)),
      );

      final state = stateOf();
      expect(state.entry.entryDate, DateTime(2026, 12, 18));
      expect(state.entry.blocks.single, isA<ParagraphBlock>());
      expect(state.status, SaveStatus.idle);
      expect(await repo.getEntry('entry-1'), isNull);
    },
  );

  test('saves automatically after the user stops typing', () async {
    final editor = await openEditor();
    editor.setTitle('Lazy Sunday');

    expect(stateOf().status, SaveStatus.pending);
    expect(
      await repo.getEntry('entry-1'),
      isNull,
      reason: 'not before the delay',
    );

    await waitForAutosave();
    expect((await repo.getEntry('entry-1'))?.title, 'Lazy Sunday');
    expect(stateOf().status, SaveStatus.saved);
  });

  test('quick typing is saved once, with the final text', () async {
    final editor = await openEditor();
    final paragraph = stateOf().entry.blocks.single as ParagraphBlock;
    for (final text in ['W', 'We', 'Wen', 'Went', 'Went out']) {
      editor.updateBlock(paragraph.copyWith(text: text));
      await Future<void>.delayed(delay ~/ 4);
    }
    // Still typing: the timer keeps restarting.
    expect(await repo.getEntry('entry-1'), isNull);

    await waitForAutosave();
    final saved = (await repo.getEntry('entry-1'))!;
    expect(saved.bodyText, 'Went out');
  });

  test('save() writes straight away without waiting for the timer', () async {
    final editor = await openEditor();
    editor.setMood(4);
    await editor.save();

    expect((await repo.getEntry('entry-1'))?.mood, 4);
  });

  test('loads an existing entry and edits it', () async {
    final first = await openEditor();
    first.setTitle('Draft');
    await first.save();

    // Open the same entry in a fresh container, like reopening the app.
    final other = ProviderContainer(
      overrides: [
        ...testOverrides(db),
        autosaveDelayProvider.overrideWithValue(delay),
      ],
    );
    addTearDown(other.dispose);
    other.listen(editorControllerProvider(args), (_, _) {});
    final state = await other.read(editorControllerProvider(args).future);
    expect(state.entry.title, 'Draft');
    expect(state.status, SaveStatus.saved);
  });

  test('a page that was emptied is removed when the editor closes', () async {
    final editor = await openEditor();
    editor.setTitle('Oops');
    await editor.save();
    editor.setTitle('');
    await editor.close();

    expect((await repo.getEntry('entry-1'))?.deletedAt, isNotNull);
    expect(await repo.watchAll().first, isEmpty);
  });

  test('pending changes are saved when the editor is disposed', () async {
    final sub = container.listen(editorControllerProvider(args), (_, _) {});
    await container.read(editorControllerProvider(args).future);
    container
        .read(editorControllerProvider(args).notifier)
        .setTitle('Last words');

    // The screen goes away before the autosave timer fires.
    sub.close();
    await Future<void>.delayed(Duration.zero);
    await waitForAutosave();

    expect((await repo.getEntry('entry-1'))?.title, 'Last words');
  });

  test('adds, moves and removes blocks', () async {
    final editor = await openEditor();
    final first = stateOf().entry.blocks.single;
    final heading = HeadingBlock.empty();
    final divider = DividerBlock.create();

    editor.insertBlock(divider);
    editor.insertBlock(heading, afterId: first.id);
    expect(stateOf().entry.blocks.map((b) => b.id), [
      first.id,
      heading.id,
      divider.id,
    ]);

    editor.moveBlock(divider.id, -1);
    expect(stateOf().entry.blocks.map((b) => b.id), [
      first.id,
      divider.id,
      heading.id,
    ]);

    editor.moveBlock(first.id, -1); // already at the top: no change
    expect(stateOf().entry.blocks.first.id, first.id);

    editor.removeBlock(first.id);
    editor.removeBlock(divider.id);
    editor.removeBlock(heading.id);
    // The page always keeps a paragraph to type in.
    expect(stateOf().entry.blocks.single, isA<ParagraphBlock>());
  });

  test('delete() turns the page into a tombstone', () async {
    final editor = await openEditor();
    editor.setTitle('Delete me');
    await editor.save();
    await editor.delete();

    expect((await repo.getEntry('entry-1'))?.deletedAt, isNotNull);
  });
}
