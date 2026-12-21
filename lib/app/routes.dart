import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/utils/dates.dart';
import '../core/utils/ids.dart';

/// Route paths, and helpers to open the editor from anywhere.
abstract final class Routes {
  static const home = '/home';
  static const journal = '/journal';
  static const templates = '/templates';
  static const profile = '/profile';
  static const search = '/search';

  /// Sign in to back up, over the tabs.
  static const signIn = '/sign-in';

  /// The welcome tour. `?replay=1` when opened again from Profile.
  static const welcome = '/welcome';

  /// The template picker over the tabs, for today or `?date=YYYY-MM-DD`.
  static const newPage = '/new';

  /// `/entry/<id>`, with `?date=YYYY-MM-DD` (and `&template=<id>`) when new.
  static const entry = '/entry/:id';

  /// `/entry/<id>/story`
  static const story = '/entry/:id/story';

  static String newPagePath(DateTime? date) => date == null
      ? newPage
      : Uri(path: newPage, queryParameters: {'date': toDayKey(date)}).toString();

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

/// Starts a page on top of the current screen. Nothing is saved until the user
/// writes something.
void openPage(BuildContext context, {required DateTime date, String? templateId}) =>
    context.push(Routes.entryPath(newId(), newEntryDate: date, templateId: templateId));

/// Opens the template picker to start a page for [date] (today by default).
void openNewEntry(BuildContext context, {DateTime? date}) => context.push(Routes.newPagePath(date));

/// Swaps the template picker for a new page, so Back goes to where the user
/// started. The id is made now, but nothing is saved until they write.
void startPage(BuildContext context, {required DateTime date, String? templateId}) =>
    context.pushReplacement(Routes.entryPath(newId(), newEntryDate: date, templateId: templateId));
