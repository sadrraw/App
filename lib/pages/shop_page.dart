import 'package:flutter/material.dart';

import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

class ShopPage extends StatefulWidget {
  const ShopPage({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  State<ShopPage> createState() => _ShopPageState();
}

class _ShopPageState extends State<ShopPage> {
  static const _gifts = [
    (Icons.local_florist_outlined, 'دسته‌گل رز', 'گل و گیاه', '۴۸۰٬۰۰۰',
      'چند شاخه رز صورتی برای یک غافلگیری بی‌مناسبت.'),
    (Icons.menu_book_rounded, 'کتاب شعر', 'فرهنگ و هنر', '۲۴۰٬۰۰۰',
      'شعر دلخواهت را نشانه بگذار و کنارش یادداشتی بنویس.'),
    (Icons.water_drop_outlined, 'عطر بهارنارنج', 'عطر و رایحه', '۱٬۳۵۰٬۰۰۰',
      'رایحه‌ای ملایم برای کسی که عطر مرکبات دوست دارد.'),
    (Icons.card_giftcard_rounded, 'جعبه شکلات', 'خوراکی', '۳۶۰٬۰۰۰',
      'ترکیبی از شکلات تلخ و شیری برای عصرانهٔ دونفره.'),
    (Icons.spa_outlined, 'گلدان کوچک', 'گل و گیاه', '۱۸۵٬۰۰۰',
      'یک ساکولنت کوچک برای گوشهٔ میز کارش.'),
    (Icons.local_fire_department_outlined, 'شمع دست‌ساز', 'خانه و دکور', '۲۲۰٬۰۰۰',
      'نور گرم و بوی وانیل برای یک شب آرام.'),
  ];
  final _saved = <String>{};

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      section: Section.shop,
      onHome: widget.onHome,
      children: [
        for (final gift in _gifts)
          IdeaCard(
            icon: gift.$1, name: gift.$2, detail: gift.$3,
            price: gift.$4, description: gift.$5,
            saved: _saved.contains(gift.$2),
            onToggle: () => setState(() {
              if (!_saved.add(gift.$2)) _saved.remove(gift.$2);
            }),
            action: Pill('رفتن به فروشگاه', onTap: () {
              notice(context, 'فروشگاه واقعی به‌زودی وصل می‌شود');
            }),
          ),
      ],
    );
  }
}
