import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../data/entry.dart';
import '../data/entry_repository.dart';
import '../data/photo_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

/// The app's documents folder. Photo paths are stored relative to it because
/// iOS can move the folder when the app is updated.
final documentsDirProvider = FutureProvider<Directory>((ref) => getApplicationDocumentsDirectory());

final photoRepositoryProvider = Provider<PhotoRepository>(
  (ref) =>
      PhotoRepository(ref.watch(databaseProvider), () => ref.read(documentsDirProvider.future)),
);

/// Tidies up at app start: pages deleted over 30 days ago, then any photo
/// whose page no longer exists.
final startupCleanupProvider = FutureProvider<void>((ref) async {
  final photos = ref.watch(photoRepositoryProvider);
  await ref.watch(entryRepositoryProvider).purgeDeleted();
  await photos.deleteOrphans();
});

/// Newest entries for Home.
final recentEntriesProvider = StreamProvider.autoDispose<List<Entry>>(
  (ref) => ref.watch(entryRepositoryProvider).watchRecent(limit: 10),
);

/// Entries in one month, keyed by the first day of that month.
final monthEntriesProvider = StreamProvider.autoDispose.family<List<Entry>, DateTime>(
  (ref, month) => ref.watch(entryRepositoryProvider).watchMonth(month.year, month.month),
);

/// Entries in the seven days starting on a given day.
final weekEntriesProvider = StreamProvider.autoDispose.family<List<Entry>, DateTime>(
  (ref, first) => ref
      .watch(entryRepositoryProvider)
      .watchDays(first, DateTime(first.year, first.month, first.day + 6)),
);

/// How many pages are dated in a year.
final yearPageCountProvider = StreamProvider.autoDispose.family<int, int>(
  (ref, year) => ref
      .watch(entryRepositoryProvider)
      .watchDays(DateTime(year), DateTime(year, 12, 31))
      .map((entries) => entries.length),
);

/// Page numbers by entry id.
final pageNumbersProvider = StreamProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(entryRepositoryProvider).watchPageNumbers(),
);

/// Days in a row with an entry, ending today.
final streakProvider = StreamProvider.autoDispose<int>((ref) {
  final now = ref.watch(clockProvider);
  return ref
      .watch(entryRepositoryProvider)
      .watchWrittenDays()
      .map((days) => writingStreak(days, now()));
});

/// Search results; an empty search returns nothing.
final searchResultsProvider = StreamProvider.autoDispose.family<List<Entry>, EntrySearch>((
  ref,
  search,
) {
  if (search.isEmpty) return Stream.value(const []);
  return ref.watch(entryRepositoryProvider).search(search);
});
