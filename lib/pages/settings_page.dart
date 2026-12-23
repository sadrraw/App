import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onHome});
  final VoidCallback onHome;

  static const _rows = [
    (Icons.person_outline_rounded, 'حساب کاربری'),
    (Icons.favorite_border_rounded, 'علاقه‌مندی‌ها'),
    (Icons.location_city_rounded, 'شهر و بودجه'),
    (Icons.notifications_none_rounded, 'اعلان‌ها'),
    (Icons.shield_outlined, 'قوانین و حریم خصوصی'),
    (Icons.mail_outline_rounded, 'تماس با ما'),
    (Icons.info_outline_rounded, 'درباره ما'),
    (Icons.delete_outline_rounded, 'حذف حساب'),
  ];

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      section: Section.settings,
      onHome: onHome,
      children: [
        for (final group in [_rows.take(4), _rows.skip(4).take(3), _rows.skip(7)])
          Panel(
            padding: Ui.sides,
            child: Column(children: [
              for (final row in group)
                ListTile(
                  contentPadding: Ui.sides,
                  shape: const RoundedRectangleBorder(borderRadius: Ui.small),
                  leading: Icon(row.$1, color: Ui.primary),
                  title: Text(row.$2, style: row == _rows.last
                      ? Ui.title.copyWith(color: Ui.primary) : Ui.title),
                  trailing: const Icon(Icons.chevron_left,
                      color: Ui.muted, textDirection: TextDirection.ltr),
                  onTap: () => notice(context, 'به‌زودی'),
                ),
            ]),
          ),
      ],
    );
  }
}
