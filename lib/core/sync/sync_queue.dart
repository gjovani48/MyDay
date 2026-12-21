import 'package:drift/drift.dart';

import '../database/app_database.dart';

/// One page waiting to be sent to the cloud.
class QueuedEntry {
  const QueuedEntry({required this.rowId, required this.entryId});

  /// The queue row. A new edit makes a new row, so finishing an upload only
  /// removes the rows it read, never a newer edit.
  final int rowId;
  final String entryId;
}

/// Changes waiting to be backed up (the `sync_queue` table). Every save adds
/// to it, signed in or not, with at most one row per page.
class SyncQueueStore {
  SyncQueueStore(this._db, this._clock);

  final AppDatabase _db;
  final DateTime Function() _clock;

  static const _entry = 'entry';

  /// Marks a page as changed. Call inside the save's transaction.
  Future<void> addEntry(String entryId) async {
    await (_db.delete(
      _db.syncQueue,
    )..where((q) => q.kind.equals(_entry) & q.recordId.equals(entryId))).go();
    await _db
        .into(_db.syncQueue)
        .insert(
          SyncQueueCompanion.insert(
            kind: _entry,
            recordId: entryId,
            action: 'upsert',
            nextTryAt: _clock(),
          ),
        );
  }

  /// Queues every page, deleted ones included (after signing in).
  Future<void> addAllEntries() => _db.transaction(() async {
    final ids = await (_db.selectOnly(
      _db.entries,
    )..addColumns([_db.entries.id])).map((r) => r.read(_db.entries.id)!).get();
    for (final id in ids) {
      await addEntry(id);
    }
  });

  /// Pages waiting, oldest change first.
  Future<List<QueuedEntry>> entries() =>
      (_db.select(_db.syncQueue)
            ..where((q) => q.kind.equals(_entry))
            ..orderBy([(q) => OrderingTerm.asc(q.id)]))
          .map((r) => QueuedEntry(rowId: r.id, entryId: r.recordId))
          .get();

  /// The newest row's id. It grows with every save, even of a page that was
  /// already waiting, so it can tell the worker "something was just edited".
  Stream<int> watchLatest() {
    final latest = _db.syncQueue.id.max();
    return (_db.selectOnly(
      _db.syncQueue,
    )..addColumns([latest])).map((r) => r.read(latest) ?? 0).watchSingle();
  }

  /// Removes rows that were sent.
  Future<void> remove(Iterable<int> rowIds) =>
      (_db.delete(_db.syncQueue)..where((q) => q.id.isIn(rowIds))).go();

  /// Drops a page from the queue: the cloud already has this or a newer copy.
  Future<void> removeEntry(String entryId) => (_db.delete(
    _db.syncQueue,
  )..where((q) => q.kind.equals(_entry) & q.recordId.equals(entryId))).go();

  /// Counts a failed try on these rows.
  Future<void> markFailed(Iterable<int> rowIds) async {
    if (rowIds.isEmpty) return;
    await _db.customUpdate(
      'UPDATE sync_queue SET attempts = attempts + 1 WHERE id IN (${rowIds.join(',')})',
      updates: {_db.syncQueue},
    );
  }
}
