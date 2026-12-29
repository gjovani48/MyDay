import 'dart:io';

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
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory documents;
  late AppDatabase db;
  late ProviderContainer container;
  late EntryRepository repo;
  const args = EditorArgs(id: 'entry-1');

  setUp(() {
    documents = Directory.systemTemp.createTempSync('myday_test');
    db = memoryDatabase();
    container = ProviderContainer(
      overrides: [
        ...testOverrides(db, documents: documents),
        autosaveDelayProvider.overrideWithValue(delay),
      ],
    );
    repo = container.read(entryRepositoryProvider);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
    documents.deleteSync(recursive: true);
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

  test('a new page starts blank on the requested day and is not saved', () async {
    await openEditor(EditorArgs(id: 'entry-1', newEntryDate: DateTime(2026, 12, 18)));

    final state = stateOf();
    expect(state.entry.entryDate, DateTime(2026, 12, 18));
    expect(state.entry.blocks.single, isA<ParagraphBlock>());
    expect(state.status, SaveStatus.idle);
    expect(await repo.getEntry('entry-1'), isNull);
  });

  test('saves automatically after the user stops typing', () async {
    final editor = await openEditor();
    editor.setTitle('Lazy Sunday');

    expect(stateOf().status, SaveStatus.pending);
    expect(await repo.getEntry('entry-1'), isNull, reason: 'not before the delay');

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
        ...testOverrides(db, documents: documents),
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
    container.read(editorControllerProvider(args).notifier).setTitle('Last words');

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
    expect(stateOf().entry.blocks.map((b) => b.id), [first.id, heading.id, divider.id]);

    editor.moveBlock(divider.id, -1);
    expect(stateOf().entry.blocks.map((b) => b.id), [first.id, divider.id, heading.id]);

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

  group('templates', () {
    const templateArgs = EditorArgs(id: 'entry-1', templateId: 'gratitude');

    test('a new page starts with the template', () async {
      await openEditor(templateArgs);
      final entry = stateOf(templateArgs).entry;
      expect(entry.templateId, 'gratitude');
      expect(entry.style.font, 'Dancing Script');
      expect(entry.blocks.whereType<PromptBlock>(), hasLength(3));
    });

    test('is not saved if nothing was written', () async {
      final editor = await openEditor(templateArgs);
      editor.setStyle(stateOf(templateArgs).entry.style.copyWith(fontSize: 30));
      await editor.close();
      expect(await repo.getEntry('entry-1'), isNull);
    });

    test('is saved once something is written', () async {
      final editor = await openEditor(templateArgs);
      final prompt = stateOf(templateArgs).entry.blocks.whereType<PromptBlock>().first;
      editor.updateBlock(prompt.copyWith(answer: 'Sunshine'));
      await editor.close();
      expect((await repo.getEntry('entry-1'))?.bodyText, contains('Sunshine'));
    });
  });

  group('photos', () {
    List<String> storedFiles() {
      final dir = Directory('${documents.path}/photos');
      if (!dir.existsSync()) return [];
      return [for (final f in dir.listSync()) f.uri.pathSegments.last]..sort();
    }

    test('go after the chosen block, with a paragraph to carry on in', () async {
      final editor = await openEditor();
      final first = stateOf().entry.blocks.single;
      final path = writeTestPhoto(documents, 'a.png');
      final photo = (path: path, original: path);
      await editor.addPhotos([photo, photo], afterId: first.id);

      final blocks = stateOf().entry.blocks;
      expect(blocks.map((b) => b.type), ['paragraph', 'photo', 'photo', 'paragraph']);
      expect(blocks.first.id, first.id);
      expect(storedFiles(), hasLength(2));
      await editor.save();
    });

    test('a cropped photo keeps its original, to crop again later', () async {
      final editor = await openEditor();
      final original = writeTestPhoto(documents, 'original.png');
      final cropped = writeTestPhoto(documents, 'cropped.png');
      await editor.addPhotos([(path: cropped, original: original)]);
      final block = stateOf().entry.blocks.whereType<PhotoBlock>().single;

      expect(storedFiles(), ['${block.photoId}.jpg', '${block.photoId}_original.jpg']);
      expect(await editor.uncroppedPhotoPath(block.photoId), endsWith('_original.jpg'));

      // Cropping again swaps in a new photo; the old one goes on close.
      final again = await editor.uncroppedPhotoPath(block.photoId);
      await editor.fillPhoto(block.id, (path: cropped, original: again!));
      final recropped = stateOf().entry.blocks.whereType<PhotoBlock>().single;
      expect(recropped.id, block.id);
      expect(recropped.photoId, isNot(block.photoId));
      await editor.close();

      final id = recropped.photoId;
      expect(storedFiles(), ['$id.jpg', '${id}_original.jpg']);
    });

    test('an uncropped photo is its own original', () async {
      final editor = await openEditor();
      final path = writeTestPhoto(documents, 'a.png');
      await editor.addPhotos([(path: path, original: path)]);
      final block = stateOf().entry.blocks.whereType<PhotoBlock>().single;

      expect(storedFiles(), ['${block.photoId}.jpg']);
      expect(await editor.uncroppedPhotoPath(block.photoId), endsWith('${block.photoId}.jpg'));

      // A photo whose file is gone (say, after a reinstall) can't be cropped.
      File('${documents.path}/photos/${block.photoId}.jpg').deleteSync();
      expect(await editor.uncroppedPhotoPath(block.photoId), isNull);
      await editor.save();
    });

    test('replaced covers are deleted when the editor closes', () async {
      final editor = await openEditor();
      final path = writeTestPhoto(documents, 'a.png');
      await editor.setCover(croppedPath: path, originalPath: path);
      await editor.setCover(croppedPath: path, originalPath: path);
      final cover = stateOf().entry.coverPhotoId!;
      expect(await editor.coverOriginalPath(), isNotNull);
      await editor.close();

      expect(storedFiles(), ['$cover.jpg', '${cover}_original.jpg']);
      expect((await repo.getEntry('entry-1'))?.coverPhotoId, cover);
    });

    test('are removed with a page that is thrown away', () async {
      final editor = await openEditor();
      await editor.setBackgroundPhoto(writeTestPhoto(documents, 'a.png'));
      await editor.close();

      expect(await repo.getEntry('entry-1'), isNull);
      expect(storedFiles(), isEmpty);
    });

    test('stay with a deleted page, so Undo brings it back whole', () async {
      final editor = await openEditor();
      final path = writeTestPhoto(documents, 'a.png');
      await editor.addPhotos([(path: path, original: path)]);
      await editor.save();
      final photo = stateOf().entry.blocks.whereType<PhotoBlock>().single;

      await editor.delete();
      await editor.close();
      expect(storedFiles(), ['${photo.photoId}.jpg']);

      await repo.restoreEntry('entry-1');
      final page = await repo.getEntry('entry-1');
      expect(page?.deletedAt, isNull);
      expect(page?.blocks.whereType<PhotoBlock>().single.photoId, photo.photoId);
    });

    test('captions are searchable and copied to the photo', () async {
      final editor = await openEditor();
      final path = writeTestPhoto(documents, 'a.png');
      await editor.addPhotos([(path: path, original: path)]);
      final photo = stateOf().entry.blocks.whereType<PhotoBlock>().single;
      editor.updateBlock(photo.copyWith(caption: 'Lighthouse'));
      await editor.close();

      expect(await repo.search(const EntrySearch(text: 'lighthouse')).first, hasLength(1));
      final row = await db.select(db.photos).getSingle();
      expect((row.caption, row.width, row.height), ('Lighthouse', 1, 1));
      expect(row.localPath, 'photos/${row.id}.jpg');
    });
  });
}
