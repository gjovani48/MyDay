import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../data/entry_style.dart';
import '../data/page_designs.dart';

Paint _fill(int color, [double alpha = 1]) =>
    Paint()..color = Color(color).withValues(alpha: alpha);

Paint _line(int color, double width, [double alpha = 1]) => _fill(color, alpha)
  ..style = PaintingStyle.stroke
  ..strokeWidth = width
  ..strokeCap = StrokeCap.round;

/// The artwork behind a whole page: patterns and edges that stay faint enough
/// to write on.
class DesignPainter extends CustomPainter {
  const DesignPainter(this.id, {this.scale = 1});

  final String id;

  /// Smaller than 1 for thumbnails.
  final double scale;

  @override
  void paint(Canvas canvas, Size box) {
    final design = pageDesigns[id];
    if (design == null) return;
    canvas
      ..save()
      ..clipRect(Offset.zero & box)
      ..scale(scale);
    final size = box / scale;
    _pattern(canvas, size);
    if (design.panel case final panel?) {
      final sheet = Rect.fromLTRB(12, 14, size.width - 12, size.height + 20);
      canvas
        ..drawShadow(Path()..addRect(sheet), Colors.black54, 5, false)
        ..drawRect(sheet, _fill(panel));
    }
    canvas.restore();
  }

