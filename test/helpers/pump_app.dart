import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/app.dart';
import 'package:myday/core/database/app_database.dart';

import 'test_app.dart';

/// Starts the whole app on an in-memory database and returns it.
Future<AppDatabase> pumpMyDay(
  WidgetTester tester, {
  AppDatabase? db,
  Directory? documents,
  List<Override> overrides = const [],
  bool tips = false,
  DateTime Function()? clock,
}) async {
  GoogleFonts.config.allowRuntimeFetching = false;
  final database = db ?? memoryDatabase();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...testOverrides(database, documents: documents, tips: tips, clock: clock),
        ...overrides,
      ],
      child: const MyDayApp(),
    ),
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

/// Taps New page, then Blank page in the template picker.
Future<void> openBlankPage(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('New page'));
  await tester.pumpAndSettle();
  // On a small phone with large text it can be below the fold.
  await tester.ensureVisible(find.bySemanticsLabel('Blank page'));
  await tester.pumpAndSettle();
  await tester.tap(find.bySemanticsLabel('Blank page'));
  await tester.pumpAndSettle();
}

/// Waits for work that needs both real time (files, image encoding) and the
/// test's fake clock (frames, timers), by moving each along in turn.
Future<T> settle<T>(WidgetTester tester, Future<T> work) async {
  T? result;
  Object? error;
  var done = false;
  Future<void> watch() async {
    try {
      result = await work;
    } catch (e) {
      error = e;
    }
    done = true;
  }

  unawaited(watch());
  for (var i = 0; i < 500 && !done; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 5)));
    await tester.pump(const Duration(milliseconds: 20));
  }
  if (error != null) throw error!;
  if (!done) throw StateError('Work did not finish');
  return result as T;
}
