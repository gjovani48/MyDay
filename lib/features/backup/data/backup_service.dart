import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart';

import '../../../app/app_info.dart';
import '../../../core/database/app_database.dart';
import '../../../core/utils/dates.dart';
import '../../entries/data/entry.dart';
import '../../entries/data/entry_repository.dart';
import '../../entries/data/photo_repository.dart';

/// The file isn't a MyDay backup, or is damaged.
class BackupFormatException implements Exception {
  const BackupFormatException(this.reason);

  final String reason;

  @override
  String toString() => 'BackupFormatException: $reason';
}

/// What a backup file holds, read from its manifest.
class BackupSummary {
  const BackupSummary({required this.exportedAt, required this.entries, required this.photos});

  final DateTime exportedAt;
  final int entries;
  final int photos;
}

/// What an import changed.
class ImportResult {
  const ImportResult({required this.added, required this.updated, required this.unchanged});

  /// Pages that weren't on this phone.
  final int added;

  /// Pages that were, but the backup's version was newer.
  final int updated;

  /// Pages kept as they were, because this phone's version is as new or newer.
  final int unchanged;
}

/// Makes and reads `.myday` backup files: a zip of `manifest.json`,
/// `entries.json`, `photos.json` and the photo files in `photos/`.
///
/// Importing merges by page id: a page from the file replaces the one on the
/// phone only if it was changed more recently, so nothing newer is lost.
class BackupService {
  BackupService(
    this._db, {
    required this._documentsDir,
    required this._tempDir,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _entries = EntryRepository(_db);

  final AppDatabase _db;
  final Future<Directory> Function() _documentsDir;
  final Future<Directory> Function() _tempDir;
  final DateTime Function() _clock;
  final EntryRepository _entries;

  static const _format = 'myday-backup';
  static const _version = 1;

  /// Photos bigger than this inside a backup are treated as damage.
  static const _maxPhotoBytes = 64 * 1024 * 1024;
  static final _idPattern = RegExp(r'^[0-9A-Za-z-]{1,64}$');

  /// Writes a backup of every page and its photos, and returns the file. It
  /// replaces the previous backup in the temporary folder.
  Future<File> export() async {
    final now = _clock();
    final entries = await _entries.allLive();
    final ids = {for (final e in entries) e.id};
    final photos = await (_db.select(_db.photos)..where((p) => p.entryId.isIn(ids))).get();
    final documents = await _documentsDir();

    final files = <(String, String)>[];
    final photoJson = <Map<String, dynamic>>[];
    for (final photo in photos) {
      final file = PhotoRepository.fileIn(documents, photo.id);
      if (!file.existsSync()) continue;
      files.add((file.path, PhotoRepository.relativePath(photo.id)));
      final original = File('${documents.path}/${PhotoRepository.originalRelativePath(photo.id)}');
      final hasOriginal = original.existsSync();
      if (hasOriginal) files.add((original.path, PhotoRepository.originalRelativePath(photo.id)));
      photoJson.add({
        'id': photo.id,
        'entryId': photo.entryId,
        'width': photo.width,
        'height': photo.height,
        'caption': photo.caption,
        'altText': photo.altText,
        'hasOriginal': hasOriginal,
      });
    }

    final manifest = {
      'format': _format,
      'version': _version,
      'appVersion': appVersion,
      'exportedAt': now.toUtc().toIso8601String(),
      'entries': entries.length,
      'photos': photoJson.length,
    };
    final folder = Directory('${(await _tempDir()).path}/backup');
    if (folder.existsSync()) await folder.delete(recursive: true);
    await folder.create(recursive: true);
    final path = '${folder.path}/MyDay backup ${toDayKey(now)}.myday';
    final json = {
      'manifest.json': jsonEncode(manifest),
      'entries.json': jsonEncode([for (final e in entries) e.toJson()]),
      'photos.json': jsonEncode(photoJson),
    };
    // Zipping many photos takes a while: do it away from the screen's thread.
    await Isolate.run(() => _writeZip(path, json, files));
    return File(path);
  }

  static void _writeZip(String path, Map<String, String> json, List<(String, String)> files) {
    final zip = ZipFileEncoder()..create(path);
    try {
      for (final MapEntry(:key, :value) in json.entries) {
        zip.addArchiveFile(ArchiveFile.string(key, value));
      }
      // Photos are JPEGs, already compressed: store them as they are.
      for (final (source, name) in files) {
        zip.addFileSync(File(source), name, ZipFileEncoder.store);
      }
    } finally {
      zip.closeSync();
    }
  }

  /// Reads the manifest of the backup at [path], to show before importing.
  Future<BackupSummary> inspect(String path) => _read(path, (archive) {
    final manifest = _manifest(archive);
    return BackupSummary(
      exportedAt: DateTime.parse(manifest['exportedAt'] as String).toLocal(),
      entries: (manifest['entries'] as num).toInt(),
      photos: (manifest['photos'] as num).toInt(),
    );
  });

  /// Adds the pages in the backup at [path] that are new or newer.
  Future<ImportResult> import(String path) => _read(path, (archive) async {
    _manifest(archive);
    final entries = [
      for (final json in _jsonList(archive, 'entries.json'))
        _parse(() => Entry.fromJson(json), 'a page'),
    ];
    for (final e in entries) {
      if (!_idPattern.hasMatch(e.id)) throw const BackupFormatException('bad page id');
    }
    final photos = _jsonList(archive, 'photos.json');

    final local = await _entries.updatedTimes();
    final changed = <Entry>[];
    var added = 0, updated = 0;
    for (final entry in entries) {
      final mine = local[entry.id];
      // Times are compared to the second: the database keeps no more.
      if (mine != null && !_seconds(entry.updatedAt).isAfter(_seconds(mine))) continue;
      mine == null ? added++ : updated++;
      changed.add(entry);
    }

    // Copy the photos of changed pages that aren't on this phone yet.
    final changedIds = {for (final e in changed) e.id};
    final existing = {
      for (final row in await (_db.selectOnly(_db.photos)..addColumns([_db.photos.id])).get())
        row.read(_db.photos.id)!,
    };
    final documents = await _documentsDir();
    await Directory('${documents.path}/photos').create(recursive: true);
    final newPhotos = <PhotosCompanion>[];
    for (final json in photos) {
      final id = json['id'];
      final entryId = json['entryId'];
      if (id is! String || !_idPattern.hasMatch(id) || !changedIds.contains(entryId)) continue;
      if (existing.contains(id) || !existing.add(id)) continue;
      final bytes = _photoBytes(archive, PhotoRepository.relativePath(id));
      if (bytes == null) continue; // A missing photo shows as an empty box.
      await PhotoRepository.fileIn(documents, id).writeAsBytes(bytes, flush: true);
      if (json['hasOriginal'] == true) {
        final original = _photoBytes(archive, PhotoRepository.originalRelativePath(id));
        if (original != null) {
          await File('${documents.path}/${PhotoRepository.originalRelativePath(id)}')
              .writeAsBytes(original, flush: true);
        }
      }
      newPhotos.add(
        _parse(
          () => PhotosCompanion.insert(
            id: id,
            entryId: entryId as String,
            localPath: PhotoRepository.relativePath(id),
            width: (json['width'] as num).toInt(),
            height: (json['height'] as num).toInt(),
            caption: Value(json['caption'] as String? ?? ''),
            altText: Value(json['altText'] as String? ?? ''),
          ),
          'a photo',
        ),
      );
    }

    await _db.transaction(() async {
      await _db.batch((b) => b.insertAll(_db.photos, newPhotos, mode: InsertMode.insertOrIgnore));
      for (final entry in changed) {
        await _entries.saveEntry(entry);
      }
    });
    return ImportResult(added: added, updated: updated, unchanged: entries.length - changed.length);
  });

  /// Opens the zip at [path], runs [use] and closes it, turning anything
  /// unreadable into a [BackupFormatException].
  Future<T> _read<T>(String path, FutureOr<T> Function(Archive) use) async {
    InputFileStream? input;
    Archive? archive;
    try {
      input = InputFileStream(path);
      archive = ZipDecoder().decodeStream(input);
    } catch (_) {
      input?.closeSync();
      throw const BackupFormatException('not a zip file');
    }
    try {
      return await use(archive);
    } on BackupFormatException {
      rethrow;
    } on FormatException {
      throw const BackupFormatException('damaged JSON');
    } on TypeError {
      throw const BackupFormatException('unexpected JSON');
    } finally {
      archive.clearSync();
      input.closeSync();
    }
  }

  Map<String, dynamic> _manifest(Archive archive) {
    final manifest = _json(archive, 'manifest.json');
    if (manifest is! Map || manifest['format'] != _format) {
      throw const BackupFormatException('no MyDay manifest');
    }
    if ((manifest['version'] as num? ?? 0) > _version) {
      throw const BackupFormatException('made by a newer version of MyDay');
    }
    return manifest.cast<String, dynamic>();
  }

  List<Map<String, dynamic>> _jsonList(Archive archive, String name) {
    final list = _json(archive, name);
    if (list is! List) throw BackupFormatException('$name is not a list');
    return [for (final item in list) (item as Map).cast<String, dynamic>()];
  }

  Object? _json(Archive archive, String name) {
    final file = archive.find(name);
    final bytes = file?.readBytes();
    if (bytes == null) throw BackupFormatException('$name is missing');
    return jsonDecode(utf8.decode(bytes));
  }

  Uint8List? _photoBytes(Archive archive, String name) {
    final file = archive.find(name);
    if (file == null || !file.isFile || file.size > _maxPhotoBytes) return null;
    return file.readBytes();
  }

  static T _parse<T>(T Function() read, String what) {
    try {
      return read();
    } catch (_) {
      throw BackupFormatException('$what could not be read');
    }
  }

  static DateTime _seconds(DateTime t) =>
      DateTime.fromMillisecondsSinceEpoch(t.millisecondsSinceEpoch ~/ 1000 * 1000);
}
