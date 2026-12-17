import 'package:flutter/material.dart';

import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  static const _groups = [
    [
      (Icons.local_cafe_outlined, 'کافهٔ دنج', 'عصر', '۳۲۰٬۰۰۰',
        'یک میز کنار پنجره برای گفت‌وگویی طولانی.'),
      (Icons.movie_outlined, 'سینما', 'اوایل شب', '۲۴۰٬۰۰۰',
        'فیلمی ببینید و بعد دربارهٔ پایانش حرف بزنید.'),
      (Icons.park_outlined, 'قدم‌زدن در پارک', 'نزدیک غروب', '۰',
        'چای همراهتان ببرید و یک مسیر خلوت پیدا کنید.'),
      (Icons.restaurant_rounded, 'رستوران ایرانی', 'شب', '۸۵۰٬۰۰۰',
        'این بار هر کدام برای دیگری یک غذا انتخاب کنید.'),
    ],
    [
      (Icons.palette_outlined, 'گالری نقاشی', 'بعدازظهر', '۰',
        'هر کدام تابلویی را که بیشتر دوست دارید نشان دهید.'),
      (Icons.museum_outlined, 'خانه‌موزه', 'صبح', '۱۶۰٬۰۰۰',
        'بین اتاق‌های قدیمی و حیاط پرگل قدم بزنید.'),
      (Icons.icecream_outlined, 'بستنی‌فروشی', 'عصر', '۱۹۰٬۰۰۰',
        'یک طعم تازه و یک طعم آشنا را با هم امتحان کنید.'),
      (Icons.theater_comedy_outlined, 'تئاتر', 'شب', '۶۵۰٬۰۰۰',
        'یک نمایش کمدی کوتاه برای شبی پر از خنده.'),
    ],
  ];
  int _group = 0;
  final _saved = <String>{};

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      section: Section.places,
      onHome: widget.onHome,
      children: [
        Pill('ایده‌های دیگر', onTap: () => setState(() => _group = 1 - _group)),
        for (final place in _groups[_group])
          IdeaCard(
            icon: place.$1, name: place.$2, detail: 'زمان مناسب: ${place.$3}',
            price: place.$4, description: place.$5,
            saved: _saved.contains(place.$2),
            onToggle: () => setState(() {
              if (!_saved.add(place.$2)) _saved.remove(place.$2);
            }),
          ),
      ],
    );
  }
}
