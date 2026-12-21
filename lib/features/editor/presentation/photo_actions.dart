import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../entries/data/blocks.dart';
import '../application/editor_controller.dart';
import '../data/photo_picker.dart';

/// Runs a photo action and explains if it fails, most often because the user
/// turned off camera or photo access.
Future<void> runPhotoAction(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
  } on Exception {
    if (!context.mounted) return;
    // A dialog, because a snack bar would be hidden behind the sheet.
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(context.l10n.photoError),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text(context.l10n.close)),
        ],
      ),
    );
  }
}

/// Picks photos from the gallery (or takes one), lets the user crop each, and
/// adds them to the page after the block [afterId].
Future<void> addPagePhotos(
  BuildContext context,
  WidgetRef ref,
  EditorArgs args, {
  bool camera = false,
  String? afterId,
}) {
  final (picker, controller, title) = _tools(context, ref, args);
  return runPhotoAction(context, () async {
    final paths = camera ? [?await picker.pickOne(camera: true)] : await picker.pickMany();
    final photos = await picker.cropEach(paths, title: title);
    await controller.addPhotos(photos, afterId: afterId);
  });
}

/// Picks a photo, lets the user crop it, and puts it into the photo box
/// [blockId]: an empty one, or in place of its photo.
Future<void> pickPhotoInto(BuildContext context, WidgetRef ref, EditorArgs args, String blockId) {
  final (picker, controller, title) = _tools(context, ref, args);
  return runPhotoAction(context, () => _pickInto(picker, controller, title, blockId));
}

/// Crops a page photo again, starting from the uncropped original so nothing
/// cut off before is lost. If the photo's file is gone, picks a new one.
Future<void> recropPhoto(BuildContext context, WidgetRef ref, EditorArgs args, PhotoBlock block) {
  final (picker, controller, title) = _tools(context, ref, args);
  return runPhotoAction(context, () async {
    final original = await controller.uncroppedPhotoPath(block.photoId);
    if (original == null) return _pickInto(picker, controller, title, block.id);
    final photo = await picker.cropPhoto(original, title: title);
    if (photo != null) await controller.fillPhoto(block.id, photo);
  });
}

/// Read before any await, while the widget is surely still there.
(PhotoPicker, EditorController, String) _tools(
  BuildContext context,
  WidgetRef ref,
  EditorArgs args,
) => (
  ref.read(photoPickerProvider),
  ref.read(editorControllerProvider(args).notifier),
  context.l10n.cropPhotoTitle,
);

Future<void> _pickInto(
  PhotoPicker picker,
  EditorController controller,
  String title,
  String blockId,
) async {
  final path = await picker.pickOne();
  if (path == null) return;
  final photo = await picker.cropPhoto(path, title: title);
  if (photo != null) await controller.fillPhoto(blockId, photo);
}
