import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());

/// Opens the phone's gallery, camera and crop screens. Photos come back
/// already resized to at most 2048 px, at about 85% JPEG quality.
class PhotoPicker {
  static const _maxSize = 2048;
  static const _quality = 85;

  final _picker = ImagePicker();

  /// One photo, or null if the user backed out.
  Future<String?> pickOne({bool camera = false}) async {
    final photo = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: _maxSize.toDouble(),
      maxHeight: _maxSize.toDouble(),
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return photo?.path;
  }

  Future<List<String>> pickMany() async {
    final photos = await _picker.pickMultiImage(
      maxWidth: _maxSize.toDouble(),
      maxHeight: _maxSize.toDouble(),
      imageQuality: _quality,
      requestFullMetadata: false,
    );
    return [for (final p in photos) p.path];
  }

  /// Lets the user move and zoom a photo inside a fixed 16:9 frame.
  Future<String?> cropCover(String path, {required String title}) async {
    final cropped = await ImageCropper().cropImage(
      sourcePath: path,
      aspectRatio: const CropAspectRatio(ratioX: 16, ratioY: 9),
      maxWidth: _maxSize,
      maxHeight: _maxSize,
      compressQuality: _quality,
      uiSettings: [
        AndroidUiSettings(toolbarTitle: title, lockAspectRatio: true, hideBottomControls: true),
        IOSUiSettings(
          title: title,
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );
    return cropped?.path;
  }
}
