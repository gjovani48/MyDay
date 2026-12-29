import 'dart:convert';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/sync/sync_queue.dart';
import '../../../core/utils/dates.dart';
import 'blocks.dart';
import 'entry.dart';
import 'entry_style.dart';

/// Filters for [EntryRepository.search].
class EntrySearch {
  const EntrySearch({this.text = '', this.mood, this.month});

  final String text;
  final int? mood;

  /// Any day in the month to filter by; only year and month are used.
  final DateTime? month;

  bool get isEmpty => text.trim().isEmpty && mood == null && month == null;

  @override
  bool operator ==(Object other) =>
      other is EntrySearch &&
      other.text == text &&
      other.mood == mood &&
      other.month?.year == month?.year &&
      other.month?.month == month?.month;

  @override
  int get hashCode => Object.hash(text, mood, month?.year, month?.month);
}

/// Reads and writes diary entries in the local database. The screens only
/// talk to this class, never to drift directly.
class EntryRepository {
  EntryRepository(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _clock;

  /// Every save and delete is added here for cloud backup.
  late final queue = SyncQueueStore(_db, _clock);

  /// Live entries, newest day first.
  SimpleSelectStatement<$EntriesTable, EntryRow> _liveEntries() {
    return _db.select(_db.entries)
      ..where((e) => e.deletedAt.isNull())
      ..orderBy([(e) => OrderingTerm.desc(e.entryDate), (e) => OrderingTerm.desc(e.createdAt)]);
  }

  /// Every entry, newest first. Updates whenever an entry changes.
  Stream<List<Entry>> watchAll() => _liveEntries().map(_fromRow).watch();

  /// The newest [limit] entries.
  Stream<List<Entry>> watchRecent({int limit = 20}) =>
      (_liveEntries()..limit(limit)).map(_fromRow).watch();

  /// Entries whose day falls in [year]/[month].
  Stream<List<Entry>> watchMonth(int year, int month) {
    final prefix = '${toMonthKey(year, month)}-%';
    return (_liveEntries()..where((e) => e.entryDate.like(prefix))).map(_fromRow).watch();
  }

  /// Entries from [first] to [last], both days included.
  Stream<List<Entry>> watchDays(DateTime first, DateTime last) =>
      (_liveEntries()..where((e) => e.entryDate.isBetweenValues(toDayKey(first), toDayKey(last))))
          .map(_fromRow)
          .watch();

  /// The templates of the newest pages, newest first, each once: the
  /// "Recently used" row in the template picker. Blank pages and deleted
  /// pages don't count.
  Stream<List<String>> watchRecentTemplateIds({int limit = 4}) {
    final e = _db.entries;
    final query = _db.selectOnly(e)
      ..addColumns([e.templateId])
      ..where(e.deletedAt.isNull() & e.templateId.isNotNull())
      ..orderBy([OrderingTerm.desc(e.createdAt)])
      // Enough recent pages to find [limit] different templates in practice.
      ..limit(200);
    return query
        .map((row) => row.read(e.templateId)!)
        .watch()
        .map((ids) => ids.toSet().take(limit).toList());
  }

  /// Each page's number in the diary, oldest first, like a bound book.
  Stream<Map<String, int>> watchPageNumbers() {
    final e = _db.entries;
    final query = _db.selectOnly(e)
      ..addColumns([e.id])
      ..where(e.deletedAt.isNull())
      ..orderBy([OrderingTerm.asc(e.entryDate), OrderingTerm.asc(e.createdAt)]);
    return query
        .map((row) => row.read(e.id)!)
        .watch()
        .map((ids) => {for (final (i, id) in ids.indexed) id: i + 1});
  }

  /// The distinct days that have at least one entry (for the streak).
  Stream<List<DateTime>> watchWrittenDays() {
    final query = _db.selectOnly(_db.entries, distinct: true)
      ..addColumns([_db.entries.entryDate])
      ..where(_db.entries.deletedAt.isNull());
    return query.map((row) => fromDayKey(row.read(_db.entries.entryDate)!)).watch();
  }

  /// Entries matching [search], newest first.
  Stream<List<Entry>> search(EntrySearch search) {
    final query = _liveEntries();
    final words = search.text.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
    // Every word must appear somewhere on the page, in any order.
    for (final word in words) {
      query.where((e) => e.searchText.like('%${_escapeLike(word)}%', escapeChar: r'\'));
    }
    if (search.mood case final mood?) {
      query.where((e) => e.mood.equals(mood));
    }
    if (search.month case final month?) {
      final prefix = '${toMonthKey(month.year, month.month)}-%';
      query.where((e) => e.entryDate.like(prefix));
    }
    return query.map(_fromRow).watch();
  }

  /// Every page that isn't deleted, oldest first (for backup files).
  Future<List<Entry>> allLive() =>
      (_liveEntries()..orderBy([(e) => OrderingTerm.asc(e.entryDate)])).map(_fromRow).get();

  /// When each page, deleted ones included, was last changed.
  Future<Map<String, DateTime>> updatedTimes() async {
    final e = _db.entries;
    final rows = await (_db.selectOnly(e)..addColumns([e.id, e.updatedAt])).get();
    return {for (final r in rows) r.read(e.id)!: r.read(e.updatedAt)!};
  }

  Future<Entry?> getEntry(String id) async {
    final row = await (_db.select(_db.entries)..where((e) => e.id.equals(id))).getSingleOrNull();
    return row == null ? null : _fromRow(row);
  }

  /// Inserts or replaces [entry], copies photo captions to their rows, and
  /// queues it for backup.
  Future<void> saveEntry(Entry entry) => _db.transaction(() async {
    await _db.into(_db.entries).insertOnConflictUpdate(_toCompanion(entry));
    await queue.addEntry(entry.id);
    for (final block in entry.blocks.whereType<PhotoBlock>().where((b) => b.hasPhoto)) {
      await (_db.update(_db.photos)..where((p) => p.id.equals(block.photoId))).write(
        PhotosCompanion(caption: Value(block.caption)),
      );
    }
  });

  /// Marks the entry deleted. The row stays as a tombstone so the deletion
  /// can sync to other devices; it's purged after 30 days.
  Future<void> deleteEntry(String id) => _db.transaction(() async {
    final now = _clock();
    await (_db.update(_db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(deletedAt: Value(now), updatedAt: Value(now)),
    );
    await queue.addEntry(id);
  });

  /// Brings back a page removed with [deleteEntry] (Undo), and queues it so
  /// the cloud gets it back too. Its time is set after the deletion's, so
  /// every phone takes the restored page over the deleted one.
  Future<void> restoreEntry(String id) => _db.transaction(() async {
    final row = await (_db.select(_db.entries)..where((e) => e.id.equals(id))).getSingleOrNull();
    final deletedAt = row?.deletedAt;
    if (deletedAt == null) return;
    final now = _clock();
    // Times are compared to the second, so be at least a second later.
    final later = deletedAt.add(const Duration(seconds: 1));
    await (_db.update(_db.entries)..where((e) => e.id.equals(id))).write(
      EntriesCompanion(
        deletedAt: const Value(null),
        updatedAt: Value(now.isBefore(later) ? later : now),
      ),
    );
    await queue.addEntry(id);
  });

  /// Keeps the cloud's copy of each page where it is newer than this phone's
  /// (compared to the second, as the database stores times). Pages the cloud
  /// already has at least as new leave the backup queue. Nothing is queued,
  /// so restored pages aren't sent straight back. Returns how many changed.
  Future<int> applyFromCloud(List<Entry> cloud) => _db.transaction(() async {
    if (cloud.isEmpty) return 0;
    final e = _db.entries;
    final rows =
        await (_db.selectOnly(e)
              ..addColumns([e.id, e.updatedAt])
              ..where(e.id.isIn(cloud.map((c) => c.id))))
            .get();
    final local = {for (final r in rows) r.read(e.id)!: r.read(e.updatedAt)!};
    var changed = 0;
    for (final entry in cloud) {
      final mine = local[entry.id];
      final theirs = _seconds(entry.updatedAt);
      if (mine == null || theirs > _seconds(mine)) {
        await _db.into(_db.entries).insertOnConflictUpdate(_toCompanion(entry));
        changed++;
      }
      if (mine == null || theirs >= _seconds(mine)) await queue.removeEntry(entry.id);
    }
    return changed;
  });

  static int _seconds(DateTime t) => t.millisecondsSinceEpoch ~/ 1000;

  /// Removes tombstones older than 30 days for good.
  Future<int> purgeDeleted() {
    final cutoff = _clock().subtract(const Duration(days: 30));
    return (_db.delete(_db.entries)..where((e) => e.deletedAt.isSmallerThanValue(cutoff))).go();
  }

  static String _escapeLike(String s) =>
      s.replaceAll(r'\', r'\\').replaceAll('%', r'\%').replaceAll('_', r'\_');

  static String searchTextFor(Entry entry) => '${entry.title}\n${entry.bodyText}'.toLowerCase();

  EntriesCompanion _toCompanion(Entry e) => EntriesCompanion.insert(
    id: e.id,
    entryDate: toDayKey(e.entryDate),
    title: Value(e.title),
    mood: Value(e.mood),
    templateId: Value(e.templateId),
    style: jsonEncode(e.style.toJson()),
    coverPhotoId: Value(e.coverPhotoId),
    blocks: jsonEncode([for (final b in e.blocks) b.toJson()]),
    searchText: Value(searchTextFor(e)),
    createdAt: e.createdAt,
    updatedAt: e.updatedAt,
    deletedAt: Value(e.deletedAt),
  );

  static Entry _fromRow(EntryRow row) => Entry(
    id: row.id,
    entryDate: fromDayKey(row.entryDate),
    title: row.title,
    mood: row.mood,
    templateId: row.templateId,
    style: EntryStyle.fromJson((jsonDecode(row.style) as Map).cast<String, dynamic>()),
    coverPhotoId: row.coverPhotoId,
    blocks: [
      for (final b in jsonDecode(row.blocks) as List)
        Block.fromJson((b as Map).cast<String, dynamic>()),
    ],
    createdAt: row.createdAt,
    updatedAt: row.updatedAt,
    deletedAt: row.deletedAt,
  );
}
