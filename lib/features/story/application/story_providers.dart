import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../entries/application/entries_providers.dart';
import '../../entries/data/entry.dart';

/// The saved page a story is made from.
final storyEntryProvider = FutureProvider.autoDispose.family<Entry?, String>(
  (ref, id) => ref.watch(entryRepositoryProvider).getEntry(id),
);
