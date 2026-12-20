import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'features/entries/application/entries_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts are bundled in assets/fonts; never download them.
  GoogleFonts.config.allowRuntimeFetching = false;
  LicenseRegistry.addLicense(_fontLicences);

  final container = ProviderContainer();
  runApp(UncontrolledProviderScope(container: container, child: const MyDayApp()));
  container.read(startupCleanupProvider);
}

/// Shows the font licences in Settings > About MyDay > View licenses.
Stream<LicenseEntry> _fontLicences() async* {
  const files = {
    'Caveat': 'Caveat-OFL',
    'Dancing Script': 'DancingScript-OFL',
    'Manrope': 'Manrope-OFL',
    'Patrick Hand': 'PatrickHand-OFL',
    'Playfair Display': 'PlayfairDisplay-OFL',
    'Poppins': 'Poppins-OFL',
    'Special Elite': 'SpecialElite-Apache-2.0',
  };
  for (final MapEntry(key: font, value: file) in files.entries) {
    final text = await rootBundle.loadString('assets/fonts/licences/$file.txt');
    yield LicenseEntryWithLineBreaks([font], text);
  }
}
