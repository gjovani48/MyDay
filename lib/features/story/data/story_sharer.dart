import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

final storySharerProvider = Provider<StorySharer>((ref) => StorySharer());

/// Hands a finished story image to the phone: its share sheet or Photos.
class StorySharer {
  /// [origin] is the button's position, where iPads attach the share sheet.
  Future<void> share(Uint8List png, {Rect? origin}) async {
    final file = await _write(png);
    // The file stays until the next story replaces it: the app it was shared
    // to may still be reading it.
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        sharePositionOrigin: origin,
      ),
    );
  }

  /// Returns false if the user hasn't allowed adding to Photos.
  Future<bool> saveToPhotos(Uint8List png) async {
    if (!await Gal.hasPermission() && !await Gal.requestPermission()) return false;
    final file = await _write(png);
    try {
      await Gal.putImage(file.path);
    } finally {
      await file.delete();
    }
    return true;
  }

  Future<File> _write(Uint8List png) async {
    final dir = await getTemporaryDirectory();
    return File('${dir.path}/myday-story.png').writeAsBytes(png, flush: true);
  }
}
