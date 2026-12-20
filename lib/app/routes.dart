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

  /// `/entry/<id>`, with `?date=YYYY-MM-DD` when the page is new.
  static const entry = '/entry/:id';

  static String entryPath(String id, {DateTime? newEntryDate}) => Uri(
    path: '/entry/$id',
    queryParameters: newEntryDate == null ? null : {'date': toDayKey(newEntryDate)},
  ).toString();
}

/// Opens an existing page in the editor.
void openEntry(BuildContext context, String id) => context.push(Routes.entryPath(id));

/// Opens a blank page for [date] (today by default).
///
/// The id is made now, but nothing is saved until the user writes something.
/// Milestone 2 puts the template picker in front of this.
void openNewEntry(BuildContext context, {DateTime? date}) => context.push(
  Routes.entryPath(newId(), newEntryDate: date ?? DateTime.now()),
);