  void _pattern(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    switch (id) {
      case 'film-roll':
        for (var y = 10.0; y < h; y += 21) {
          for (final x in [8.0, w - 18]) {
            canvas.drawRRect(
              RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 10, 9), const Radius.circular(2)),
              _fill(0xFFF3F1EC, 0.85),
            );
          }
        }
      case 'swiss-grid':
        for (var x = 39.0; x < w; x += 39) {
          canvas.drawLine(Offset(x, 0), Offset(x, h), _line(0xFFF0EEE9, 1));
        }
        for (var y = 42.0; y < h; y += 42) {
          canvas.drawLine(Offset(0, y), Offset(w, y), _line(0xFFF0EEE9, 1));
        }
      case 'polaroid-wall':
        _dots(canvas, size, 8, 1.2, _fill(0xFF7A5330, 0.16));
      case 'bake-notes':
        _dots(canvas, size, 15, 1.6, _fill(0xFFEED9BF, 0.7));
      case 'moon-journal':
        // A fixed seed keeps the stars still between repaints.
        final random = Random(4);
        for (var i = 0; i < w * h / 6500; i++) {
          canvas.drawCircle(
            Offset(random.nextDouble() * w, random.nextDouble() * h),
            0.5 + random.nextDouble() * 0.9,
            _fill(0xFFE9D9A6, 0.35 + random.nextDouble() * 0.4),
          );
        }
      case 'slow-morning':
        // The ring a wet cup leaves behind.
        final cup = Offset(w - 22, 34);
        canvas
          ..drawArc(
            Rect.fromCircle(center: cup, radius: 78),
            0.1,
            5.6,
            false,
            _line(0xFFB58C66, 9, 0.3),
          )
          ..drawCircle(cup, 70, _line(0xFFB58C66, 2, 0.3));
      case 'cover-story':
        _mountains(canvas, size);
      case 'in-bloom':
        canvas.drawRRect(
          RRect.fromRectAndCorners(
            Rect.fromLTRB(10, 12, w - 10, h + 30),
            topLeft: Radius.circular(w / 2),
            topRight: Radius.circular(w / 2),
          ),
          _line(0xFF9FAE97, 1),
        );
      case 'mood-aura':
        for (final (color, x, y) in const [
          (0xFFF3C6B5, 0.28, 0.24),
          (0xFFC9D6F0, 0.82, 0.46),
          (0xFFF2DFA7, 0.4, 0.7),
          (0xFFCFE3CF, 0.85, 0.9),
        ]) {
          final center = Offset(w * x, h * y);
          final radius = w * 0.5;
          canvas.drawCircle(
            center,
            radius,
            Paint()
              ..shader = RadialGradient(colors: [Color(color), Color(color).withValues(alpha: 0)])
                  .createShader(Rect.fromCircle(center: center, radius: radius)),
          );
        }
      case 'linen-list':
        for (var x = 0.0; x < w; x += 4) {
          canvas.drawLine(Offset(x, 0), Offset(x, h), _line(0xFF8B7550, 0.6, 0.12));
        }
        for (var y = 0.0; y < h; y += 4) {
          canvas.drawLine(Offset(0, y), Offset(w, y), _line(0xFF8B7550, 0.6, 0.12));
        }
      case 'postcard':
        // The striped edge of an airmail envelope.
        for (var (i, x) = (0, -20.0); x < w + 20; i++, x += 22) {
          canvas.drawPath(
            Path()..addPolygon([
              Offset(x + 8, 0),
              Offset(x + 20, 0),
              Offset(x + 12, 10),
              Offset(x, 10),
            ], true),
            _fill(i.isEven ? 0xFFC4584A : 0xFF2C3A4F, 0.75),
          );
        }
      case 'duotone':
        const heights = [0.42, 0.28, 0.5, 0.36, 0.55, 0.3, 0.46, 0.25, 0.4];
        final width = w / heights.length;
        for (final (i, tall) in heights.indexed) {
          canvas.drawRect(
            Rect.fromLTRB(i * width + 2, h * (1 - tall), (i + 1) * width - 2, h),
            _fill(0xFF47452B, 0.75),
          );
        }
        canvas.drawCircle(Offset(w * 0.75, h * 0.2), w * 0.17, _fill(0xFF3F4528, 0.45));
      case 'trail-log':
        // Continues the banner's contour lines, very faintly.
        for (var y = 30.0; y < h; y += 46) {
          canvas.drawPath(_wave(w, y, 12), _line(0xFFB9C7AE, 1, 0.3));
        }
      case 'run-splits':
        final glow = Offset(w * 0.85, 90);
        canvas.drawCircle(
          glow,
          230,
          Paint()
            ..shader = const RadialGradient(colors: [Color(0xFF6B3322), Color(0x006B3322)])
                .createShader(Rect.fromCircle(center: glow, radius: 230)),
        );
      case 'match-day':
        for (var y = 0.0; y < h; y += 120) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 60), _fill(0xFF255532));
        }
        final chalk = _line(0xFFCFE6C9, 1.5, 0.16);
        final pitch = Rect.fromLTRB(14, 16, w - 14, h - 16);
        canvas
          ..drawRect(pitch, chalk)
          ..drawLine(pitch.centerLeft, pitch.centerRight, chalk)
          ..drawCircle(pitch.center, 56, chalk)
          ..drawRect(Rect.fromLTWH(w / 2 - 76, 16, 152, 66), chalk)
          ..drawRect(Rect.fromLTWH(w / 2 - 76, h - 82, 152, 66), chalk);
      case 'yoga-flow':
        final center = Offset(w - 62, 74);
        for (var i = 0; i < 6; i++) {
          canvas
            ..save()
            ..translate(center.dx, center.dy)
            ..rotate(i * pi / 6)
            ..drawOval(
              Rect.fromCenter(center: Offset.zero, width: 226, height: 72),
              _line(0xFFC9A9B5, 1, 0.55),
            )
            ..restore();
        }
      case 'recipe-card':
        for (var x = 0.0; x < w; x += 32) {
          canvas.drawRect(Rect.fromLTWH(x, 0, 16, h), _fill(0xFFE3A596, 0.35));
        }
        for (var y = 0.0; y < h; y += 32) {
          canvas.drawRect(Rect.fromLTWH(0, y, w, 16), _fill(0xFFE3A596, 0.35));
        }
    }
  }

  static void _dots(Canvas canvas, Size size, double gap, double radius, Paint paint) {
    for (var y = gap; y < size.height; y += gap) {
      for (var x = gap; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), radius, paint);
      }
    }
  }

  static void _mountains(Canvas canvas, Size size) {
    Path ridge(List<double> tops) {
      final path = Path()..moveTo(0, size.height);
      for (final (i, top) in tops.indexed) {
        path.lineTo(size.width * i / (tops.length - 1), size.height * top);
      }
      return path..lineTo(size.width, size.height);
    }

    canvas
      ..drawPath(ridge(const [0.6, 0.42, 0.54, 0.34, 0.5, 0.44, 0.56]), _fill(0xFF3A443E))
      ..drawPath(ridge(const [0.76, 0.62, 0.74, 0.64, 0.78]), _fill(0xFF2B342E));
  }

  @override
  bool shouldRepaint(DesignPainter old) => old.id != id || old.scale != scale;
}

Path _wave(double width, double y, double height) => Path()
  ..moveTo(0, y)
  ..cubicTo(width * 0.25, y - height, width * 0.4, y + height * 1.6, width * 0.62, y)
  ..cubicTo(width * 0.78, y - height * 1.5, width * 0.9, y + height, width, y + height * 0.4);

