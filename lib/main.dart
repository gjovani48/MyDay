import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'core/crash/crash_reports.dart';
import 'core/firebase/firebase_ready.dart';
import 'core/sync/sync_controller.dart';
import 'features/onboarding/application/onboarding_providers.dart';
import 'features/settings/application/app_lock.dart';
import 'features/settings/application/settings_providers.dart';
import 'features/entries/application/entries_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts are bundled in assets/fonts; never download them.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(_fontLicences);

  var firebaseReady = false;
  try {
    // Works offline. Only sign-in and cloud backup need it, so the diary
    // still opens if it fails.
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // The phone's own database already keeps every page; a second offline
    // copy in Firestore's cache isn't needed.
    FirebaseFirestore.instance.settings = const Settings(persistenceEnabled: false);
    firebaseReady = true;
  } catch (_) {}

  final CrashReporter crashReporter = firebaseReady
      ? CrashlyticsReporter(FirebaseCrashlytics.instance)
      : const NoCrashReporter();
  final container = ProviderContainer(
    overrides: [
      firebaseReadyProvider.overrideWithValue(firebaseReady),
      crashReporterProvider.overrideWithValue(crashReporter),
    ],
  );
  // Quick reads so the first screen is right: the tour or Home, and the
  // lock screen over it when app lock is on.
  final settings = container.read(settingsRepositoryProvider);
  if (await needsWelcomeTour(settings)) {
    container.read(firstLaunchProvider.notifier).set(true);
  }
  if (await appLockIsOn(settings)) container.read(appLockProvider.notifier).lock();
  try {
    await crashReporter.setEnabled(await crashReportsAreOn(settings));
  } catch (_) {}
  // In debug builds errors stay in the console as usual.
  if (firebaseReady && !kDebugMode) reportErrorsTo(crashReporter);
  runApp(UncontrolledProviderScope(container: container, child: const MyDayApp()));
  container.read(startupCleanupProvider);
  // Starts cloud backup; it does nothing until someone signs in.
  container.read(syncControllerProvider);
}

/// Shows the font licences in Settings > About MyDay > View licenses.
Stream<LicenseEntry> _fontLicences() async* {
  const files = {
    'Bodoni Moda': 'BodoniModa-OFL',
    'Caveat': 'Caveat-OFL',
    'Cormorant Garamond': 'CormorantGaramond-OFL',
    'Dancing Script': 'DancingScript-OFL',
    'DM Serif Display': 'DMSerifDisplay-OFL',
    'Homemade Apple': 'HomemadeApple-Apache-2.0',
    'Italiana': 'Italiana-OFL',
    'Manrope': 'Manrope-OFL',
    'Patrick Hand': 'PatrickHand-OFL',
    'Playfair Display': 'PlayfairDisplay-OFL',
    'Poppins': 'Poppins-OFL',
    'Space Mono': 'SpaceMono-OFL',
    'Special Elite': 'SpecialElite-Apache-2.0',
    'Syne': 'Syne-OFL',
  };
  for (final MapEntry(key: font, value: file) in files.entries) {
    final text = await rootBundle.loadString('assets/fonts/licences/$file.txt');
    yield LicenseEntryWithLineBreaks([font], text);
  }
}
