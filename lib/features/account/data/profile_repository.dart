import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import 'auth_service.dart';

/// The signed-in person and their last backup, kept on the phone (the
/// `profile` table, at most one row).
class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  Stream<ProfileRow?> watch() => _db.select(_db.profile).watchSingleOrNull();

  Future<ProfileRow?> get() => _db.select(_db.profile).getSingleOrNull();

  /// Remembers [account]. Signing in as someone else replaces the old row.
  Future<void> save(Account account) => _db.transaction(() async {
    await (_db.delete(_db.profile)..where((p) => p.uid.equals(account.uid).not())).go();
    await _db
        .into(_db.profile)
        .insert(
          ProfileCompanion.insert(
            uid: account.uid,
            displayName: Value(account.displayName),
            photoUrl: Value(account.photoUrl),
            provider: account.provider,
          ),
          onConflict: DoUpdate(
            (_) => ProfileCompanion(
              displayName: Value(account.displayName),
              photoUrl: Value(account.photoUrl),
              provider: Value(account.provider),
            ),
          ),
        );
  });

  Future<void> setLastBackup(String uid, DateTime time) => (_db.update(
    _db.profile,
  )..where((p) => p.uid.equals(uid))).write(ProfileCompanion(lastBackupAt: Value(time)));

  Future<void> clear() => _db.delete(_db.profile).go();
}
