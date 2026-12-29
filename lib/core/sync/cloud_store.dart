import '../../features/account/data/auth_service.dart';
import '../../features/entries/data/entry.dart';

/// A page as the cloud has it, with the server's time of its last write.
class CloudEntry {
  const CloudEntry(this.entry, this.serverUpdatedAt);

  final Entry entry;
  final DateTime serverUpdatedAt;
}

/// Where the last download stopped: the server time and id of the last page
/// read. Pages are read in that order, so the next run asks for what came
/// after it.
class SyncCursor {
  const SyncCursor(this.time, this.id);

  final DateTime time;
  final String id;

  String encode() => '${time.toUtc().toIso8601String()}|$id';

  static SyncCursor? decode(String? text) {
    final parts = text?.split('|');
    if (parts == null || parts.length != 2) return null;
    final time = DateTime.tryParse(parts[0]);
    return time == null ? null : SyncCursor(time, parts[1]);
  }
}

/// The cloud copy of one person's diary. Firestore in the app, an in-memory
/// fake in tests.
abstract class CloudStore {
  /// Writes these pages (deleted ones included, as tombstones).
  Future<void> putEntries(String uid, List<Entry> entries);

  /// Up to [limit] pages written after [after] (all pages when null), in the
  /// order they were written.
  Future<List<CloudEntry>> changesSince(String uid, SyncCursor? after, {required int limit});

  /// Saves the person's name and provider and marks a backup as done now.
  Future<void> putProfile(Account account);

  /// Deletes everything kept for [uid]: pages, photo details and profile.
  Future<void> deleteAll(String uid);
}
