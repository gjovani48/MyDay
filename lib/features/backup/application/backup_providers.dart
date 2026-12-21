import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/utils/clock.dart';
import '../../entries/application/entries_providers.dart';
import '../data/backup_files.dart';
import '../data/backup_service.dart';

final backupServiceProvider = Provider<BackupService>(
  (ref) => BackupService(
    ref.watch(databaseProvider),
    documentsDir: () => ref.read(documentsDirProvider.future),
    tempDir: getTemporaryDirectory,
    clock: ref.watch(clockProvider),
  ),
);

final backupFilesProvider = Provider<BackupFiles>((ref) => BackupFiles());
