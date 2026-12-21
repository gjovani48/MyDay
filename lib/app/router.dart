import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/utils/clock.dart';
import '../core/utils/dates.dart';
import '../features/account/presentation/sign_in_screen.dart';
import '../features/calendar/presentation/journal_screen.dart';
import '../features/editor/application/editor_controller.dart';
import '../features/editor/presentation/editor_screen.dart';
import '../features/entries/presentation/home_screen.dart';
import '../features/onboarding/application/onboarding_providers.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/search/presentation/search_screen.dart';
import '../features/settings/presentation/profile_screen.dart';
import '../features/story/presentation/story_screen.dart';
import '../features/templates/presentation/template_picker_screen.dart';
import 'app_shell.dart';
import 'routes.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: ref.read(firstLaunchProvider) ? Routes.welcome : Routes.home,
    routes: [
      // The four tabs. Each keeps its own scroll position and history.
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.journal, builder: (_, _) => const JournalScreen())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.templates, builder: (_, _) => const TemplatePickerScreen()),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen())],
          ),
        ],
      ),
      GoRoute(path: Routes.search, builder: (_, _) => const SearchScreen()),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInScreen()),
      GoRoute(
        path: Routes.welcome,
        builder: (_, state) => WelcomeScreen(replay: state.uri.queryParameters['replay'] == '1'),
      ),
      GoRoute(
        path: Routes.newPage,
        builder: (context, state) {
          final date = state.uri.queryParameters['date'];
          return TemplatePickerScreen(
            date: date == null ? ref.read(clockProvider)() : fromDayKey(date),
          );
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
