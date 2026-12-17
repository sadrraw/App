import 'package:flutter/material.dart';

import '../theme.dart';

enum Section {
  shop('چی بخرم', Icons.shopping_bag_outlined),
  places('کجا برم', Icons.location_on_outlined),
  chat('چی بگم', Icons.smart_toy_outlined),
  occasions('چت', Icons.mode_comment_outlined),
  settings('امکانات', Icons.grid_view_rounded);

  const Section(this.label, this.icon);
  final String label;
  final IconData icon;
}

class SectionRow extends StatelessWidget {
  const SectionRow({super.key, required this.onOpen, this.active, this.quick = false});

  final ValueChanged<Section> onOpen;
  final Section? active;
  final bool quick;

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.ltr,
      children: [
        for (final section in Section.values)
          Expanded(child: _item(section)),
      ],
    );
  }

  Widget _item(Section section) {
    final selected = section == active;
    final chat = section == Section.chat;
    final color = selected ? Ui.primary : (quick ? Ui.ink : Ui.muted);
    final iconOffset = quick ? 0.0 : (chat ? -6.0 : 6.0);
    final labelOffset = quick ? 0.0 : (chat ? -3.0 : -6.0);

    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: Ui.small,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,
        splashFactory: NoSplash.splashFactory,
        onTap: () => onOpen(section),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Transform.translate(
              offset: Offset(0, iconOffset),
              child: SizedBox.square(
                dimension: Ui.circle,
                child: Center(
                  child: Container(
                    width: quick ? 51 : Ui.circle,
                    height: quick ? 51 : Ui.circle,
                    decoration: quick
                        ? Ui.panel(gradient: chat ? Ui.botTile : Ui.tile, mini: true)
                        : chat
                            ? BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: Ui.accent,
                                border: Border.all(
                                  color: selected ? Ui.rose : Ui.pink, width: 3,
                                ),
                                boxShadow: Ui.glow,
                              )
                            : null,
                    alignment: Alignment.center,
                    child: chat
                        ? _AssistantIcon(color: quick ? Ui.wine : Ui.white)
                        : section == Section.occasions
                            ? _ChatIcon(color: color)
                            : Icon(section.icon, color: color, size: 27),
                  ),
                ),
              ),
            ),
            Transform.translate(
              offset: Offset(0, labelOffset),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(section.label, style: Ui.label.copyWith(color: color)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantIcon extends StatelessWidget {
  const _AssistantIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(34, 34),
      painter: _AssistantIconPainter(color),
    );
  }
}

class _AssistantIconPainter extends CustomPainter {
  const _AssistantIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bubble = Path()
      ..moveTo(13, 5)
      ..lineTo(21, 5)
      ..quadraticBezierTo(30, 5, 30, 14)
      ..lineTo(30, 18)
      ..quadraticBezierTo(30, 27, 21, 27)
      ..lineTo(16, 27)
      ..lineTo(10, 32)
      ..lineTo(11, 27)
      ..lineTo(13, 27)
      ..quadraticBezierTo(4, 27, 4, 18)
      ..lineTo(4, 14)
      ..quadraticBezierTo(4, 5, 13, 5)
      ..close();

    canvas.drawPath(bubble, stroke);

    final sparkle = Path()
      ..moveTo(17, 9)
      ..quadraticBezierTo(18.4, 14.6, 24, 16)
      ..quadraticBezierTo(18.4, 17.4, 17, 23)
      ..quadraticBezierTo(15.6, 17.4, 10, 16)
      ..quadraticBezierTo(15.6, 14.6, 17, 9)
      ..close();

    canvas.drawPath(
      sparkle,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _AssistantIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _ChatIcon extends StatelessWidget {
  const _ChatIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: const Size(26, 24),
      painter: _ChatIconPainter(color),
    );
  }
}

class _ChatIconPainter extends CustomPainter {
  const _ChatIconPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      ..moveTo(6, 2)
      ..lineTo(20, 2)
      ..quadraticBezierTo(24, 2, 24, 6)
      ..lineTo(24, 14)
      ..quadraticBezierTo(24, 18, 20, 18)
      ..lineTo(13, 18)
      ..lineTo(8, 23)
      ..lineTo(9, 18)
      ..lineTo(6, 18)
      ..quadraticBezierTo(2, 18, 2, 14)
      ..lineTo(2, 6)
      ..quadraticBezierTo(2, 2, 6, 2)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChatIconPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({super.key, required this.active, required this.onOpen});

  final Section? active;
  final ValueChanged<Section> onOpen;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: Ui.navInset,
        child: Stack(
          children: [
            const Positioned.fill(
              top: Ui.lift,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Ui.white, borderRadius: Ui.navRadius, boxShadow: Ui.raised,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Padding(
                padding: const EdgeInsets.only(bottom: Ui.sm),
                child: SectionRow(active: active, onOpen: onOpen),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
