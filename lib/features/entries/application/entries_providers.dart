import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/utils/clock.dart';
import '../../../core/utils/dates.dart';
import '../data/entry.dart';
import '../data/entry_repository.dart';

final entryRepositoryProvider = Provider<EntryRepository>(
  (ref) => EntryRepository(ref.watch(databaseProvider), clock: ref.watch(clockProvider)),
);

/// Newest entries for Home.
final recentEntriesProvider = StreamProvider.autoDispose<List<Entry>>(
  (ref) => ref.watch(entryRepositoryProvider).watchRecent(limit: 30),
);

/// Entries in one month, keyed by the first day of that month.
final monthEntriesProvider = StreamProvider.autoDispose.family<List<Entry>, DateTime>(
  (ref, month) => ref.watch(entryRepositoryProvider).watchMonth(month.year, month.month),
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
final searchResultsProvider = StreamProvider.autoDispose.family<List<Entry>, EntrySearch>(
  (ref, search) {
    if (search.isEmpty) return Stream.value(const []);
    return ref.watch(entryRepositoryProvider).search(search);
  },
);
