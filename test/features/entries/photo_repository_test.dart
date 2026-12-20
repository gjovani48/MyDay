import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';
import 'package:myday/features/entries/data/photo_repository.dart';

import '../../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory documents;
  late AppDatabase db;
  late PhotoRepository photos;

  setUp(() {
    documents = Directory.systemTemp.createTempSync('myday_test');
    db = memoryDatabase();
    photos = PhotoRepository(db, () async => documents);
  });

  tearDown(() async {
    await db.close();
    documents.deleteSync(recursive: true);
  });

  test('deleteUnused only touches photos of that page', () async {
    final path = writeTestPhoto(documents, 'a.png');
    final kept = await photos.add(entryId: 'a', sourcePath: path);
    final unused = await photos.add(entryId: 'a', sourcePath: path);
    final other = await photos.add(entryId: 'b', sourcePath: path);

    await photos.deleteUnused('a', {kept});

    expect(PhotoRepository.fileIn(documents, kept).existsSync(), isTrue);
    expect(PhotoRepository.fileIn(documents, unused).existsSync(), isFalse);
    expect(PhotoRepository.fileIn(documents, other).existsSync(), isTrue);
  });

  test('deleteOrphans keeps photos of deleted pages until they are purged', () async {
    var now = testNow;
    final entries = EntryRepository(db, clock: () => now);
    await entries.saveEntry(Entry.blank(id: 'a', date: now, now: now));
    await entries.deleteEntry('a');
    final path = writeTestPhoto(documents, 'a.png');
    final id = await photos.add(entryId: 'a', sourcePath: path);

    await photos.deleteOrphans();
    expect(PhotoRepository.fileIn(documents, id).existsSync(), isTrue);

    now = testNow.add(const Duration(days: 31));
    await entries.purgeDeleted();
    await photos.deleteOrphans();
    expect(PhotoRepository.fileIn(documents, id).existsSync(), isFalse);
  });
}
