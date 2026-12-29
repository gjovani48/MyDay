import '../../features/account/data/auth_service.dart';
import '../../features/account/data/profile_repository.dart';
import '../../features/entries/data/entry.dart';
import '../../features/entries/data/entry_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import 'cloud_store.dart';

/// What one backup run did.
class SyncResult {
  const SyncResult({required this.downloaded, required this.uploaded});

  /// Pages that came from the cloud because they were newer there.
  final int downloaded;

  /// Pages sent to the cloud.
  final int uploaded;
}

/// Backs up the diary and restores it. One run first downloads what changed
/// in the cloud (newest `updatedAt` wins per page), then uploads the pages
/// waiting in the queue. The phone's database stays the source of truth: the
/// screens never wait for this.
///
/// Photos are not backed up yet: they need Cloud Storage (Blaze plan).
class SyncService {
  SyncService({
    required this._entries,
    required this._profile,
    required this._settings,
    required this._cloud,
    required this._clock,
  });

  final EntryRepository _entries;
  final ProfileRepository _profile;
  final SettingsRepository _settings;
  final CloudStore _cloud;
  final DateTime Function() _clock;

  /// Pages read from the cloud per request.
  static const pageSize = 200;

  static String _cursorKey(String uid) => 'sync.cursor.$uid';

  /// After signing in: remember the person, and queue every page so the first
  /// run uploads what the cloud doesn't have and downloads the rest.
  Future<void> signedIn(Account account) async {
    await _profile.save(account);
    await _settings.remove(_cursorKey(account.uid));
    await _entries.queue.addAllEntries();
  }

  /// After signing out. The pages stay on the phone.
  Future<void> signedOut() => _profile.clear();

  /// After the account was deleted: forgets it and how far its backup got.
  /// The pages stay on the phone.
  Future<void> accountDeleted(String uid) async {
    await _profile.clear();
    await _settings.remove(_cursorKey(uid));
  }

  /// Downloads, then uploads. Throws if the cloud can't be reached; the
  /// caller tries again later. Pages already sent stay sent.
  Future<SyncResult> run(Account account) async {
    final downloaded = await _download(account.uid);
    final uploaded = await _upload(account.uid);
    final profile = await _profile.get();
    if (uploaded > 0 || profile?.lastBackupAt == null) await _cloud.putProfile(account);
    await _profile.setLastBackup(account.uid, _clock());
    return SyncResult(downloaded: downloaded, uploaded: uploaded);
  }

  Future<int> _download(String uid) async {
    var cursor = SyncCursor.decode(await _settings.get(_cursorKey(uid)));
    var changed = 0;
    while (true) {
      final page = await _cloud.changesSince(uid, cursor, limit: pageSize);
      if (page.isEmpty) break;
      changed += await _entries.applyFromCloud([for (final c in page) c.entry]);
      final last = page.last;
      cursor = SyncCursor(last.serverUpdatedAt, last.entry.id);
      await _settings.set(_cursorKey(uid), cursor.encode());
      if (page.length < pageSize) break;
    }
    return changed;
  }

  /// Pages sent per write, so a long queue is sent bit by bit and a failure
  /// part-way keeps what was already sent.
  static const uploadChunk = 50;

  Future<int> _upload(String uid) async {
    final queued = await _entries.queue.entries();
    var sent = 0;
    for (var i = 0; i < queued.length; i += uploadChunk) {
      final chunk = queued.skip(i).take(uploadChunk).toList();
      final pages = <Entry>[];
      for (final item in chunk) {
        // Gone when a deleted page was purged after 30 days; the cloud keeps
        // its tombstone.
        if (await _entries.getEntry(item.entryId) case final entry?) pages.add(entry);
      }
      final rowIds = [for (final q in chunk) q.rowId];
      try {
        if (pages.isNotEmpty) await _cloud.putEntries(uid, pages);
      } catch (_) {
        await _entries.queue.markFailed(rowIds);
        rethrow;
      }
      // Only the rows read above: an edit made meanwhile has a new row and
      // goes in the next run.
      await _entries.queue.remove(rowIds);
      sent += pages.length;
    }
    return sent;
  }
}
