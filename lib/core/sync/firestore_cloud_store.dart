import 'package:cloud_firestore/cloud_firestore.dart';

import '../../features/account/data/auth_service.dart';
import '../../features/entries/data/entry.dart';
import 'cloud_store.dart';

/// The cloud diary in Cloud Firestore, laid out as `firebase/firestore.rules`
/// expects: `users/{uid}` and `users/{uid}/entries/{entryId}`.
class FirestoreCloudStore implements CloudStore {
  FirestoreCloudStore(this._firestore);

  final FirebaseFirestore _firestore;

  /// Firestore waits for the network without failing; give up after this so
  /// the worker can try again later.
  static const _timeout = Duration(seconds: 30);

  /// Pages per write batch. Firestore allows 500 writes and 10 MB a batch.
  static const _batchSize = 50;

  CollectionReference<Map<String, dynamic>> _entries(String uid) =>
      _firestore.collection('users').doc(uid).collection('entries');

  @override
  Future<void> putEntries(String uid, List<Entry> entries) async {
    for (var i = 0; i < entries.length; i += _batchSize) {
      final batch = _firestore.batch();
      for (final entry in entries.skip(i).take(_batchSize)) {
        batch.set(
          _entries(uid).doc(entry.id),
          entryToCloud(entry, serverTime: FieldValue.serverTimestamp()),
        );
      }
      await batch.commit().timeout(_timeout);
    }
  }

  @override
  Future<List<CloudEntry>> changesSince(String uid, SyncCursor? after, {required int limit}) async {
    var query = _entries(uid).orderBy('serverUpdatedAt').orderBy(FieldPath.documentId).limit(limit);
    if (after != null) {
      query = query.startAfter([Timestamp.fromDate(after.time), after.id]);
    }
    final snapshot = await query.get(const GetOptions(source: Source.server)).timeout(_timeout);
    return [for (final doc in snapshot.docs) ?cloudToEntry(doc.data())];
  }

  @override
  Future<void> putProfile(Account account) => _firestore
      .collection('users')
      .doc(account.uid)
      .set({
        'displayName': account.displayName,
        'photoUrl': account.photoUrl,
        'provider': account.provider,
        'lastBackupAt': FieldValue.serverTimestamp(),
      })
      .timeout(_timeout);

  @override
  Future<void> deleteAll(String uid) async {
    final user = _firestore.collection('users').doc(uid);
    // Photo files will live in Cloud Storage once photo backup is built;
    // they must be deleted here too.
    for (final name in ['entries', 'photos']) {
      while (true) {
        final batch = await user
            .collection(name)
            .limit(_deleteBatchSize)
            .get(const GetOptions(source: Source.server))
            .timeout(_timeout);
        if (batch.docs.isEmpty) break;
        final deletes = _firestore.batch();
        for (final doc in batch.docs) {
          deletes.delete(doc.reference);
        }
        await deletes.commit().timeout(_timeout);
      }
    }
    await user.delete().timeout(_timeout);
  }

  /// Documents per delete batch (Firestore allows 500 writes a batch).
  static const _deleteBatchSize = 400;
}

const _times = ['createdAt', 'updatedAt', 'deletedAt'];

/// Firestore can't hold a list directly inside a list (a table's rows), so
/// inner lists are wrapped in a map under this key and unwrapped on the way
/// back.
const _listKey = '__list';

/// The Firestore document for [entry]: `Entry.toJson` with Timestamps for
/// its times, and [serverTime] (the server's clock) as `serverUpdatedAt`.
Map<String, dynamic> entryToCloud(Entry entry, {required Object serverTime}) {
  final json = entry.toJson();
  return {
    for (final MapEntry(:key, :value) in json.entries)
      key: _times.contains(key)
          ? (value == null ? null : Timestamp.fromDate(DateTime.parse(value as String)))
          : _wrapLists(value, insideList: false),
    'serverUpdatedAt': serverTime,
  };
}

/// Reads [entryToCloud]'s document back. Returns null for a page this version
/// of the app can't read, so one bad page doesn't stop the rest.
CloudEntry? cloudToEntry(Map<String, dynamic> data) {
  try {
    final server = data['serverUpdatedAt'];
    if (server is! Timestamp) return null;
    final json = <String, dynamic>{
      for (final MapEntry(:key, :value) in data.entries)
        if (key != 'serverUpdatedAt')
          key: value is Timestamp ? value.toDate().toUtc().toIso8601String() : _unwrapLists(value),
    };
    return CloudEntry(Entry.fromJson(json), server.toDate());
  } catch (_) {
    return null;
  }
}

Object? _wrapLists(Object? value, {required bool insideList}) => switch (value) {
  List() when insideList => {_listKey: _wrapLists(value, insideList: false)},
  List() => [for (final v in value) _wrapLists(v, insideList: true)],
  Map() => {for (final e in value.entries) e.key: _wrapLists(e.value, insideList: false)},
  _ => value,
};

Object? _unwrapLists(Object? value) => switch (value) {
  Map() when value.length == 1 && value[_listKey] is List => _unwrapLists(value[_listKey]),
  List() => [for (final v in value) _unwrapLists(v)],
  Map() => {for (final e in value.entries) e.key as String: _unwrapLists(e.value)},
  _ => value,
};
