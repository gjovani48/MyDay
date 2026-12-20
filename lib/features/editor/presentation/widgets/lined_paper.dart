import 'package:material_ui/material_ui.dart';

/// Page paper colours. Pages keep their own light paper in dark mode too:
/// the app chrome is calm, the pages are the colourful part.
abstract final class PaperColors {
  static const paper = Color(0xFFFFFDF8);
  static const line = Color(0xFFE9E2D8);
  static const margin = Color(0x33C2513C);
}

/// Draws ruled lines [lineHeight] apart, starting at [top], and a faint
/// margin line on the left, like a notebook page.
class LinedPaperPainter extends CustomPainter {
  const LinedPaperPainter({required this.lineHeight, required this.top});

  final double lineHeight;
  final double top;

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = PaperColors.line
      ..strokeWidth = 1;
    for (var y = top + lineHeight; y < size.height; y += lineHeight) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final margin = Paint()
      ..color = PaperColors.margin
      ..strokeWidth = 1.5;
    canvas.drawLine(const Offset(14, 0), Offset(14, size.height), margin);
  }

  @override
  bool shouldRepaint(LinedPaperPainter old) =>
      old.lineHeight != lineHeight || old.top != top;
}
