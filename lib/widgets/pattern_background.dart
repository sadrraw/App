import 'dart:math' as math;

import 'package:flutter/material.dart';

class PatternBackground extends StatelessWidget {
  const PatternBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(painter: _PatternPainter()),
      ),
    );
  }
}

class _PatternPainter extends CustomPainter {
  const _PatternPainter();

  static const _ink = Color(0x1FE8A9BE);
  static const _cell = 118.0;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = _ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final rows = (size.height / _cell).ceil() + 1;
    final cols = (size.width / _cell).ceil() + 2;

    for (var row = 0; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        if ((row + col) % 3 == 0) continue;

        final x = col * _cell + (row.isOdd ? _cell / 2 : 0);
        final y = row * _cell;
        final variant = ((row * 7 + col * 3) % 7 + 7) % 7;

        canvas.save();
        canvas.translate(x, y);
        _drawIcon(canvas, variant, paint);
        canvas.restore();
      }
    }
  }

  void _drawIcon(Canvas canvas, int variant, Paint paint) {
    switch (variant) {
      case 0:
        _heart(canvas, paint);
        break;
      case 1:
        _bubble(canvas, paint);
        break;
      case 2:
        _gift(canvas, paint);
        break;
      case 3:
        _flower(canvas, paint);
        break;
      case 4:
        _cup(canvas, paint);
        break;
      case 5:
        _calendar(canvas, paint);
        break;
      default:
        _sparkles(canvas, paint);
        break;
    }
  }

  void _heart(Canvas canvas, Paint paint) {
    final path = Path()
      ..moveTo(0, 5)
      ..cubicTo(-9, -1, -8, -8, -3.5, -8)
      ..cubicTo(-1.5, -8, -.4, -6.6, 0, -5.4)
      ..cubicTo(.4, -6.6, 1.5, -8, 3.5, -8)
      ..cubicTo(8, -8, 9, -1, 0, 5)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _bubble(Canvas canvas, Paint paint) {
    final rect = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-8, -7, 16, 11),
      const Radius.circular(4),
    );
    canvas.drawRRect(rect, paint);
    canvas.drawPath(
      Path()
        ..moveTo(-3, 3.5)
        ..lineTo(-4, 7)
        ..lineTo(0, 4),
      paint,
    );
  }

  void _gift(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6.5, -3, 13, 10),
        const Radius.circular(1.5),
      ),
      paint,
    );
    canvas.drawRect(const Rect.fromLTWH(-8, -6, 16, 3.4), paint);
    canvas.drawLine(const Offset(0, -6), const Offset(0, 7), paint);
    canvas.drawOval(const Rect.fromLTWH(-4.5, -9.5, 4.5, 3.5), paint);
    canvas.drawOval(const Rect.fromLTWH(0, -9.5, 4.5, 3.5), paint);
  }

  void _flower(Canvas canvas, Paint paint) {
    const r = 3.2;
    for (var i = 0; i < 5; i++) {
      final angle = i * 2 * math.pi / 5 - math.pi / 2;
      canvas.drawCircle(
        Offset(5.2 * math.cos(angle), 5.2 * math.sin(angle)),
        r,
        paint,
      );
    }
    canvas.drawCircle(Offset.zero, 1.8, paint);
  }

  void _cup(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-6, -4, 10, 10),
        const Radius.circular(2.5),
      ),
      paint,
    );
    canvas.drawArc(
      const Rect.fromLTWH(3, -2.5, 6, 6),
      -1.3,
      2.6,
      false,
      paint,
    );
    canvas.drawLine(const Offset(-2.5, -7.5), const Offset(-2.5, -6), paint);
    canvas.drawLine(const Offset(1, -8), const Offset(1, -6), paint);
    canvas.drawLine(const Offset(-7.5, 8), const Offset(6.5, 8), paint);
  }

  void _calendar(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -6, 14, 13),
        const Radius.circular(2.2),
      ),
      paint,
    );
    canvas.drawLine(const Offset(-7, -1.8), const Offset(7, -1.8), paint);
    canvas.drawLine(const Offset(-3.5, -8), const Offset(-3.5, -5), paint);
    canvas.drawLine(const Offset(3.5, -8), const Offset(3.5, -5), paint);
    final dot = Paint()
      ..color = paint.color
      ..style = PaintingStyle.fill;
    canvas.drawCircle(const Offset(-3, 2), .9, dot);
    canvas.drawCircle(const Offset(1.5, 2), .9, dot);
  }

  void _sparkles(Canvas canvas, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(0, -7)
        ..quadraticBezierTo(1, -1, 6, 0)
        ..quadraticBezierTo(1, 1, 0, 7)
        ..quadraticBezierTo(-1, 1, -6, 0)
        ..quadraticBezierTo(-1, -1, 0, -7),
      paint,
    );
    canvas.drawLine(const Offset(6.5, -6), const Offset(6.5, -2), paint);
    canvas.drawLine(const Offset(4.5, -4), const Offset(8.5, -4), paint);
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) => false;
}
