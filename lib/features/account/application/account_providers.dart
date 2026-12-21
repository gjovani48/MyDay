import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/firebase/firebase_ready.dart';
import '../../../firebase_options.dart';
import '../../settings/application/settings_providers.dart';
import '../../settings/data/settings_repository.dart';
import '../data/auth_service.dart';
import '../data/profile_repository.dart';

final authServiceProvider = Provider<AuthService>(
  (ref) => ref.watch(firebaseReadyProvider)
      ? FirebaseAuthService(iosClientId: DefaultFirebaseOptions.currentPlatform.iosClientId)
      : const OfflineAuthService(),
);

/// Who is signed in, or null.
final accountProvider = StreamProvider<Account?>((ref) => ref.watch(authServiceProvider).watch());

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(databaseProvider)),
);

/// The signed-in person as saved on the phone, with the last backup time.
final profileProvider = StreamProvider<ProfileRow?>(
  (ref) => ref.watch(profileRepositoryProvider).watch(),
);

/// Back up automatically after edits (on unless turned off).
final autoBackupProvider = StreamProvider<bool>(
  (ref) => ref
      .watch(settingsRepositoryProvider)
      .watch(SettingsRepository.autoBackupKey)
      .map((v) => v != 'false'),
);

Future<void> setAutoBackup(WidgetRef ref, {required bool on}) =>
    ref.read(settingsRepositoryProvider).set(SettingsRepository.autoBackupKey, '$on');
