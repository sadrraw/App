import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/heart_art.dart';
import '../widgets/section_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpen});

  final ValueChanged<Section> onOpen;

  static const _features = [
    (label: 'دورهمی', icon: Icons.groups_outlined, partner: false),
    (label: 'چت با پارتنر', icon: Icons.chat_bubble_outline_rounded, partner: true),
    (label: 'مناسبت‌ها', icon: Icons.event_outlined, partner: false),
    (label: 'پت مشترک', icon: Icons.pets_outlined, partner: false),
    (label: 'بازی دونفره', icon: Icons.sports_esports_outlined, partner: false),
    (label: 'سؤال روزانه', icon: Icons.question_answer_outlined, partner: false),
    (label: 'خاطره‌ها', icon: Icons.auto_stories_outlined, partner: false),
    (label: 'شمارش روزهای رابطه', icon: Icons.calendar_month_outlined, partner: false),
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      primary: false,
      padding: const EdgeInsets.only(bottom: 128),
      children: [
        const _Hero(),
        Padding(
          padding: Ui.sides,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Ui.space,
              _IntroCard(
                title: 'چی بگم',
                description: 'دستیار هوش مصنوعی رابطه؛ چی بگی و چطور بگی',
                buttonLabel: 'شروع گفت‌وگو',
                icon: Icons.smart_toy_outlined,
                prominent: true,
                onTap: () => onOpen(Section.chat),
              ),
              Ui.space,
              _IntroCard(
                title: 'کجا برم',
                description: 'کافه، رستوران و مکان‌های قرار نزدیک تو',
                buttonLabel: 'دیدن مکان‌ها',
                icon: Icons.location_on_outlined,
                onTap: () => onOpen(Section.places),
              ),
              Ui.space,
              _IntroCard(
                title: 'چی بخرم',
                description: 'هدیه و گل برای هر مناسبت',
                buttonLabel: 'دیدن هدیه‌ها',
                icon: Icons.shopping_bag_outlined,
                onTap: () => onOpen(Section.shop),
              ),
              const SizedBox(height: Ui.xl),
              const Padding(
                padding: Ui.sides,
                child: Text('امکانات دیگر برنامه', style: Ui.heading),
              ),
              Ui.space,
              GridView.builder(
                shrinkWrap: true,
                primary: false,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                itemCount: _features.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisExtent: 126,
                  crossAxisSpacing: Ui.md,
                  mainAxisSpacing: Ui.md,
                ),
                itemBuilder: (context, index) {
                  final feature = _features[index];
                  return _FeatureTile(
                    label: feature.label,
                    icon: feature.icon,
                    onTap: () => onOpen(
                      feature.partner ? Section.occasions : Section.settings,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: Ui.heroGradient,
        borderRadius: Ui.heroRadius,
        boxShadow: Ui.shadow,
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Ui.lg, Ui.lg, Ui.lg, Ui.xl),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('لاویک', style: Ui.hero),
                    Ui.gap,
                    Text('همه‌چیز برای رابطه‌ات، در یک اپ', style: Ui.body),
                  ],
                ),
              ),
              Ui.across,
              const SizedBox(
                width: 104,
                height: 104,
                child: CustomPaint(painter: HeartArt(couple: true)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.icon,
    required this.onTap,
    this.prominent = false,
  });

  final String title;
  final String description;
  final String buttonLabel;
  final IconData icon;
  final VoidCallback onTap;
  final bool prominent;

  @override
  Widget build(BuildContext context) {
    final foreground = prominent ? Ui.white : Ui.wine;
    final gradient = prominent ? Ui.accent : Ui.banner;

    return Semantics(
      button: true,
      label: title,
      child: DecoratedBox(
        decoration: Ui.panel(),
        child: ClipRRect(
          borderRadius: Ui.round,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    height: prominent ? 164 : 132,
                    decoration: BoxDecoration(gradient: gradient),
                    child: Stack(
                      children: [
                        Positioned(
                          left: -18,
                          bottom: -22,
                          child: Opacity(
                            opacity: .22,
                            child: Icon(
                              Icons.favorite_rounded,
                              size: prominent ? 150 : 120,
                              color: Ui.white,
                            ),
                          ),
                        ),
                        Positioned(
                          right: -10,
                          top: -14,
                          child: Opacity(
                            opacity: .12,
                            child: Icon(
                              Icons.favorite_rounded,
                              size: 76,
                              color: Ui.white,
                            ),
                          ),
                        ),
                        Center(
                          child: Container(
                            width: prominent ? 96 : 76,
                            height: prominent ? 96 : 76,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Ui.white,
                              border: Border.all(color: Ui.shine, width: 3),
                              boxShadow: Ui.shadow,
                            ),
                            child: Icon(
                              icon,
                              size: prominent ? 52 : 42,
                              color: prominent ? Ui.primary : Ui.wine,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: Ui.inset,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: Ui.heading),
                        const SizedBox(height: Ui.xs),
                        Text(description, style: Ui.note),
                        Ui.space,
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Pill(buttonLabel, onTap: onTap),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureTile extends StatelessWidget {
  const _FeatureTile({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: DecoratedBox(
        decoration: Ui.panel(),
        child: ClipRRect(
          borderRadius: Ui.round,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: Ui.compact,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: Ui.panel(gradient: Ui.tile, mini: true),
                      child: Icon(icon, color: Ui.primary, size: 24),
                    ),
                    Ui.gap,
                    Flexible(
                      child: Text(
                        label,
                        style: Ui.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
