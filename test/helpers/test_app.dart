import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/database/database_provider.dart';
import 'package:myday/core/utils/clock.dart';
import 'package:myday/features/entries/application/entries_providers.dart';
import 'package:myday/features/onboarding/application/tips.dart';

/// A fixed "now" for tests: Sunday 20 December 2026, 9:30.
final testNow = DateTime(2026, 12, 20, 9, 30);

/// A fresh database that lives only in memory.
AppDatabase memoryDatabase() {
  // Each test opens its own database on purpose.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

/// Overrides that point the app at [db] and a fixed clock ([now], or a
/// [clock] the test moves). Coach marks are off unless [tips] is true, so
/// they don't cover what other tests tap.
List<Override> testOverrides(
  AppDatabase db, {
  DateTime? now,
  DateTime Function()? clock,
  Directory? documents,
  bool tips = false,
}) => [
  coachMarksEnabledProvider.overrideWithValue(tips),
  documentsDirProvider.overrideWithValue(AsyncData(documents ?? Directory.systemTemp)),
  databaseProvider.overrideWithValue(db),
  clockProvider.overrideWithValue(clock ?? () => now ?? testNow),
];

/// Writes a real 1 x 1 photo to [dir] and returns its path.
String writeTestPhoto(Directory dir, String name) {
  const png =
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
  final file = File('${dir.path}/$name')..writeAsBytesSync(base64Decode(png));
  return file.path;
}
