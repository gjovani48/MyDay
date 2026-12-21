import 'package:flutter_riverpod/flutter_riverpod.dart';

/// True when Firebase started (set in main). False in tests and when the
/// build has no Firebase settings: the diary works, sign-in and cloud backup
/// don't.
final firebaseReadyProvider = Provider<bool>((ref) => false);
