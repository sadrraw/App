import 'package:flutter/material.dart';

import '../theme.dart';
import 'bottom_nav_bar.dart';

Widget persianMenu(
  TextSelectionToolbarAnchors anchors,
  List<ContextMenuButtonItem> items,
) {
  const labels = {
    ContextMenuButtonType.copy: 'کپی',
    ContextMenuButtonType.cut: 'برش',
    ContextMenuButtonType.paste: 'چسباندن',
    ContextMenuButtonType.selectAll: 'انتخاب همه',
  };

  final buttons = [
    for (final item in items)
      if (labels.containsKey(item.type))
        ContextMenuButtonItem(
          label: labels[item.type],
          onPressed: item.onPressed,
        ),
  ];

  if (buttons.isEmpty) return const SizedBox.shrink();

  return AdaptiveTextSelectionToolbar.buttonItems(
    anchors: anchors,
    buttonItems: buttons,
  );
}

Widget fieldMenu(BuildContext context, EditableTextState state) =>
    persianMenu(
      state.contextMenuAnchors,
      state.contextMenuButtonItems,
    );

void notice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..removeCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
      ),
    );
}

class SectionPage extends StatelessWidget {
  const SectionPage({
    super.key,
    required this.section,
    required this.onHome,
    required this.children,
  });

  final Section section;
  final VoidCallback onHome;
  final List<Widget> children;

  bool get _isDrawerPage =>
      section == Section.occasions || section == Section.settings;

  String get _title {
    if (section == Section.occasions) return 'مناسبت‌ها';
    if (section == Section.settings) return 'تنظیمات';
    return section.label;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: Ui.sides,
            child: Row(
              children: [
                IconButton(
                  tooltip: _isDrawerPage ? 'بازگشت' : 'خانه',
                  onPressed: onHome,
                  icon: Icon(
                    _isDrawerPage
                        ? Icons.arrow_forward_rounded
                        : Icons.home_outlined,
                    color: Ui.primary,
                    textDirection: TextDirection.ltr,
                  ),
                ),
                Expanded(
                  child: Text(
                    _title,
                    style: Ui.heading,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(width: kMinInteractiveDimension),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              primary: false,
              padding: Ui.page,
              keyboardDismissBehavior:
                  ScrollViewKeyboardDismissBehavior.onDrag,
              children: [
                for (final child in children)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Ui.md),
                    child: child,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.gradient,
    this.padding = Ui.inset,
  });

  final Widget child;
  final Gradient? gradient;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: Ui.panel(gradient: gradient),
      child: Material(
        type: MaterialType.transparency,
        child: Padding(
          padding: padding,
          child: child,
        ),
      ),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.text, {
    super.key,
    required this.onTap,
    this.arrow = false,
  });

  final String text;
  final VoidCallback onTap;
  final bool arrow;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        gradient: Ui.accent,
        shadows: Ui.glow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Ui.lg,
              vertical: Ui.sm,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (arrow)
                  const Icon(
                    Icons.west_rounded,
                    size: 17,
                    color: Ui.white,
                    textDirection: TextDirection.ltr,
                  ),
                if (arrow) Ui.across,
                Flexible(
                  child: Text(
                    text,
                    style: Ui.button,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class IdeaCard extends StatelessWidget {
  const IdeaCard({
    super.key,
    required this.icon,
    required this.name,
    required this.detail,
    required this.price,
    required this.description,
    required this.saved,
    required this.onToggle,
    this.action,
  });

  final IconData icon;
  final String name;
  final String detail;
  final String price;
  final String description;
  final bool saved;
  final VoidCallback onToggle;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: Ui.circle,
                height: Ui.circle,
                decoration: Ui.panel(
                  gradient: Ui.botTile,
                  mini: true,
                ),
                child: Icon(
                  icon,
                  size: 30,
                  color: Ui.wine,
                ),
              ),
              Ui.across,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Ui.title),
                    Text(detail, style: Ui.note),
                  ],
                ),
              ),
              IconButton(
                tooltip: saved
                    ? 'حذف از علاقه‌مندی‌ها'
                    : 'افزودن به علاقه‌مندی‌ها',
                onPressed: onToggle,
                icon: Icon(
                  saved ? Icons.favorite : Icons.favorite_border,
                  color: Ui.primary,
                ),
              ),
            ],
          ),
          Ui.space,
          Text(description, style: Ui.body),
          Ui.gap,
          Text('$price تومان', style: Ui.action),
          if (action != null) Ui.space,
          if (action != null) action!,
        ],
      ),
    );
  }
}
