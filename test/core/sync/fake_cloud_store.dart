import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:myday/core/sync/cloud_store.dart';
import 'package:myday/core/sync/firestore_cloud_store.dart';
import 'package:myday/features/account/data/auth_service.dart';
import 'package:myday/features/entries/data/entry.dart';

/// An in-memory Firestore for one or more people. Pages go through the real
/// Firestore mapping, so a page this can store is one Firestore can store.
class FakeCloudStore implements CloudStore {
  final _docs = <String, Map<String, (Map<String, dynamic>, DateTime)>>{};
  final profiles = <String, Account>{};

  /// The server's clock: one second later for every write.
  var _serverTime = DateTime.utc(2026, 12, 20, 12);

  /// Set to make the next call fail, like a lost connection.
  Object? failNext;

  /// Called during [putEntries], to act while an upload is on its way.
  Future<void> Function()? whileUploading;

  final requests = <String>[];

  void _maybeFail() {
    if (failNext case final error?) {
      failNext = null;
      throw error;
    }
  }

  /// Puts a page in the cloud as if another phone had sent it.
  void seed(String uid, Entry entry) => _store(uid, entry);

  void _store(String uid, Entry entry) {
    _serverTime = _serverTime.add(const Duration(seconds: 1));
    (_docs[uid] ??= {})[entry.id] = (entryToCloud(entry, serverTime: 'SERVER'), _serverTime);
  }

  /// The cloud's copy of a page.
  Entry? entry(String uid, String id) => switch (_docs[uid]?[id]) {
    (final data, final time) => _read(data, time)?.entry,
    null => null,
  };

  int count(String uid) => _docs[uid]?.length ?? 0;

  CloudEntry? _read(Map<String, dynamic> data, DateTime time) =>
      cloudToEntry({...data, 'serverUpdatedAt': Timestamp.fromDate(time)});

  @override
  Future<void> putEntries(String uid, List<Entry> entries) async {
    requests.add('put ${entries.length}');
    await whileUploading?.call();
    _maybeFail();
    for (final e in entries) {
      _store(uid, e);
    }
  }

  @override
  Future<List<CloudEntry>> changesSince(String uid, SyncCursor? after, {required int limit}) async {
    requests.add('get');
    _maybeFail();
    final all = [
      for (final MapEntry(key: id, value: (data, time)) in (_docs[uid] ?? {}).entries)
        (id, data, time),
    ]..sort((a, b) => a.$3 != b.$3 ? a.$3.compareTo(b.$3) : a.$1.compareTo(b.$1));
    return [
      for (final (id, data, time) in all)
        if (after == null ||
            time.isAfter(after.time) ||
            (time.isAtSameMomentAs(after.time) && id.compareTo(after.id) > 0))
          ?_read(data, time),
    ].take(limit).toList();
  }

  @override
  Future<void> putProfile(Account account) async {
    _maybeFail();
    profiles[account.uid] = account;
  }

  @override
  Future<void> deleteAll(String uid) async {
    requests.add('delete all');
    _maybeFail();
    _docs.remove(uid);
    profiles.remove(uid);
  }
}
