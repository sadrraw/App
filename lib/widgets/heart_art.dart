import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class HeartArt extends CustomPainter {
  const HeartArt({this.couple = false});
  final bool couple;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = math.min(size.width / 200, size.height / 160);
    canvas.save();
    canvas.translate((size.width - 200 * scale) / 2,
        (size.height - 160 * scale) * (couple ? 1 : .5));
    canvas.scale(scale);
    if (couple) {
      _pair(canvas);
    } else {
      _hearts(canvas);
    }
    canvas.restore();
  }

  void _oval(Canvas canvas, Rect rect, Gradient gradient) {
    canvas.drawOval(rect, Paint()..shader = gradient.createShader(rect));
  }

  void _heart(Canvas canvas, double left, double top, double scale,
      Gradient gradient, double angle) {
    canvas.save();
    canvas.translate(left, top);
    canvas.scale(scale);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(50, 15)
      ..cubicTo(18, -19, -15, 17, 7, 49)
      ..cubicTo(17, 65, 38, 80, 50, 87)
      ..cubicTo(65, 78, 90, 61, 97, 42)
      ..cubicTo(110, 9, 74, -12, 50, 15)
      ..close();
    canvas.drawShadow(path, Ui.shade, 7, false);
    canvas.drawPath(path, Paint()..shader = gradient.createShader(path.getBounds()));
    canvas.clipPath(path);
    _oval(canvas, const Rect.fromLTWH(53, -5, 42, 23), Ui.highlight);
    _oval(canvas, const Rect.fromLTWH(6, 3, 29, 13), Ui.highlight);
    canvas.restore();
  }

  void _hearts(Canvas canvas) {
    _oval(canvas, const Rect.fromLTWH(5, 105, 195, 52), Ui.halo);
    final arc = Path()
      ..moveTo(-20, 47)
      ..cubicTo(22, 134, 173, 134, 200, 52)
      ..cubicTo(217, 2, 163, -8, 138, 16);
    canvas.drawPath(arc, Paint()
      ..color = Ui.shine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    _heart(canvas, 15, 28, 1.24, Ui.redBall, -.07);
    _heart(canvas, 79, 48, 1.03, Ui.pinkBall, .11);
  }

  void _pair(Canvas canvas) {
    _oval(canvas, const Rect.fromLTWH(128, 125, 112, 92), Ui.pinkBall);
    _oval(canvas, const Rect.fromLTWH(-55, 139, 119, 63), Ui.pinkBall);
    _oval(canvas, const Rect.fromLTWH(26, 89, 68, 137), Ui.redBall);
    _oval(canvas, const Rect.fromLTWH(78, 94, 69, 134), Ui.pinkBall);
    final arm = Path()
      ..moveTo(105, 102)
      ..quadraticBezierTo(93, 139, 52, 146)
      ..cubicTo(31, 157, 72, 175, 117, 130)
      ..quadraticBezierTo(134, 105, 105, 102);
    canvas.drawShadow(arm, Ui.shade, 5, false);
    canvas.drawPath(arm, Paint()..shader = Ui.pinkBall.createShader(arm.getBounds()));
    _oval(canvas, const Rect.fromLTWH(35, 43, 54, 55), Ui.redBall);
    _oval(canvas, const Rect.fromLTWH(85, 47, 53, 54), Ui.pinkBall);
    _heart(canvas, 70, 10, .37, Ui.redBall, .08);
  }

  @override
  bool shouldRepaint(HeartArt oldDelegate) => oldDelegate.couple != couple;
}
