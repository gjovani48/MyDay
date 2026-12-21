import 'dart:io';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Hands a backup file to the phone, and lets the user choose one. Kept apart
/// from [BackupService] so tests can replace the phone's sheets.
class BackupFiles {
  /// Opens the share sheet, where "Save to Files" keeps the backup.
  Future<void> share(File file, {Rect? origin}) => SharePlus.instance.share(
    ShareParams(
      files: [XFile(file.path, mimeType: 'application/zip')],
      sharePositionOrigin: origin,
    ),
  );

  /// Lets the user choose a file and returns a path to a copy of it, or null.
  /// Any kind of file can be chosen: phones don't know the `.myday` type, and
  /// the backup checks what's inside anyway.
  Future<String?> pick() async {
    final file = await FilePicker.pickFile();
    if (file == null) return null;
    if (file.path case final path?) return path;
    final copy = File('${(await getTemporaryDirectory()).path}/import.myday');
    return (await copy.writeAsBytes(await file.readAsBytes(), flush: true)).path;
  }
}
