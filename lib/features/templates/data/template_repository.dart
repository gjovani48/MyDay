import 'dart:convert';

import 'package:flutter/services.dart';

import '../../entries/data/page_designs.dart';
import 'page_template.dart';

/// Every template, in the order the picker shows them. Each has a file in
/// assets/templates/.
final templateIds = [
  'dear-diary', 'morning-pages', 'evening-reflection', 'weekend-recap', //
  'gratitude', 'mood-check-in', 'let-it-out', 'self-care-checklist',
  'travel-day', 'day-trip', 'photo-of-the-day', 'food-diary',
  'goals-and-wins', 'study-log', 'workout-log', 'habit-tracker',
  'birthday', 'holiday', 'letter-to-future-me', 'dream-journal',
  'pet-diary', 'baby-milestones', 'book-or-movie-review', 'year-in-review',
  // Each premium template has a design with the same id.
  ...pageDesigns.keys,
];

/// Loads the templates bundled with the app.
class TemplateRepository {
  TemplateRepository([AssetBundle? bundle]) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<List<PageTemplate>> loadAll() => Future.wait(templateIds.map(load));

  Future<PageTemplate> load(String id) async {
    // Not cached here: the provider keeps the parsed templates.
    final text = await _bundle.loadString('assets/templates/$id.json', cache: false);
    return PageTemplate.fromJson(jsonDecode(text) as Map<String, dynamic>);
  }
}
