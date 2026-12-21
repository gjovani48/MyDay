import 'dart:convert';
import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myday/app/app_info.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/backup/data/backup_service.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/entry_style.dart';
import 'package:myday/features/entries/data/photo_repository.dart';

import '../../helpers/test_app.dart';

/// One phone: a database and a documents folder.
class Phone {
  Phone(this.root) : db = memoryDatabase();

  final Directory root;
  final AppDatabase db;
  late final documents = Directory('${root.path}/docs')..createSync(recursive: true);
  late final entries = EntryRepository(db);
  late final backup = BackupService(
    db,
    documentsDir: () async => documents,
    tempDir: () async => Directory('${root.path}/tmp')..createSync(recursive: true),
    clock: () => testNow,
  );

  Future<void> addPhoto(String id, String entryId, List<int> bytes, {bool original = false}) async {
    Directory('${documents.path}/photos').createSync(recursive: true);
    PhotoRepository.fileIn(documents, id).writeAsBytesSync(bytes);
    if (original) {
      File('${documents.path}/${PhotoRepository.originalRelativePath(id)}').writeAsBytesSync([9]);
    }
    await db
        .into(db.photos)
        .insert(
          PhotosCompanion.insert(
            id: id,
            entryId: entryId,
            localPath: PhotoRepository.relativePath(id),
            width: 4,
            height: 3,
          ),
        );
  }
}

Entry page(String id, {String title = 'Sunday', DateTime? updated, String? cover}) => Entry(
  id: id,
  entryDate: DateTime(2026, 12, 20),
  createdAt: DateTime(2026, 12, 20, 9),
  updatedAt: updated ?? DateTime(2026, 12, 20, 10),
  title: title,
  mood: 4,
  templateId: 'golden-hour',
  coverPhotoId: cover,
  style: const EntryStyle(fontSize: 20),
  blocks: [
    const ParagraphBlock(id: 'p', text: 'We walked to the sea.'),
    const ChecklistBlock(
      id: 'c',
      items: [ChecklistItem(id: 'i', text: 'Swim', checked: true)],
    ),
  ],
);

