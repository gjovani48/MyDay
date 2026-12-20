import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../../../app/theme/tokens.dart';
import '../../../app/widgets/journal_paper.dart';
import '../data/blocks.dart';

/// Cuts out or frames a photo in the page. [caption] goes under the photo, or
/// onto the white edge of a polaroid.
class PhotoFrame extends StatelessWidget {
  const PhotoFrame({super.key, required this.block, required this.photo, this.caption});

  final PhotoBlock block;
  final Widget photo;
  final Widget? caption;

  /// Handwriting on a polaroid's white edge, whatever the page's font and ink.
  static final captionStyle = scribbleStyle(const Color(0xFF2E3430), size: 20);

  @override
  Widget build(BuildContext context) {
    if (block.shape == PhotoShape.polaroid) {
      // Neighbouring photos lean different ways, but each always the same way.
      final left = block.id.codeUnits.fold(0, (sum, c) => sum + c).isEven;
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.md),
        child: Transform.rotate(
          angle: left ? -0.04 : 0.035,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, Space.sm),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(color: Color(0x331F2421), blurRadius: 12, offset: Offset(0, 5)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    photo,
                    const SizedBox(height: Space.sm),
                    caption ?? const SizedBox(height: Space.md),
                  ],
                ),
              ),
              const Positioned(top: -9, child: WashiTape(angle: 0.04)),
            ],
          ),
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: switch (block.shape) {
            PhotoShape.square => BorderRadius.circular(2),
            PhotoShape.arch => const BorderRadius.vertical(
              top: Radius.circular(400),
              bottom: Radius.circular(8),
            ),
            _ => BorderRadius.circular(Radii.photo),
          },
          child: photo,
        ),
        if (caption case final caption?) ...[const SizedBox(height: Space.xs), caption],
      ],
    );
  }
}

/// A small drawn landscape that stands in for a photo in template previews:
/// a sunset in an arch, hills in every other shape.
class SampleScene extends StatelessWidget {
  const SampleScene({super.key, required this.shape});

  final PhotoShape shape;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: shape == PhotoShape.arch ? 260 : 150,
    width: double.infinity,
    child: CustomPaint(painter: _ScenePainter(sunset: shape == PhotoShape.arch)),
  );
}

class _ScenePainter extends CustomPainter {
  const _ScenePainter({required this.sunset});

  final bool sunset;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final colors = sunset
        ? const [0xFFE8B37A, 0xFFF2D2A6, 0xFFFBE9C8, 0xFF8C5A45, 0xFF5E3B30]
        : const [0xFF8E9A93, 0xFFC9CFC8, 0xFFEFE6D2, 0xFF6F7C74, 0xFF46524A];
    final [top, bottom, sun, far, near] = [for (final c in colors) Color(c)];
    Path hill(double left, double peak, double right) => Path()
      ..moveTo(0, h * left)
      ..quadraticBezierTo(w * 0.45, h * peak, w, h * right)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas
      ..drawRect(
        Offset.zero & size,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, bottom],
          ).createShader(Offset.zero & size),
      )
      ..drawCircle(
        Offset(w * (sunset ? 0.5 : 0.72), h * (sunset ? 0.6 : 0.34)),
        h * (sunset ? 0.13 : 0.15),
        Paint()..color = sun,
      )
      ..drawPath(hill(0.72, 0.4, 0.64), Paint()..color = far)
      ..drawPath(hill(0.8, 0.92, 0.7), Paint()..color = near);
  }

  @override
  bool shouldRepaint(_ScenePainter old) => old.sunset != sunset;
}
