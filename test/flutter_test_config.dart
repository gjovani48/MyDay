import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Runs before every test file (Flutter picks this file up by name).
///
/// Picture tests compare with images drawn on Jov's Mac. Another Mac, such as
/// CI's, draws the edges of text a few pixels differently, so a difference of
/// up to 0.1% of an image is allowed. Any real change to a story layout moves
/// far more than that.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = _TolerantComparator(local.basedir.resolve('golden_test.dart'));
  }
  await testMain();
}

class _TolerantComparator extends LocalFileComparator {
  _TolerantComparator(super.testFile);

  /// The share of pixels allowed to differ (0.1%).
  static const _tolerance = 0.001;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    try {
      if (result.passed || result.diffPercent <= _tolerance) return true;
      throw FlutterError(await generateFailureOutput(result, golden, basedir));
    } finally {
      result.dispose();
    }
  }
}