void main() {
  late Directory root;
  late Phone a, b;

  setUp(() {
    root = Directory.systemTemp.createTempSync('backup_test');
    a = Phone(Directory('${root.path}/a'));
    b = Phone(Directory('${root.path}/b'));
  });
  tearDown(() async {
    await a.db.close();
    await b.db.close();
    root.deleteSync(recursive: true);
  });

  test('a backup moves pages and photos to another phone', () async {
    await a.entries.saveEntry(page('one', cover: 'photo-1'));
    await a.entries.saveEntry(page('two', title: 'Monday'));
    await a.entries.saveEntry(page('gone'));
    await a.entries.deleteEntry('gone');
    await a.addPhoto('photo-1', 'one', [1, 2, 3], original: true);

    final file = await a.backup.export();
    expect(file.path, endsWith('MyDay backup 2026-12-20.myday'));

    final summary = await b.backup.inspect(file.path);
    expect((summary.entries, summary.photos), (2, 1));
    expect(summary.exportedAt, testNow);

    final result = await b.backup.import(file.path);
    expect((result.added, result.updated, result.unchanged), (2, 0, 0));
    final one = (await b.entries.getEntry('one'))!;
    expect(jsonEncode(one.toJson()), jsonEncode(page('one', cover: 'photo-1').toJson()));
    expect(await b.entries.getEntry('gone'), isNull);
    expect(PhotoRepository.fileIn(b.documents, 'photo-1').readAsBytesSync(), [1, 2, 3]);
    final original = File('${b.documents.path}/${PhotoRepository.originalRelativePath('photo-1')}');
    expect(original.readAsBytesSync(), [9]);
    final photo = await b.db.select(b.db.photos).getSingle();
    expect((photo.entryId, photo.width, photo.height), ('one', 4, 3));

    // Search works on imported pages.
    expect(await b.entries.search(const EntrySearch(text: 'sea')).first, hasLength(2));

    // Importing again changes nothing.
    final again = await b.backup.import(file.path);
    expect((again.added, again.updated, again.unchanged), (0, 0, 2));
  });

  test('the newer version of a page wins', () async {
    await a.entries.saveEntry(
      page('old-there', title: 'From backup', updated: DateTime(2026, 12, 1)),
    );
    await a.entries.saveEntry(
      page('new-there', title: 'From backup', updated: DateTime(2026, 12, 9)),
    );
    await a.entries.saveEntry(
      page('deleted-here', title: 'From backup', updated: DateTime(2026, 12, 2)),
    );
    final file = await a.backup.export();

    await b.entries.saveEntry(page('old-there', title: 'Mine', updated: DateTime(2026, 12, 5)));
    await b.entries.saveEntry(page('new-there', title: 'Mine', updated: DateTime(2026, 12, 5)));
    await b.entries.saveEntry(page('deleted-here', updated: DateTime(2026, 12, 1)));
    await EntryRepository(b.db, clock: () => DateTime(2026, 12, 3)).deleteEntry('deleted-here');

    final result = await b.backup.import(file.path);
    expect((result.added, result.updated, result.unchanged), (0, 1, 2));
    expect((await b.entries.getEntry('old-there'))!.title, 'Mine');
    expect((await b.entries.getEntry('new-there'))!.title, 'From backup');
    expect((await b.entries.getEntry('deleted-here'))!.deletedAt, isNotNull);
  });

  test('an updated page gets its new photos', () async {
    await a.entries.saveEntry(page('one', cover: 'new-photo', updated: DateTime(2026, 12, 9)));
    await a.addPhoto('new-photo', 'one', [5]);
    final file = await a.backup.export();
    await b.entries.saveEntry(page('one', updated: DateTime(2026, 12, 1)));

    await b.backup.import(file.path);
    expect((await b.entries.getEntry('one'))!.coverPhotoId, 'new-photo');
    expect(PhotoRepository.fileIn(b.documents, 'new-photo').readAsBytesSync(), [5]);
  });

  group('files that are not backups are refused', () {
    Future<String> zip(Map<String, String> files) async {
      final path = '${root.path}/test.myday';
      final archive = Archive();
      for (final MapEntry(:key, :value) in files.entries) {
        archive.add(ArchiveFile.string(key, value));
      }
      File(path).writeAsBytesSync(ZipEncoder().encodeBytes(archive));
      return path;
    }

    final manifest = jsonEncode({
      'format': 'myday-backup',
      'version': 1,
      'exportedAt': '2026-12-20T09:00:00Z',
      'entries': 1,
      'photos': 0,
    });

    for (final (name, make) in <(String, Future<String> Function())>[
      ('a photo', () async => (File('${root.path}/x.jpg')..writeAsBytesSync([1, 2, 3])).path),
      ('a zip without a manifest', () => zip({'entries.json': '[]'})),
      ('another app\'s zip', () => zip({'manifest.json': '{"format":"other"}'})),
      (
        'a newer format',
        () => zip({'manifest.json': manifest.replaceFirst('"version":1', '"version":2')}),
      ),
      (
        'damaged JSON',
        () => zip({'manifest.json': manifest, 'entries.json': '[{', 'photos.json': '[]'}),
      ),
      (
        'a page without an id',
        () => zip({
          'manifest.json': manifest,
          'entries.json': '[{"title":"x"}]',
          'photos.json': '[]',
        }),
      ),
      (
        'a page id that is a path',
        () async {
          final json = page('../../etc').toJson();
          return zip({
            'manifest.json': manifest,
            'entries.json': jsonEncode([json]),
            'photos.json': '[]',
          });
        },
      ),
    ]) {
      test(name, () async {
        final path = await make();
        await expectLater(() async {
          await b.backup.inspect(path);
          await b.backup.import(path);
        }, throwsA(isA<BackupFormatException>()));
        expect(await b.db.select(b.db.entries).get(), isEmpty);
      });
    }

    test('photo names cannot point outside the photos folder', () async {
      final path = await zip({
        'manifest.json': manifest,
        'entries.json': jsonEncode([page('one').toJson()]),
        'photos.json': jsonEncode([
          {'id': '../../evil', 'entryId': 'one', 'width': 1, 'height': 1},
        ]),
        'photos/../../evil.jpg': 'x',
      });
      final result = await b.backup.import(path);
      expect(result.added, 1);
      expect(await b.db.select(b.db.photos).get(), isEmpty);
      expect(File('${b.root.path}/evil.jpg').existsSync(), isFalse);
    });
  });

  test('the app version matches pubspec.yaml', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final version = RegExp(r'^version: ([^+\s]+)', multiLine: true).firstMatch(pubspec)!.group(1);
    expect(appVersion, version);
  });
}
