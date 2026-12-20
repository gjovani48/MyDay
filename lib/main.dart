import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Fonts are bundled in assets/fonts; never download them.
  GoogleFonts.config.allowRuntimeFetching = false;
  runApp(const ProviderScope(child: MyDayApp()));
}
