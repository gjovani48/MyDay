import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/entries/application/entries_providers.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts are bundled in assets/fonts; never download them.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(_fontLicences);

  try {
    // Works offline. Only sign-in and cloud backup need it, so the diary
    // still opens if it fails.
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  } catch (_) {}

  final container = ProviderContainer();
  runApp(UncontrolledProviderScope(container: container, child: const MyDayApp()));
  container.read(startupCleanupProvider);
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
