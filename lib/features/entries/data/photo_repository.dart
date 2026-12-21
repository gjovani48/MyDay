import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/ids.dart';

/// Stores photo files in the app's documents folder and their details in the
/// database. A stored photo never changes: a new crop is a new photo.
class PhotoRepository {
  PhotoRepository(this._db, this._documentsDir);

  final AppDatabase _db;
  final Future<Directory> Function() _documentsDir;

  /// Where a photo lives, relative to the documents folder.
  static String relativePath(String id) => 'photos/$id.jpg';

  /// The uncropped version of a cover or page photo, kept so it can be
  /// repositioned or cropped again.
  static String originalRelativePath(String id) => 'photos/${id}_original.jpg';

  static File fileIn(Directory documents, String id) =>
      File('${documents.path}/${relativePath(id)}');

  /// Copies the photo at [sourcePath] into the app and returns its id.
  Future<String> add({
    required String entryId,
    required String sourcePath,
    String? originalPath,
  }) async {
    final id = newId();
    final documents = await _documentsDir();
    await Directory('${documents.path}/photos').create(recursive: true);
    final file = await File(sourcePath).copy(fileIn(documents, id).path);
    if (originalPath != null) {
      await File(originalPath).copy('${documents.path}/${originalRelativePath(id)}');
    }
    final (width, height) = await _sizeOf(file);
    await _db
        .into(_db.photos)
        .insert(
          PhotosCompanion.insert(
            id: id,
            entryId: entryId,
            localPath: relativePath(id),
            width: width,
            height: height,
          ),
        );
    return id;
  }

  /// The photo as it was before any crop: its original, else the photo
  /// itself. Null if neither file is there any more.
  Future<File?> uncroppedOf(String id) async {
    final original = await originalOf(id);
    if (original != null) return original;
    final file = fileIn(await _documentsDir(), id);
    return await file.exists() ? file : null;
  }

  /// The uncropped file behind a photo, or null if there isn't one.
  Future<File?> originalOf(String id) async {
    final file = File('${(await _documentsDir()).path}/${originalRelativePath(id)}');
    return await file.exists() ? file : null;
  }

  /// Deletes photos of [entryId] that the page no longer uses.
  Future<void> deleteUnused(String entryId, Set<String> usedIds) async {
    final rows = await (_db.select(
      _db.photos,
    )..where((p) => p.entryId.equals(entryId) & p.id.isNotIn(usedIds))).get();
    await _delete([for (final r in rows) r.id]);
  }

  /// Deletes photos whose page isn't in the database at all. Only safe at app
  /// start, when no unsaved page is open.
  Future<void> deleteOrphans() async {
    final entryIds = _db.selectOnly(_db.entries)..addColumns([_db.entries.id]);
    final rows = await (_db.select(
      _db.photos,
    )..where((p) => p.entryId.isNotInQuery(entryIds))).get();
    await _delete([for (final r in rows) r.id]);
  }

  Future<void> _delete(List<String> ids) async {
    if (ids.isEmpty) return;
    await (_db.delete(_db.photos)..where((p) => p.id.isIn(ids))).go();
    final documents = await _documentsDir();
    for (final id in ids) {
      for (final path in [relativePath(id), originalRelativePath(id)]) {
        final file = File('${documents.path}/$path');
        if (await file.exists()) await file.delete();
      }
    }
  }

  /// Reads the size from the file header, without decoding the whole photo.
  static Future<(int, int)> _sizeOf(File file) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(await file.readAsBytes());
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = (descriptor.width, descriptor.height);
    descriptor.dispose();
    buffer.dispose();
    return size;
  }
}
