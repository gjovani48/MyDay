import '../../../core/database/app_database.dart';

/// Key/value app settings stored in the local database.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const themeModeKey = 'themeMode';
  static const displayNameKey = 'displayName';

  /// 'false' turns off automatic cloud backup; it's on otherwise.
  static const autoBackupKey = 'autoBackup';

  /// 'true' once the welcome tour was finished or skipped.
  static const tourSeenKey = 'tourSeen';

  /// Which coach marks were seen, as JSON (see `TipsState`).
  static const tipsKey = 'tips';

  /// 'true' when MyDay asks for Face ID, fingerprint or passcode to open.
  static const appLockKey = 'appLock';

  /// The style new blank pages start with, as `EntryStyle` JSON. MyDay's
  /// own style when not set.
  static const defaultStyleKey = 'defaultStyle';

  /// 'false' stops crash reports; they're sent otherwise.
  static const crashReportsKey = 'crashReports';

  Stream<String?> watch(String key) => (_db.select(
    _db.settings,
  )..where((s) => s.key.equals(key))).map((row) => row.value).watchSingleOrNull();

  Future<String?> get(String key) => (_db.select(
    _db.settings,
  )..where((s) => s.key.equals(key))).map((row) => row.value).getSingleOrNull();

  Future<void> remove(String key) =>
      (_db.delete(_db.settings)..where((s) => s.key.equals(key))).go();

  Future<void> set(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
