import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// Diary pages. Style and blocks are JSON text.
@DataClassName('EntryRow')
class Entries extends Table {
  TextColumn get id => text()();

  /// The day the entry is about, as `YYYY-MM-DD`.
  TextColumn get entryDate => text()();
  TextColumn get title => text().withDefault(const Constant(''))();
  IntColumn get mood => integer().nullable()();
  TextColumn get templateId => text().nullable()();
  TextColumn get style => text()();
  TextColumn get coverPhotoId => text().nullable()();
  TextColumn get blocks => text()();

  /// Lower-case title and block text, kept in step with every save so search
  /// doesn't match JSON keys like "type" or "paragraph". Local only, never
  /// synced.
  TextColumn get searchText => text().withDefault(const Constant(''))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  DateTimeColumn get deletedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Photos on a page or used as its cover (used from milestone 2).
@DataClassName('PhotoRow')
class Photos extends Table {
  TextColumn get id => text()();
  TextColumn get entryId => text()();
  TextColumn get localPath => text()();
  TextColumn get cloudPath => text().nullable()();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  TextColumn get caption => text().withDefault(const Constant(''))();
  TextColumn get altText => text().withDefault(const Constant(''))();
  DateTimeColumn get uploadedAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Changes waiting to be sent to the cloud (used from milestone 4).
@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// `entry` or `photo`.
  TextColumn get kind => text()();
  TextColumn get recordId => text()();

  /// `upsert` or `delete`.
  TextColumn get action => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextTryAt => dateTime()();
}

/// The signed-in user (used from milestone 4). At most one row.
@DataClassName('ProfileRow')
class Profile extends Table {
  TextColumn get uid => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get photoUrl => text().nullable()();
  TextColumn get provider => text()();
  DateTimeColumn get lastBackupAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {uid};
}

/// App settings as key/value text.
@DataClassName('SettingRow')
class Settings extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();

  @override
  Set<Column> get primaryKey => {key};
}

@DriftDatabase(tables: [Entries, Photos, SyncQueue, Profile, Settings])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openDefault());

  static QueryExecutor _openDefault() => driftDatabase(name: 'myday');

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement(
        'CREATE INDEX entries_by_date ON entries (deleted_at, entry_date DESC, created_at DESC)',
      );
      await customStatement('CREATE INDEX photos_by_entry ON photos (entry_id)');
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
