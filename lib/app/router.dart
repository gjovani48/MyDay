import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/dates.dart';
import '../features/calendar/presentation/calendar_screen.dart';
import '../features/editor/application/editor_controller.dart';
import '../features/editor/presentation/editor_screen.dart';
import '../features/entries/presentation/home_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/story/presentation/story_screen.dart';
import '../features/templates/presentation/template_picker_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.home,
    routes: [
      // The four tabs. Each keeps its own scroll position and history.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.calendar, builder: (_, _) => const CalendarScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen())],
          ),
        ],
      ),
      GoRoute(
        path: Routes.templates,
        builder: (context, state) {
          final date = state.uri.queryParameters['date'];
          return TemplatePickerScreen(date: date == null ? DateTime.now() : fromDayKey(date));
        },
      ),
      GoRoute(
        path: Routes.story,
        builder: (_, state) => StoryScreen(entryId: state.pathParameters['id']!),
      ),
      // The editor covers the tab bar.
      GoRoute(
        path: Routes.entry,
        builder: (context, state) {
          final date = state.uri.queryParameters['date'];
          return EditorScreen(
            args: EditorArgs(
              id: state.pathParameters['id']!,
              newEntryDate: date == null ? null : fromDayKey(date),
              templateId: state.uri.queryParameters['template'],
            ),
          );
        },
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
