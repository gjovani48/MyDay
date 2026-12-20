import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/database/database_provider.dart';
import 'package:myday/core/utils/clock.dart';

/// A fixed "now" for tests: Sunday 20 December 2026, 9:30.
final testNow = DateTime(2026, 12, 20, 9, 30);

/// A fresh database that lives only in memory.
AppDatabase memoryDatabase() {
  // Each test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Overrides that point the app at [db] and a fixed clock.
List<Override> testOverrides(AppDatabase db, {DateTime? now}) => [
  databaseProvider.overrideWithValue(db),
  clockProvider.overrideWithValue(() => now ?? testNow),
];
