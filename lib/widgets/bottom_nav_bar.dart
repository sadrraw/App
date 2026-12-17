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
    final iconOffset = quick ? 0.0 : (chat ? -4.0 : 3.0);
    final labelOffset = quick ? 0.0 : (chat ? -2.0 : -3.0);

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
                        ? _Robot(color: quick ? Ui.wine : Ui.white)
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

class _Robot extends StatelessWidget {
  const _Robot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: Ui.xs),
          child: Icon(Section.chat.icon, color: color, size: 30),
        ),
        Icon(Icons.favorite_rounded, color: color, size: 10),
      ],
    );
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
