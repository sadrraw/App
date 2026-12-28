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

  static const _shadeA = Color(0x38E8A9BE);
  static const _shadeB = Color(0x2AE8A9BE);
  static const _cell = 44.0;
  static const _variantCount = 18;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final rows = (size.height / _cell).ceil() + 1;
    final cols = (size.width / _cell).ceil() + 2;

    for (var row = 0; row < rows; row++) {
      for (var col = -1; col < cols; col++) {
        final hash = _hash(row, col);
        final shiftHash = _hash(row * 3 + 7, col * 5 - 4);
        final jitterX =
            (((shiftHash & 0xFFFF) / 0xFFFF) * 2 - 1) * _cell * 0.28;
        final jitterY =
            ((((shiftHash >> 16) & 0xFFFF) / 0xFFFF) * 2 - 1) * _cell * 0.28;
        final x = col * _cell + _cell * 0.5 + jitterX;
        final y = row * _cell + _cell * 0.5 + jitterY;
        final variant = hash % _variantCount;
        final shade = ((hash ~/ _variantCount) & 1) == 0 ? _shadeA : _shadeB;
        final scale = 1.0 + ((hash ~/ 7) % 8) * 0.05;
        final rotation = ((hash ~/ 13) % 8 - 4) * 0.075;

        paint.color = shade;

        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(rotation);
        canvas.scale(scale);
        _drawIcon(canvas, variant, paint);
        canvas.restore();
      }
    }
  }

  int _hash(int row, int col) {
    final value = row * 374761393 + col * 668265263 + row * col * 1274126177;
    final mixed = (value ^ (value >> 15)) * 2246822519;
    return (mixed ^ (mixed >> 13)) & 0x7fffffff;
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
      case 6:
        _sparkles(canvas, paint);
        break;
      case 7:
        _camera(canvas, paint);
        break;
      case 8:
        _pin(canvas, paint);
        break;
      case 9:
        _smiley(canvas, paint);
        break;
      case 10:
        _star(canvas, paint);
        break;
      case 11:
        _musicNote(canvas, paint);
        break;
      case 12:
        _ticket(canvas, paint);
        break;
      case 14:
        _moon(canvas, paint);
        break;
      case 15:
        _paw(canvas, paint);
        break;
      case 16:
        _balloon(canvas, paint);
        break;
      case 17:
        _diamond(canvas, paint);
        break;
      default:
        _bag(canvas, paint);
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

  void _camera(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -5, 16, 11.5),
        const Radius.circular(2.5),
      ),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(-4, -5)
        ..lineTo(-3, -7.5)
        ..lineTo(3, -7.5)
        ..lineTo(4, -5),
      paint,
    );
    canvas.drawCircle(const Offset(0, .8), 3.2, paint);
  }

  void _pin(Canvas canvas, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(0, 8)
        ..cubicTo(-2.5, 4.5, -6.5, 1, -6.5, -2.5)
        ..cubicTo(-6.5, -6.2, -3.6, -8.5, 0, -8.5)
        ..cubicTo(3.6, -8.5, 6.5, -6.2, 6.5, -2.5)
        ..cubicTo(6.5, 1, 2.5, 4.5, 0, 8)
        ..close(),
      paint,
    );
    canvas.drawCircle(const Offset(0, -2.5), 2.2, paint);
  }

  void _smiley(Canvas canvas, Paint paint) {
    canvas.drawCircle(Offset.zero, 8, paint);
    canvas.drawCircle(const Offset(-2.8, -2), .8, paint);
    canvas.drawCircle(const Offset(2.8, -2), .8, paint);
    canvas.drawArc(
      const Rect.fromLTWH(-4.5, -2, 9, 7),
      0.35,
      math.pi - 0.7,
      false,
      paint,
    );
  }

  void _star(Canvas canvas, Paint paint) {
    final path = Path();
    const outer = 8.5;
    const inner = 3.8;
    for (var i = 0; i < 10; i++) {
      final radius = i.isEven ? outer : inner;
      final angle = i * math.pi / 5 - math.pi / 2;
      final point = Offset(
        radius * math.cos(angle),
        radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  void _musicNote(Canvas canvas, Paint paint) {
    canvas.drawLine(const Offset(-1, 5.5), const Offset(-3, -5), paint);
    canvas.drawLine(const Offset(-3, -5), const Offset(6, -7), paint);
    canvas.drawLine(const Offset(6, -7), const Offset(6, -1), paint);
    canvas.drawOval(const Rect.fromLTWH(-7.5, 4, 6.5, 4.5), paint);
    canvas.drawOval(const Rect.fromLTWH(2.5, 1, 6, 4), paint);
  }

  void _ticket(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-8, -5, 16, 10),
        const Radius.circular(2),
      ),
      paint,
    );
    canvas.drawLine(const Offset(-1.5, -5), const Offset(-1.5, 5), paint);
    canvas.drawCircle(const Offset(3.5, 0), 1.1, paint);
  }

  void _bag(Canvas canvas, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-7, -3, 14, 11),
        const Radius.circular(2),
      ),
      paint,
    );
    canvas.drawArc(
      const Rect.fromLTWH(-3.8, -8.5, 7.6, 8),
      math.pi,
      math.pi,
      false,
      paint,
    );
  }

  void _moon(Canvas canvas, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(5, -7)
        ..cubicTo(-2, -6, -6, -2, -6, 1)
        ..cubicTo(-6, 5, -2, 8, 5, 8)
        ..cubicTo(1, 5, -1, 2, -1, -1)
        ..cubicTo(-1, -4, 1, -6, 5, -7)
        ..close(),
      paint,
    );
    canvas.drawCircle(const Offset(5.5, -4), 1.1, paint);
  }

  void _paw(Canvas canvas, Paint paint) {
    canvas.drawOval(const Rect.fromLTWH(-4.5, 0, 9, 7.5), paint);
    canvas.drawCircle(const Offset(-6.5, -2), 2, paint);
    canvas.drawCircle(const Offset(-2.2, -4.5), 2.1, paint);
    canvas.drawCircle(const Offset(2.2, -4.5), 2.1, paint);
    canvas.drawCircle(const Offset(6.5, -2), 2, paint);
  }

  void _balloon(Canvas canvas, Paint paint) {
    canvas.drawOval(const Rect.fromLTWH(-6, -9, 12, 14), paint);
    canvas.drawPath(
      Path()
        ..moveTo(-1.5, 5)
        ..lineTo(1.5, 5)
        ..lineTo(0, 7.5)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, 7.5)
        ..quadraticBezierTo(-2.5, 9.5, 0, 11),
      paint,
    );
  }

  void _diamond(Canvas canvas, Paint paint) {
    canvas.drawPath(
      Path()
        ..moveTo(-7, -3)
        ..lineTo(-3, -7)
        ..lineTo(3, -7)
        ..lineTo(7, -3)
        ..lineTo(0, 8)
        ..close(),
      paint,
    );
    canvas.drawLine(const Offset(-7, -3), const Offset(7, -3), paint);
    canvas.drawLine(const Offset(-3, -7), const Offset(0, 8), paint);
    canvas.drawLine(const Offset(3, -7), const Offset(0, 8), paint);
  }

  @override
  bool shouldRepaint(_PatternPainter oldDelegate) => false;
}
