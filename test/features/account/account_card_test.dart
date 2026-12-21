import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/core/database/app_database.dart';
import 'package:myday/core/sync/sync_controller.dart';
import 'package:myday/features/account/application/account_providers.dart';
import 'package:myday/features/account/data/auth_service.dart';
import 'package:myday/features/entries/data/blocks.dart';
import 'package:myday/features/entries/data/entry.dart';
import 'package:myday/features/entries/data/entry_repository.dart';

import '../../core/sync/fake_cloud_store.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/test_app.dart';

const jov = Account(uid: 'uid-jov', provider: 'google.com', displayName: 'Jov Garcia');

/// Google sign-in without Google.
class FakeAuth implements AuthService {
  FakeAuth({this.current});

  Account? current;

  /// Who signs in next; null acts like backing out of Google's sheet.
  Account? next = jov;
  Object? error;
  final _changes = StreamController<Account?>.broadcast();

  @override
  Stream<Account?> watch() async* {
    yield current;
    yield* _changes.stream;
  }

  @override
  Future<Account?> signInWithGoogle() async {
    if (error case final e?) throw e;
    if (next == null) return null;
    current = next;
    _changes.add(current);
    return current;
  }

  @override
  Future<void> signOut() async {
    current = null;
    _changes.add(null);
  }
}

void main() {
  late FakeAuth auth;
  late FakeCloudStore cloud;

  setUp(() {
    auth = FakeAuth();
    cloud = FakeCloudStore();
  });

  Future<AppDatabase> openProfile(WidgetTester tester, {List<Entry> pages = const []}) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final db = memoryDatabase();
    for (final page in pages) {
      await tester.runAsync(() => EntryRepository(db).saveEntry(page));
    }
    await pumpMyDay(
      tester,
      db: db,
      overrides: [
        authServiceProvider.overrideWithValue(auth),
        cloudStoreProvider.overrideWithValue(cloud),
      ],
    );
    await tester.tap(find.bySemanticsLabel('Profile').last);
    await tester.pumpAndSettle();
    return db;
  }

  final page = Entry(
    id: 'page-1',
    entryDate: DateTime(2026, 12, 19),
    title: 'Yesterday',
    blocks: const [ParagraphBlock(id: 'b1', text: 'A good day')],
    createdAt: DateTime(2026, 12, 19, 20),
    updatedAt: DateTime(2026, 12, 19, 20),
  );

  testWidgets('signed out, Profile offers sign-in, and skipping goes back', (tester) async {
    await openProfile(tester);

    expect(find.text('Back up to the cloud'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    await tester.tap(find.text('Continue without account'));
    await tester.pumpAndSettle();

    expect(find.text('Back up to the cloud'), findsOneWidget);
  });

  testWidgets('signing in with Google backs up the pages on this phone', (tester) async {
    await openProfile(tester, pages: [page]);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Jov Garcia'), findsOneWidget);
    expect(find.text('Signed in with Google'), findsOneWidget);
    expect(find.textContaining('Last backup:'), findsOneWidget);
    expect(cloud.entry(jov.uid, 'page-1')?.title, 'Yesterday');
  });

  testWidgets('backing out of Google stays on the sign-in screen', (tester) async {
    auth.next = null;
    await openProfile(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a failed sign-in says so', (tester) async {
    auth.error = Exception('network');
    await openProfile(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue with Google'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't sign in. Check your connection and try again."), findsOneWidget);
  });

  testWidgets('a failed backup says it will try again', (tester) async {
    auth.current = jov;
    cloud.failNext = Exception('offline');
    await openProfile(tester);

    expect(find.textContaining("Couldn't back up. Trying again soon."), findsOneWidget);

    await tester.tap(find.text('Back up now'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Last backup:'), findsOneWidget);
  });

  testWidgets('signing out keeps the pages and shows sign-in again', (tester) async {
    auth.current = jov;
    final db = await openProfile(tester, pages: [page]);

    await tester.ensureVisible(find.text('Sign out'));
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Back up to the cloud'), findsOneWidget);
    final left = await tester.runAsync(() => EntryRepository(db).allLive());
    expect(left, hasLength(1));
    expect(await tester.runAsync(() => db.select(db.profile).get()), isEmpty);
  });

  testWidgets('an edit is backed up 5 seconds after writing stops', (tester) async {
    auth.current = jov;
    final db = await openProfile(tester);

    await tester.runAsync(() => EntryRepository(db).saveEntry(page));
    await tester.pump(const Duration(seconds: 4));
    expect(cloud.entry(jov.uid, 'page-1'), isNull);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(cloud.entry(jov.uid, 'page-1')?.title, 'Yesterday');
  });

  testWidgets('automatic backup can be turned off', (tester) async {
    auth.current = jov;
    await openProfile(tester);

    await tester.ensureVisible(find.text('Automatic backup'));
    await tester.tap(find.text('Automatic backup'));
    await tester.pumpAndSettle();

    final tile = tester.widget<SwitchListTile>(find.byType(SwitchListTile));
    expect(tile.value, isFalse);
  });
}
