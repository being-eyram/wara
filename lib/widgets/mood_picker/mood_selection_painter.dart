import 'package:flutter/material.dart';

class MoodSelectionPainter extends CustomPainter {
  final Offset? offset;
  final Color? color;
  final double scale;

  MoodSelectionPainter({this.offset, this.color, this.scale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    if (offset == null) return;

    final paint = Paint()
      ..color = color ?? Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    final radiusX = 35.0 * scale;
    final radiusY = 35.0 / scale;

    canvas.save();
    canvas.translate(offset!.dx, offset!.dy);
    // canvas.scale(scale, 1 / scale);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radiusX * 2,
        height: radiusY * 2,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant MoodSelectionPainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.color != color ||
        oldDelegate.scale != scale;
  }
}