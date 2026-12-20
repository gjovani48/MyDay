// Draws the splash screen images for iOS and Android. Run it after changing
// the logo, name or tagline:
//   flutter test tool/splash_images_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myday/app/theme/app_theme.dart';
import 'package:myday/app/theme/tokens.dart';
import 'package:myday/app/widgets/sunrise.dart';

void main() {
  const colors = MyDayColors.light;

  Future<void> draw(WidgetTester tester, String name, Size size, Widget child) async {
    GoogleFonts.config.allowRuntimeFetching = false;
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: RepaintBoundary(key: key, child: child),
      ),
    );
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pumpAndSettle();

    final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final android = name.replaceAllMapped(RegExp('(?<=.)[A-Z]'), (m) => '_${m[0]}').toLowerCase();
    for (final (scale, suffix, density) in [(1, '', 'm'), (2, '@2x', 'xh'), (3, '@3x', 'xxh')]) {
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: scale.toDouble());
        final png = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
        for (final path in [
          'ios/Runner/Assets.xcassets/$name.imageset/$name$suffix.png',
          'android/app/src/main/res/drawable-${density}dpi/$android.png',
        ]) {
          File(path)
            ..createSync(recursive: true)
            ..writeAsBytesSync(png);
        }
      });
    }
  }

  testWidgets('logo, name and tagline', (tester) async {
    await draw(
      tester,
      'LaunchImage',
      const Size(300, 270),
      Column(
        children: [
          const MyDayLogo(size: 124),
          const SizedBox(height: 24),
          Text(
            'MyDay',
            style: GoogleFonts.manrope(
              fontSize: 46,
              height: 1,
              fontWeight: FontWeight.w800,
              letterSpacing: -1.4,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 22),
          Transform.rotate(
            angle: -0.05,
            child: Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Container(
                  width: 190,
                  height: 9,
                  margin: const EdgeInsets.only(bottom: 3),
                  decoration: BoxDecoration(
                    color: colors.honey.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                Text(
                  'Every day deserves a page.',
                  style: scribbleStyle(colors.scribble, size: 30, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  });

  testWidgets('rising sun', (tester) async {
    await draw(
      tester,
      'LaunchSun',
      const Size(390, 230),
      const CustomPaint(size: Size(390, 230), painter: _SunPainter()),
    );
  });
}

class _SunPainter extends CustomPainter {
  const _SunPainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.clipRect(Offset.zero & size);
    for (final (radius, color) in [
      (210.0, 0xFFEFE7D4),
      (150.0, 0xFFEBDDBB),
      (92.0, 0xFFE6CB8A),
      (44.0, 0xFFD9A441),
    ]) {
      canvas.drawCircle(const Offset(195, 250), radius, Paint()..color = Color(color));
    }
  }

  @override
  bool shouldRepaint(_SunPainter old) => false;
}
