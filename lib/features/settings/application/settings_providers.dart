import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/database_provider.dart';
import '../data/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>(
  (ref) => SettingsRepository(ref.watch(databaseProvider)),
);

/// Light, dark, or follow the phone (the default).
final themeModeProvider = StreamProvider<ThemeMode>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.themeModeKey)
      .map((v) => ThemeMode.values.asNameMap()[v] ?? ThemeMode.system),
);

Future<void> setThemeMode(WidgetRef ref, ThemeMode mode) =>
    ref.read(settingsRepositoryProvider).set(SettingsRepository.themeModeKey, mode.name);

/// What to call the user, or empty. Only used in greetings on this phone.
final displayNameProvider = StreamProvider<String>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.displayNameKey)
      .map((v) => v ?? ''),
);

Future<void> setDisplayName(WidgetRef ref, String name) =>
    ref.read(settingsRepositoryProvider).set(SettingsRepository.displayNameKey, name.trim());
