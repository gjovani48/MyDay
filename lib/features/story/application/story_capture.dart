import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Stories are laid out at this size and saved three times larger, which is
/// exactly 1080 x 1920 on every phone.
const storySize = Size(360, 640);
const storyPixelRatio = 3.0;

/// Turns the [RepaintBoundary] with [key] into a PNG. Its on-screen scale
/// doesn't matter: it's drawn again at full size.
Future<Uint8List> captureStory(GlobalKey key) async {
  await _photosReady();
  final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await boundary.toImage(pixelRatio: storyPixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Waits for photos still being decoded, so none is missing from the story.
/// Gives up after 5 seconds rather than leaving the user stuck.
Future<void> _photosReady() async {
  for (var i = 0; i < 50 && imageCache.pendingImageCount > 0; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 100));
  }
  WidgetsBinding.instance.scheduleFrame();
  await WidgetsBinding.instance.endOfFrame;
}
