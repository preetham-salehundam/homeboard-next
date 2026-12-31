import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'domain.dart';

class InkPainter extends CustomPainter {
  final List<InkStroke> strokes;
  final List<InkPoint> live;
  final Color color;
  final Set<String> selected;
  final Rect? selection;
  final double logicalHeight;
  InkPainter(
    this.strokes,
    this.live,
    this.color, {
    this.selected = const {},
    this.selection,
    this.logicalHeight = 700,
  });
  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 1200, size.height / logicalHeight);
    final dx = (size.width - 1200 * scale) / 2,
        dy = (size.height - logicalHeight * scale) / 2;
    canvas.save();
    canvas.translate(dx, dy);
    canvas.scale(scale);
    void line(List<InkPoint> points, Color ink) {
      if (points.isEmpty) return;
      final paint = Paint()
        ..color = ink
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke;
      final path = Path()..moveTo(points.first.x, points.first.y);
      for (final p in points.skip(1)) {
        path.lineTo(p.x, p.y);
      }
      if (points.length == 1) {
        canvas.drawCircle(
          Offset(points.first.x, points.first.y),
          1.5,
          Paint()..color = ink,
        );
      } else {
        canvas.drawPath(path, paint);
      }
    }

    for (final s in strokes) {
      line(s.points, selected.contains(s.id) ? const Color(0xFF8AD5BF) : color);
    }
    line(live, color);
    if (selection != null) {
      canvas.drawRect(
        selection!,
        Paint()
          ..color = const Color(0xFF8AD5BF)
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant InkPainter old) => true;
}
