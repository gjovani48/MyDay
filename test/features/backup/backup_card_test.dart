import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/features/backup/application/backup_providers.dart';
import 'package:myday/features/backup/data/backup_files.dart';
import 'package:myday/features/backup/data/backup_service.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

class FakeBackupFiles extends BackupFiles {
  final shared = <String>[];
  String? picked;

  @override
  Future<void> share(File file, {Rect? origin}) async => shared.add(file.path);

  @override
  Future<String?> pick() async => picked;
}

void main() {
  late Directory root;
  late FakeBackupFiles files;

  setUp(() {
    root = Directory.systemTemp.createTempSync('backup_card');
    files = FakeBackupFiles();
  });
  tearDown(() => root.deleteSync(recursive: true));

  Future<void> openProfile(WidgetTester tester, {List<Entry> pages = const []}) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = memoryDatabase();
    for (final page in pages) {
      await tester.runAsync(() => EntryRepository(db).saveEntry(page));
    }
    await pumpMyDay(
      tester,
      db: db,
      documents: root,
      overrides: [
        backupFilesProvider.overrideWithValue(files),
        backupServiceProvider.overrideWith(
          (ref) => BackupService(
            db,
            documentsDir: () async => root,
            tempDir: () async => root,
            clock: () => testNow,
          ),
        ),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
  }

  /// Lets real-time work (zipping, file reads) finish: waits until the
  /// spinner has gone, for up to 10 seconds, then settles.
  Future<void> waitForWork(WidgetTester tester) async {
    final spinner = find.byType(CircularProgressIndicator);
    for (var i = 0; i < 200; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 50));
      if (i >= 3 && spinner.evaluate().isEmpty) break;
    }
    await tester.pumpAndSettle();
  }

  testWidgets('export makes a backup file and opens the share sheet', (tester) async {
    final page = Entry.blank(id: 'one', date: testNow, now: testNow).copyWith(title: 'Sunday');
    await openProfile(tester, pages: [page]);
    await tester.tap(find.text('Export backup file'));
    await waitForWork(tester);
    expect(files.shared.single, endsWith('.myday'));
    expect(File(files.shared.single).existsSync(), isTrue);
  });

  testWidgets('import asks first, then adds the pages', (tester) async {
    final source = memoryDatabase();
    final backup = BackupService(
      source,
      documentsDir: () async => root,
      tempDir: () async => Directory('${root.path}/src')..createSync(),
      clock: () => testNow,
    );
    files.picked = (await tester.runAsync(() async {
      await EntryRepository(source).saveEntry(
        Entry.blank(id: 'one', date: testNow, now: testNow).copyWith(title: 'From my old phone'),
      );
      final file = await backup.export();
      await source.close();
      return file.path;
    }))!;

    await openProfile(tester);
    await tester.tap(find.text('Import backup file'));
    await waitForWork(tester);
    expect(find.text('Import this backup?'), findsOneWidget);
    expect(find.textContaining('1 page from December 20, 2026'), findsOneWidget);
    await tester.tap(find.text('Import'));
    await waitForWork(tester);
    expect(find.text('Added 1 page.'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Home').last);
    await tester.pumpAndSettle();
    expect(find.text('From my old phone'), findsWidgets);
  });

  testWidgets('a file that is not a backup is refused', (tester) async {
    files.picked = (File('${root.path}/photo.jpg')..writeAsBytesSync([1, 2, 3])).path;
    await openProfile(tester);
    await tester.tap(find.text('Import backup file'));
    await waitForWork(tester);
    expect(find.text("This file isn't a MyDay backup, or it's damaged."), findsOneWidget);
    expect(find.text('Import this backup?'), findsNothing);
  });

  testWidgets('nothing happens when no file is chosen', (tester) async {
    await openProfile(tester);
    await tester.tap(find.text('Import backup file'));
    await waitForWork(tester);
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
  });
}
