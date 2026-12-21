import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';

final photoPickerProvider = Provider<PhotoPicker>((ref) => PhotoPicker());

/// A photo ready for the page: [path] is what's shown, cropped if the user
/// cropped it, and [original] is the uncropped photo, kept so it can be
/// cropped again later without losing what was cut off.
typedef PickedPhoto = ({String path, String original});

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

  /// Lets the user crop, zoom and rotate a photo for the page, freely or to
  /// a common shape. Null if they cancelled.
  Future<PickedPhoto?> cropPhoto(String original, {required String title}) async {
    const presets = [
      CropAspectRatioPreset.original,
      CropAspectRatioPreset.square,
      CropAspectRatioPreset.ratio4x3,
      CropAspectRatioPreset.ratio3x2,
      CropAspectRatioPreset.ratio16x9,
    ];
    final cropped = await ImageCropper().cropImage(
      sourcePath: original,
      maxWidth: _maxSize,
      maxHeight: _maxSize,
      compressQuality: _quality,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: title,
          lockAspectRatio: false,
          initAspectRatio: CropAspectRatioPreset.original,
          aspectRatioPresets: presets,
        ),
        IOSUiSettings(
          title: title,
          aspectRatioLockEnabled: false,
          // A 4:3 choice also fits a portrait photo as 3:4.
          aspectRatioLockDimensionSwapEnabled: true,
          aspectRatioPresets: presets,
        ),
      ],
    );
    return cropped == null ? null : (path: cropped.path, original: original);
  }

  /// Crops each photo in turn. A photo whose crop is cancelled is left out.
  Future<List<PickedPhoto>> cropEach(List<String> originals, {required String title}) async => [
    for (final original in originals) ?await cropPhoto(original, title: title),
  ];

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
