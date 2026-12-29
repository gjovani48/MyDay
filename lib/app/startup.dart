import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/crash/crash_reports.dart';
import '../core/sync/sync_controller.dart';
import '../features/entries/application/entries_providers.dart';
import '../features/onboarding/application/onboarding_providers.dart';
import '../features/settings/application/app_lock.dart';
import '../features/settings/application/settings_providers.dart';

/// Quick reads before the first frame, so the first screen is right: the
/// welcome tour or Home, with the lock screen over it when app lock is on.
/// Also tells crash reports whether they're on.
Future<void> prepareFirstScreen(ProviderContainer container) async {
  final settings = container.read(settingsRepositoryProvider);
  if (await needsWelcomeTour(settings)) {
    container.read(firstLaunchProvider.notifier).set(true);
  }
  if (await appLockIsOn(settings)) container.read(appLockProvider.notifier).lock();
  try {
    await container.read(crashReporterProvider).setEnabled(await crashReportsAreOn(settings));
  } catch (_) {}
}

/// Starts the work that runs behind every screen: clearing out old deleted
/// pages, and cloud backup (which does nothing until someone signs in).
///
/// Backup is listened to, not just read: Riverpod pauses a provider nothing
/// listens to, and a paused backup misses sign-ins and edits until a screen
/// that shows it (Profile) opens.
void startBackgroundWork(ProviderContainer container) {
  container.read(startupCleanupProvider);
  container.listen(syncControllerProvider, (_, _) {});
}
