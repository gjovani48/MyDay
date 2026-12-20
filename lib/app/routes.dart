import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/dates.dart';
import '../core/utils/ids.dart';

/// Route paths, and helpers to open the editor from anywhere.
abstract final class Routes {
  static const home = '/home';
  static const calendar = '/calendar';
  static const search = '/search';
  static const settings = '/settings';

  /// `/templates?date=YYYY-MM-DD`
  static const templates = '/templates';

  /// `/entry/<id>`, with `?date=YYYY-MM-DD` (and `&template=<id>`) when new.
  static const entry = '/entry/:id';

  /// `/entry/<id>/story`
  static const story = '/entry/:id/story';

  static String templatesPath(DateTime date) =>
      Uri(path: templates, queryParameters: {'date': toDayKey(date)}).toString();

  static String entryPath(String id, {DateTime? newEntryDate, String? templateId}) => Uri(
    path: '/entry/$id',
    queryParameters: newEntryDate == null
        ? null
        : {'date': toDayKey(newEntryDate), 'template': ?templateId},
  ).toString();
}

/// Opens an existing page in the editor.
void openEntry(BuildContext context, String id) => context.push(Routes.entryPath(id));

/// Opens the story preview for a saved page.
void openStory(BuildContext context, String id) => context.push('/entry/$id/story');

/// Opens the template picker to start a page for [date] (today by default).
void openNewEntry(BuildContext context, {DateTime? date}) =>
    context.push(Routes.templatesPath(date ?? DateTime.now()));

/// Swaps the template picker for a new page, so Back goes to where the user
/// started. The id is made now, but nothing is saved until they write.
void startPage(BuildContext context, {required DateTime date, String? templateId}) =>
    context.pushReplacement(Routes.entryPath(newId(), newEntryDate: date, templateId: templateId));
