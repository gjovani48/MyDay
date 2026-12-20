import '../../../core/database/app_database.dart';

/// Key/value app settings stored in the local database.
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  static const themeModeKey = 'themeMode';
  static const displayNameKey = 'displayName';

  Stream<String?> watch(String key) => (_db.select(
    _db.settings,
  )..where((s) => s.key.equals(key))).map((row) => row.value).watchSingleOrNull();

  Future<void> set(String key, String value) => _db
      .into(_db.settings)
      .insertOnConflictUpdate(SettingsCompanion.insert(key: key, value: value));
}
