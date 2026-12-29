import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../entries/application/entries_providers.dart';
import '../data/page_template.dart';
import '../data/template_repository.dart';

final templateRepositoryProvider = Provider<TemplateRepository>((ref) => TemplateRepository());

/// Every template, loaded once.
final templatesProvider = FutureProvider<List<PageTemplate>>(
  (ref) => ref.watch(templateRepositoryProvider).loadAll(),
);

/// The template with a given id, once they're loaded.
final templateProvider = Provider.family<PageTemplate?, String?>(
  (ref, id) => ref.watch(templatesProvider).value?.where((t) => t.id == id).firstOrNull,
);

/// The templates used for the newest pages, newest first (at most 4).
/// Templates that no longer exist are left out.
final recentTemplatesProvider = StreamProvider<List<PageTemplate>>((ref) {
  final all = ref.watch(templatesProvider).value ?? const <PageTemplate>[];
  final byId = {for (final t in all) t.id: t};
  return ref
      .watch(entryRepositoryProvider)
      .watchRecentTemplateIds()
      .map((ids) => [for (final id in ids) ?byId[id]]);
});
