import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/routes.dart';
import '../../../core/firebase/firebase_ready.dart';
import '../../account/application/account_providers.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';

/// True when the welcome tour hasn't been seen yet, so the app opens on it.
/// Set in main from settings before the first frame; false in tests.
final firstLaunchProvider = NotifierProvider<FirstLaunch, bool>(FirstLaunch.new);

class FirstLaunch extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool value) => state = value;
}

/// Whether this phone still needs the welcome tour.
Future<bool> needsWelcomeTour(SettingsRepository settings) async =>
    await settings.get(SettingsRepository.tourSeenKey) != 'true';

/// Remembers the tour was seen and returns where to go next: Sign-in when
/// backup is possible and nobody is signed in, else Home.
Future<String> finishWelcomeTour(WidgetRef ref) async {
  await ref.read(settingsRepositoryProvider).set(SettingsRepository.tourSeenKey, 'true');
  final canSignIn = ref.read(firebaseReadyProvider);
  final signedIn = ref.read(accountProvider).value != null;
  return canSignIn && !signedIn ? Routes.signIn : Routes.home;
}
