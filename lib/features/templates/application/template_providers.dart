import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/page_template.dart';
import '../data/template_repository.dart';

final templateRepositoryProvider = Provider<TemplateRepository>((ref) => TemplateRepository());

/// All 24 templates, loaded once.
final templatesProvider = FutureProvider<List<PageTemplate>>(
  (ref) => ref.watch(templateRepositoryProvider).loadAll(),
);

/// The template with a given id, once they're loaded.
final templateProvider = Provider.family<PageTemplate?, String?>(
  (ref, id) => ref.watch(templatesProvider).value?.where((t) => t.id == id).firstOrNull,
);
