import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/app.dart';
import 'package:myday/core/database/app_database.dart';

import 'test_app.dart';

/// Starts the whole app on an in-memory database and returns it.
Future<AppDatabase> pumpMyDay(WidgetTester tester, {AppDatabase? db}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final database = db ?? memoryDatabase();
  await tester.pumpWidget(
    ProviderScope(overrides: testOverrides(database), child: const MyDayApp()),
  );
  await tester.pumpAndSettle();
  addTearDown(() async {
    // Unmount first so drift's live queries are cancelled. Closing needs
    // frames pumped: widget tests run on fake time, and drift's clean-up
    // timers only fire when the test clock moves.
    await tester.pumpWidget(const SizedBox.shrink());
    final closing = database.close();
    await tester.pump(const Duration(seconds: 1));
    await closing;
    await tester.pump();
  });
  return database;
}

/// Reads from the database inside a widget test. Widget tests run on a fake
/// clock that drift's work doesn't follow, so run the read on real time.
Future<T> readDb<T>(WidgetTester tester, Future<T> Function() read) async =>
    (await tester.runAsync(read)) as T;

/// Taps New entry, then Blank page in the template picker.
Future<void> openBlankPage(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('New entry'));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Blank page'));
  await tester.pumpAndSettle();
}
