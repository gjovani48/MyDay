// Draws the app icons for iOS and Android. Run it after changing the logo:
//   flutter test tool/app_icon_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/widgets/sunrise.dart';

const _res = 'android/app/src/main/res';
const _iosIcons = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

/// Android screen densities and their scale.
const _densities = {'mdpi': 1.0, 'hdpi': 1.5, 'xhdpi': 2.0, 'xxhdpi': 3.0, 'xxxhdpi': 4.0};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  /// Draws [paint], made for a 100 x 100 grid, at [px] x [px].
  Future<ui.Image> draw(int px, void Function(Canvas canvas) paint) {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder)..scale(px / 100);
    paint(canvas);
    return recorder.endRecording().toImage(px, px);
  }

  void write(String path, List<int> bytes) => File(path)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes);

  Future<Uint8List> png(ui.Image image) async =>
      (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();

  test('iOS icons', () async {
    final contents = jsonDecode(File('$_iosIcons/Contents.json').readAsStringSync()) as Map;
    for (final icon in (contents['images'] as List).cast<Map>()) {
      final points = double.parse((icon['size'] as String).split('x').first);
      final scale = int.parse((icon['scale'] as String).replaceAll('x', ''));
      // Square to the edges: iOS rounds the corners itself.
      final image = await draw((points * scale).round(), (canvas) {
        canvas.drawPaint(Paint()..color = logoCharcoal);
        paintLogoMark(canvas);
      });
      write('$_iosIcons/${icon['filename']}', await _opaquePng(image));
    }
  });

  test('Android icons', () async {
    for (final MapEntry(key: density, value: scale) in _densities.entries) {
      // Android 7 and older: the finished tile.
      final legacy = await draw((48 * scale).round(), (canvas) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(const Rect.fromLTWH(2, 2, 96, 96), const Radius.circular(21)),
          Paint()..color = logoCharcoal,
        );
        canvas
          ..translate(2, 2)
          ..scale(0.96);
        paintLogoMark(canvas);
      });
      write('$_res/mipmap-$density/ic_launcher.png', await png(legacy));

      // Newer: Android puts this on a charcoal background and cuts its own
      // shape, so the drawing stays inside the middle that's always visible.
      final foreground = await draw((108 * scale).round(), (canvas) {
        canvas
          ..translate(50, 50)
          ..scale(0.62)
          ..translate(-50, -55.5);
        paintLogoMark(canvas);
      });
      write('$_res/mipmap-$density/ic_launcher_foreground.png', await png(foreground));
    }
  });
}

/// A PNG without transparency, which the App Store requires. Flutter's own
/// PNGs always have an alpha channel.
Future<Uint8List> _opaquePng(ui.Image image) async {
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final width = image.width, height = image.height;
  final rows = BytesBuilder();
  for (var y = 0; y < height; y++) {
    rows.addByte(0); // no row filter
    for (var i = y * width * 4; i < (y + 1) * width * 4; i += 4) {
      rows.add([rgba[i], rgba[i + 1], rgba[i + 2]]);
    }
  }
  Uint8List uint32(int value) => Uint8List(4)..buffer.asByteData().setUint32(0, value);
  final out = BytesBuilder()..add(const [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  void chunk(String type, List<int> data) {
    final body = [...ascii.encode(type), ...data];
    out
      ..add(uint32(data.length))
      ..add(body)
      ..add(uint32(_crc32(body)));
  }

  // 8 bits per channel, colour type 2 (RGB).
  chunk('IHDR', [...uint32(width), ...uint32(height), 8, 2, 0, 0, 0]);
  chunk('IDAT', zlib.encode(rows.takeBytes()));
  chunk('IEND', const []);
  return out.takeBytes();
}

int _crc32(List<int> bytes) {
  var crc = 0xFFFFFFFF;
  for (final byte in bytes) {
    crc ^= byte;
    for (var bit = 0; bit < 8; bit++) {
      crc = crc.isOdd ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