/// The picture at the top of a designed page. Takes no space if the design
/// doesn't have one.
class DesignBanner extends StatelessWidget {
  const DesignBanner({super.key, required this.style});

  final EntryStyle style;

  @override
  Widget build(BuildContext context) {
    final height = style.background.design?.bannerHeight ?? 0;
    if (height == 0) return const SizedBox.shrink();
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: _BannerPainter(style.background.designId!)),
    );
  }
}

class _BannerPainter extends CustomPainter {
  const _BannerPainter(this.id);

  final String id;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    // Maps fill the width; pictures stay in proportion, 320 wide and centred.
    if (id == 'trail-log' || id == 'ride-report') {
      canvas.scale(size.width / 320, 1);
    } else {
      canvas.translate((size.width - 320) / 2, 0);
    }
    switch (id) {
      case 'pressed-flowers':
        _sprig(canvas, const Offset(62, 128), -0.2, 1);
        _sprig(canvas, const Offset(250, 128), 0.28, 0.85);
      case 'moon-journal':
        _moon(canvas);
      case 'in-bloom':
        _flowers(canvas);
      case 'day-receipt':
        _barcode(canvas);
      case 'adventure-ticket':
        _route(canvas);
      case 'dear-me':
        _seal(canvas);
      case 'sunday-paper':
        canvas
          ..drawLine(const Offset(8, 20), const Offset(312, 20), _line(0xFF1F2421, 3))
          ..drawLine(const Offset(8, 25), const Offset(312, 25), _line(0xFF1F2421, 1));
      case 'postcard':
        _stamp(canvas);
      case 'gratitude-bloom':
        _bloom(canvas);
      case 'trail-log':
        _trail(canvas);
      case 'ride-report':
        _ride(canvas);
      case 'today-i-ate':
        _plateChart(canvas);
      case 'table-for-two':
        _dinner(canvas);
      case 'bake-notes':
        _loaf(canvas);
    }
    canvas.restore();
  }

  static void _sprig(Canvas canvas, Offset base, double lean, double scale) {
    canvas
      ..save()
      ..translate(base.dx, base.dy)
      ..rotate(lean)
      ..scale(scale)
      ..drawLine(Offset.zero, const Offset(0, -106), _line(0xFF7E8F6E, 1.4));
    for (var i = 0; i < 5; i++) {
      for (final side in [-1.0, 1.0]) {
        final y = -18.0 - i * 18 - (side > 0 ? 8 : 0);
        final leaf = Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(side * 18, y - 2, side * 17, y - 20)
          ..quadraticBezierTo(side * 2, y - 16, 0, y);
        canvas
          ..drawPath(leaf, _fill(0xFFC9D1BC, 0.8))
          ..drawPath(leaf, _line(0xFF7E8F6E, 1));
      }
    }
    canvas
      ..drawCircle(const Offset(0, -110), 6, _fill(0xFFE3B7A8))
      ..restore();
  }

  static void _moon(Canvas canvas) {
    for (var i = 0; i < 7; i++) {
      final center = Offset(40.0 + i * 40, 26);
      canvas
        ..drawCircle(center, 10, _fill(0xFFE9D9A6))
        ..save()
        ..clipPath(Path()..addOval(Rect.fromCircle(center: center, radius: 10)));
      // The shadow slides across, leaving a full moon in the middle.
      if (i != 3) {
        canvas.drawCircle(
          center + Offset((i < 3 ? -1 : 1) * (4.0 + (i < 3 ? i : 6 - i) * 5), 0),
          10,
          _fill(0xFF26305A),
        );
      }
      canvas.restore();
    }
    const center = Offset(160, 126);
    canvas
      ..drawCircle(center, 78, _fill(0xFFE9D9A6, 0.12))
      ..drawCircle(center, 62, _fill(0xFFE9D9A6))
      ..drawCircle(center + const Offset(-22, -14), 9, _fill(0xFFD6C48E))
      ..drawCircle(center + const Offset(21, -22), 6, _fill(0xFFD6C48E))
      ..drawCircle(center + const Offset(15, 20), 13, _fill(0xFFD6C48E));
  }

  static void _flowers(Canvas canvas) {
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        const Rect.fromLTWH(50, 26, 220, 200),
        topLeft: const Radius.circular(110),
        topRight: const Radius.circular(110),
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6),
      ),
      _fill(0xFFE9DFD2),
    );
    for (final (x, y, petal) in const [
      (115.0, 102.0, 0xFFE7C1B5),
      (178.0, 76.0, 0xFFF1E2C4),
      (212.0, 136.0, 0xFFD9B3A6),
    ]) {
      canvas.drawLine(Offset(x, y), Offset(x + 2, 226), _line(0xFF7E9A7E, 2));
      for (var i = 0; i < 6; i++) {
        canvas.drawCircle(Offset(x, y) + Offset.fromDirection(i * pi / 3, 11), 7.5, _fill(petal));
      }
      canvas.drawCircle(Offset(x, y), 5, _fill(0xFFD9A441));
    }
  }

  static void _barcode(Canvas canvas) {
    final random = Random(12);
    for (var x = 60.0; x < 258;) {
      final width = 1.0 + random.nextInt(3);
      canvas.drawRect(Rect.fromLTWH(x, 30, width, 38), _fill(0xFF1F2421));
      x += width + 1.5 + random.nextInt(2);
    }
  }

  static void _route(Canvas canvas) {
    final path = Path()
      ..moveTo(34, 78)
      ..quadraticBezierTo(160, -8, 286, 78);
    _dashes(canvas, path, _line(0xFFCFE0CF, 2));
    canvas
      ..drawCircle(const Offset(34, 78), 5, _fill(0xFFD9A441))
      ..drawCircle(const Offset(286, 78), 5, _line(0xFFD9A441, 2.5))
      // A paper plane at the top of the arc.
      ..drawPath(
        Path()..addPolygon(const [
          Offset(142, 26),
          Offset(184, 36),
          Offset(142, 46),
          Offset(152, 36),
        ], true),
        _fill(0xFFF6F1E6),
      );
  }

  static void _dashes(Canvas canvas, Path path, Paint paint) {
    for (final part in path.computeMetrics()) {
      for (var at = 0.0; at < part.length; at += 9) {
        canvas.drawPath(part.extractPath(at, at + 4), paint);
      }
    }
  }

  static void _seal(Canvas canvas) {
    const center = Offset(272, 54);
    canvas
      ..drawCircle(center, 25, _fill(0xFFA8402F))
      ..drawCircle(center, 18, _line(0xFFE0897B, 1.2, 0.8))
      // A small sun, like the logo's.
      ..drawArc(
        Rect.fromCircle(center: center + const Offset(0, 5), radius: 8),
        pi,
        pi,
        true,
        _fill(0xFFF6D9D2),
      );
    for (var i = 1; i < 6; i++) {
      final way = Offset.fromDirection(pi + i * pi / 6);
      canvas.drawLine(
        center + const Offset(0, 5) + way * 11,
        center + const Offset(0, 5) + way * 14,
        _line(0xFFF6D9D2, 1.6),
      );
    }
  }

  static void _stamp(Canvas canvas) {
    const stamp = Rect.fromLTWH(236, 28, 58, 68);
    _dashes(canvas, Path()..addRect(stamp), _line(0xFFC4584A, 2));
    canvas
      ..save()
      ..clipRect(stamp.deflate(6))
      ..drawRect(stamp, _fill(0xFFF0C48E))
      ..drawCircle(const Offset(265, 66), 10, _fill(0xFFFBE9C8))
      ..drawRect(const Rect.fromLTWH(236, 68, 58, 30), _fill(0xFF8C5A45))
      ..restore();
    final ink = _line(0xFF2C3A4F, 1.3, 0.6);
    canvas.drawCircle(const Offset(204, 66), 22, ink);
    for (var i = 0; i < 4; i++) {
      canvas.drawPath(
        Path()
          ..moveTo(226, 54.0 + i * 8)
          ..quadraticBezierTo(238, 48.0 + i * 8, 248, 54.0 + i * 8)
          ..quadraticBezierTo(258, 60.0 + i * 8, 268, 54.0 + i * 8),
        ink,
      );
    }
  }

  static void _bloom(Canvas canvas) {
    const center = Offset(160, 102);
    for (final (i, color) in const [
      0xFFEFC9B8,
      0xFFEFDDAE,
      0xFFD6DFC8,
      0xFFD5DAE4,
      0xFFE6D0DA,
    ].indexed) {
      canvas.drawCircle(
        center + Offset.fromDirection(-pi / 2 + i * 2 * pi / 5, 50),
        35,
        _fill(color),
      );
    }
    canvas.drawCircle(center, 20, _fill(0xFFD9A441));
  }

  static void _trail(Canvas canvas) {
    for (var y = 30.0; y < 220; y += 24) {
      canvas.drawPath(_wave(320, y, 14), _line(0xFFB9C7AE, 1.2));
    }
    _dashes(
      canvas,
      Path()
        ..moveTo(50, 164)
        ..cubicTo(130, 130, 90, 96, 160, 88)
        ..cubicTo(220, 80, 190, 52, 262, 34),
      _line(0xFFC4584A, 3),
    );
    canvas
      ..drawCircle(const Offset(50, 164), 6, _fill(0xFF243029))
      ..drawPath(
        Path()..addPolygon(const [Offset(264, 12), Offset(256, 36), Offset(272, 36)], true),
        _fill(0xFFC4584A),
      );
  }

  static void _ride(Canvas canvas) {
    Path shore(double y) => _wave(320, y, 5)
      ..lineTo(320, 200)
      ..lineTo(0, 200)
      ..close();
    canvas
      ..drawRect(const Rect.fromLTWH(0, 0, 320, 190), _fill(0xFFD9D3C7))
      ..drawCircle(const Offset(228, 84), 38, _fill(0xFFEFE6D2))
      ..drawPath(shore(112), _fill(0xFF8FA3A0))
      ..drawPath(shore(152), _fill(0xFFD0C5B2));
    final road = Path()
      ..moveTo(40, 170)
      ..cubicTo(70, 120, 60, 96, 140, 88)
      ..cubicTo(230, 84, 210, 60, 284, 30);
    canvas
      ..drawPath(road, _line(0xFFFFFFFF, 8))
      ..drawPath(road, _line(0xFF1F5C7A, 4));
    for (final (at, color) in const [
      (Offset(40, 170), 0xFF1F5C7A),
      (Offset(284, 30), 0xFFD9A441),
    ]) {
      canvas
        ..drawCircle(at, 8, _fill(0xFFFFFFFF))
        ..drawCircle(at, 5.5, _fill(color));
    }
  }

  static void _plateChart(Canvas canvas) {
    const center = Offset(160, 70);
    canvas
      ..drawCircle(center + const Offset(0, 3), 54, _fill(0xFF2F3A2A, 0.08))
      ..drawCircle(center, 54, _fill(0xFFFFFFFF));
    final food = Rect.fromCircle(center: center, radius: 40);
    for (final (start, sweep, color) in const [
      (-0.25, 0.3, 0xFFE8B04B),
      (0.05, 0.32, 0xFF7E9A7E),
      (0.37, 0.38, 0xFFE6A891),
    ]) {
      canvas.drawArc(food, start * 2 * pi, sweep * 2 * pi, true, _fill(color));
    }
    for (final x in [78.0, 242.0]) {
      canvas.drawLine(Offset(x, 34), Offset(x, 108), _line(0xFF7E8C6E, 3));
    }
    for (final x in [71.0, 78.0, 85.0]) {
      canvas.drawLine(Offset(x, 30), Offset(x, 50), _line(0xFF7E8C6E, 2));
    }
  }

  static void _dinner(Canvas canvas) {
    canvas
      ..drawOval(const Rect.fromLTWH(30, 18, 260, 164), _fill(0xFFEFE7DA))
      ..drawOval(const Rect.fromLTWH(84, 48, 152, 102), _fill(0xFFB8642F))
      ..drawCircle(const Offset(200, 72), 12, _fill(0xFF7E9A7E))
      ..drawPath(
        Path()..addPolygon(const [
          Offset(112, 88),
          Offset(132, 110),
          Offset(152, 88),
          Offset(172, 110),
          Offset(190, 88),
          Offset(208, 108),
        ], false),
        _line(0xFFF2DFA7, 6)..strokeJoin = StrokeJoin.round,
      );
  }

  static void _loaf(Canvas canvas) {
    canvas
      ..drawOval(const Rect.fromLTWH(82, 26, 156, 74), _fill(0xFFC98049))
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(82, 62, 156, 48), const Radius.circular(8)),
        _fill(0xFFB8642F),
      )
      ..drawPath(
        Path()
          ..moveTo(114, 48)
          ..quadraticBezierTo(160, 28, 206, 46),
        _line(0xFFE8B04B, 5),
      )
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(70, 110, 180, 9), const Radius.circular(5)),
        _fill(0xFFDCCBB2),
      );
  }

  @override
  bool shouldRepaint(_BannerPainter old) => old.id != id;
}
