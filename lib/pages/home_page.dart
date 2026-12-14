import 'package:flutter/material.dart';
import '../theme.dart';
import 'placeholder_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 2;

  void _openPage(int index) {
    setState(() => _currentIndex = index);
    final pages = ['چی بخرم', 'کجا برم', 'چت‌بات', 'مناسبت‌ها', 'تنظیمات'];
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlaceholderPage(
          title: pages[index],
          extraRows: index == 4 ? ['علاقه‌مندی‌ها', 'قوانین و حریم خصوصی'] : null,
        ),
      ),
    );
  }

  void _openChatbot() => _openPage(2);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHero(),
              const SizedBox(height: 16),
              _buildCompanionCard(),
              const SizedBox(height: 24),
              _buildQuickAccess(),
              const SizedBox(height: 24),
              _buildMatchBanner(),
              const SizedBox(height: 24),
              _buildTipsSection(),
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildFloatingNavBar(),
    );
  }

  Widget _buildHero() {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.lightPink,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          const Icon(Icons.favorite, color: AppColors.primary, size: 72),
          const SizedBox(height: 12),
          const Text(
            'بهتر با هم',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'دستیار رابطه شما، برای شما شادتر',
            style: TextStyle(fontSize: 15, color: AppColors.textDark),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _openChatbot,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.card,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
            ),
            child: const Text('شروع کنید',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanionCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const Icon(Icons.support_agent, color: AppColors.primary, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('همراه رابطه شما',
                    style: TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold)),
                SizedBox(height: 4),
                Text('همیشه آماده کمک', style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: _openChatbot,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.card,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('چت کن'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAccess() {
    final items = [
      (Icons.shopping_bag, 'چی بخرم', 0),
      (Icons.location_on, 'کجا برم', 1),
      (Icons.smart_toy, 'چت‌بات', 2),
      (Icons.calendar_month, 'مناسبت‌ها', 3),
      (Icons.settings, 'تنظیمات', 4),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 4, bottom: 12),
            child: Text('دسترسی سریع',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: items.map((item) {
              return GestureDetector(
                onTap: () => _openPage(item.$3),
                child: Container(
                  width: 64,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.lightPink,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Icon(item.$1, color: AppColors.primary, size: 26),
                      const SizedBox(height: 6),
                      Text(item.$2,
                          style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchBanner() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.softPink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const Text('همسان خود را پیدا کن',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          const Text('با چند سوال ساده، نزدیک‌ترین گزینه را ببینید',
              style: TextStyle(fontSize: 13)),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: () {},
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.card,
              padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24)),
            ),
            child: const Text('شروع'),
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 4, bottom: 12),
            child: Text('نکات رابطه',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.card,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              textDirection: TextDirection.rtl,
              children: [
                Icon(Icons.lightbulb, color: AppColors.primary),
                SizedBox(width: 12),
                Expanded(
                  child: Text('۵ راه ساده برای تقویت رابطه شما',
                      style: TextStyle(fontSize: 15)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingNavBar() {
    final items = [
      (Icons.shopping_bag, 'چی بخرم', 0),
      (Icons.location_on, 'کجا برم', 1),
      (Icons.smart_toy, 'چت‌بات', 2),
      (Icons.calendar_month, 'مناسبت‌ها', 3),
      (Icons.settings, 'تنظیمات', 4),
    ];
    return Container(
      margin: const EdgeInsets.only(left: 8, right: 8, bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: SizedBox(
        height: 68,
        child: Row(
          textDirection: TextDirection.ltr,
          children: items.map((item) {
            final isMiddle = item.$3 == 2;
            final isSelected = _currentIndex == item.$3;
            if (isMiddle) {
              return Expanded(
                child: Center(
                  child: GestureDetector(
                    onTap: () => _openPage(2),
                    child: Container(
                      width: 56,
                      height: 56,
                      transform: Matrix4.translationValues(0, -12, 0),
                      decoration: const BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.smart_toy,
                          color: AppColors.card, size: 30),
                    ),
                  ),
                ),
              );
            }
            return Expanded(
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => _openPage(item.$3),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item.$1,
                        size: 26,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textDark.withOpacity(0.6)),
                    const SizedBox(height: 4),
                    Text(item.$2,
                        style: TextStyle(
                          fontSize: 11,
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textDark.withOpacity(0.6),
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                        )),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}
