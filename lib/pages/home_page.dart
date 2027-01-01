import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';

class HomePage extends StatelessWidget {
  const HomePage({
    super.key,
    required this.onOpen,
    required this.onDorhami,
    required this.onOccasions,
    required this.onPet,
    required this.onGames,
    required this.onDaily,
    required this.onDayCounter,
    required this.onMemories,
    required this.onDemoEntry,
  });

  final ValueChanged<Section> onOpen;
  final VoidCallback onDorhami;
  final VoidCallback onOccasions;
  final VoidCallback onPet;
  final VoidCallback onGames;
  final VoidCallback onDaily;
  final VoidCallback onDayCounter;
  final VoidCallback onMemories;
  final VoidCallback onDemoEntry;

  static const _features = [
    (
      label: 'دورهمی',
      icon: Icons.groups_outlined,
      action: 'dorhami',
    ),
    (
      label: 'چت با پارتنر',
      icon: Icons.chat_bubble_outline_rounded,
      action: 'partner',
    ),
    (
      label: 'مناسبت‌ها',
      icon: Icons.event_outlined,
      action: 'occasions',
    ),
    (
      label: 'پت مشترک',
      icon: Icons.pets_outlined,
      action: 'pet',
    ),
    (
      label: 'بازی دونفره',
      icon: Icons.sports_esports_outlined,
      action: 'games',
    ),
    (
      label: 'سؤال روزانه',
      icon: Icons.help_outline_rounded,
      action: 'daily',
    ),
    (
      label: 'خاطره‌ها',
      icon: Icons.auto_stories_outlined,
      action: 'memories',
    ),
    (
      label: 'شمارش روزهای رابطه',
      icon: Icons.calendar_month_outlined,
      action: 'dayCounter',
    ),
  ];

  void _openFeature(String action) {
    switch (action) {
      case 'dorhami':
        onDorhami();
      case 'partner':
        onOpen(Section.occasions);
      case 'occasions':
        onOccasions();
      case 'pet':
        onPet();
      case 'games':
        onGames();
      case 'daily':
        onDaily();
      case 'memories':
        onMemories();
      case 'dayCounter':
        onDayCounter();
      default:
        onDemoEntry();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: Ui.white,
        child: ListView(
          primary: false,
          padding: EdgeInsets.only(
            bottom: 112 + MediaQuery.of(context).padding.bottom,
          ),
          children: [
            const _HomeHero(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Ui.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: Ui.md),
                  _PhotoCard(
                    imagePath: 'assets/images/home_chi_begam.webp',
                    title: 'چی بگم',
                    description:
                        'دستیار هوش مصنوعی رابطه؛ چی بگی و چطور بگی',
                    buttonLabel: 'شروع گفت‌وگو',
                    imageHeight: 104,
                    imageAlignment: const Alignment(0, -0.15),
                    onTap: () => onOpen(Section.chat),
                  ),
                  const SizedBox(height: Ui.md),
                  _PhotoCard(
                    imagePath: 'assets/images/home_koja_beram.webp',
                    title: 'کجا برم',
                    description: 'کافه، رستوران و مکان‌های قرار نزدیک تو',
                    buttonLabel: 'دیدن مکان‌ها',
                    imageHeight: 92,
                    imageAlignment: const Alignment(0, 0.1),
                    onTap: () => onOpen(Section.places),
                  ),
                  const SizedBox(height: Ui.md),
                  _PhotoCard(
                    imagePath: 'assets/images/home_chi_bekharam.webp',
                    title: 'چی بخرم',
                    description: 'هدیه و گل برای هر مناسبت',
                    buttonLabel: 'دیدن هدیه‌ها',
                    imageHeight: 92,
                    imageAlignment: const Alignment(0.65, 0.15),
                    onTap: () => onOpen(Section.shop),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: Text(
                      'امکانات دیگر برنامه',
                      textAlign: TextAlign.start,
                      style: Ui.heading.copyWith(
                        fontSize: 17,
                        color: _HomeStyle.deepRose,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: Ui.md),
                  for (int i = 0; i < _features.length; i += 2) ...[
                    if (i > 0) Ui.space,
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int j = i; j < i + 2; j++) ...[
                            if (j > i) const SizedBox(width: Ui.md),
                            Expanded(
                              child: _FeatureTile(
                                label: _features[j].label,
                                icon: _features[j].icon,
                                onTap: () => _openFeature(_features[j].action),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

abstract final class _HomeStyle {
  static const deepRose = Color(0xFF721E43);
  static const heroRose = Color(0xFF861D4B);
  static const subtitle = Color(0xFF643348);
  static const description = Color(0xFF806673);

  static const cardRadius = BorderRadius.all(Radius.circular(26));
  static const tileRadius = BorderRadius.all(Radius.circular(20));

  static const heroRadius = BorderRadius.vertical(
    bottom: Radius.circular(28),
  );

  static const cardShadow = [
    BoxShadow(
      color: Color(0x1AC16C8A),
      blurRadius: 22,
      offset: Offset(0, 8),
    ),
    BoxShadow(
      color: Color(0x0EBE4F72),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  static const tileShadow = [
    BoxShadow(
      color: Color(0x16BC6A86),
      blurRadius: 16,
      offset: Offset(0, 5),
    ),
    BoxShadow(
      color: Color(0x08BE4F72),
      blurRadius: 4,
      offset: Offset(0, 1),
    ),
  ];

  static const heroOverlay = LinearGradient(
    begin: Alignment.centerRight,
    end: Alignment.centerLeft,
    colors: [
      Color(0x80FFF1F5),
      Color(0x52FFF0F4),
      Color(0x12FFE9F0),
      Color(0x00FFE9F0),
    ],
    stops: [0, 0.38, 0.72, 1],
  );

  static const buttonGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFFF47A9B),
      Color(0xFFE95A82),
      Color(0xFFD84371),
    ],
    stops: [0, 0.52, 1],
  );

  static const buttonShadow = [
    BoxShadow(
      color: Color(0x38E45681),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
    BoxShadow(
      color: Color(0x12BE4F72),
      blurRadius: 4,
      offset: Offset(0, 2),
    ),
  ];

  static const iconGradient = LinearGradient(
    begin: Alignment.topRight,
    end: Alignment.bottomLeft,
    colors: [
      Color(0xFFFFF3F6),
      Color(0xFFFFE5ED),
    ],
  );

  static const splash = Color(0x22DE7A9B);
  static const highlight = Color(0x0FDE7A9B);
}

class _HomeHero extends StatelessWidget {
  const _HomeHero();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final heroHeight = (screenWidth * 0.36).clamp(132.0, 152.0).toDouble();

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Ui.light,
        borderRadius: _HomeStyle.heroRadius,
        boxShadow: Ui.shadow,
      ),
      child: ClipRRect(
        borderRadius: _HomeStyle.heroRadius,
        child: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/home_hero.webp',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                matchTextDirection: true,
                excludeFromSemantics: true,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: _HomeStyle.heroOverlay,
                ),
              ),
            ),
            ConstrainedBox(
              constraints: BoxConstraints(minHeight: heroHeight),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    Ui.xl,
                    Ui.lg,
                    Ui.lg,
                    28,
                  ),
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: 0.78,
                      alignment: AlignmentDirectional.centerStart,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'لاویک',
                              textAlign: TextAlign.start,
                              style: Ui.hero.copyWith(
                                fontSize: 34,
                                fontWeight: FontWeight.w700,
                                height: 1.35,
                                color: _HomeStyle.heroRose,
                                shadows: const [
                                  Shadow(
                                    color: Color(0x70FFFFFF),
                                    blurRadius: 12,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'همه‌چیز برای رابطه‌ات، در یک اپ',
                            textAlign: TextAlign.start,
                            style: Ui.body.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              height: 1.7,
                              color: _HomeStyle.subtitle,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.imagePath,
    required this.title,
    required this.description,
    required this.buttonLabel,
    required this.imageHeight,
    required this.imageAlignment,
    required this.onTap,
  });

  final String imagePath;
  final String title;
  final String description;
  final String buttonLabel;
  final double imageHeight;
  final Alignment imageAlignment;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '$title، $description، $buttonLabel',
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: Ui.white,
          borderRadius: _HomeStyle.cardRadius,
          boxShadow: _HomeStyle.cardShadow,
        ),
        child: ClipRRect(
          borderRadius: _HomeStyle.cardRadius,
          child: Stack(
            children: [
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      Ui.md,
                      Ui.sm,
                      Ui.md,
                      Ui.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          textAlign: TextAlign.start,
                          style: Ui.heading.copyWith(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: _HomeStyle.deepRose,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: Ui.xs),
                        Text(
                          description,
                          textAlign: TextAlign.start,
                          style: Ui.note.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: _HomeStyle.description,
                            height: 1.7,
                          ),
                        ),
                        const SizedBox(height: Ui.sm),
                        _RosePill(label: buttonLabel),
                      ],
                    ),
                      ),
                    ),
                    SizedBox(
                      width: 118,
                      child: ColoredBox(
                        color: Ui.light,
                        child: Image.asset(
                          imagePath,
                          width: 118,
                          fit: BoxFit.cover,
                          alignment: imageAlignment,
                          filterQuality: FilterQuality.medium,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: _HomeStyle.cardRadius,
                      border: Border.all(
                        color: const Color(0x19C47A92),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: _HomeStyle.cardRadius,
                    splashColor: _HomeStyle.splash,
                    highlightColor: _HomeStyle.highlight,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RosePill extends StatelessWidget {
  const _RosePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(
            color: Color(0x45FFFFFF),
          ),
        ),
        gradient: _HomeStyle.buttonGradient,
        shadows: _HomeStyle.buttonShadow,
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          16,
          6,
          Ui.md,
          6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: Ui.button.copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  height: 1.55,
                ),
              ),
            ),
            Ui.across,
            const Icon(
              Icons.chevron_left_rounded,
              textDirection: TextDirection.ltr,
              color: Ui.white,
              size: 20,
            ),
          ],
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
      onTap: onTap,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Ui.white,
          borderRadius: _HomeStyle.tileRadius,
          border: Border.all(
            color: const Color(0x1AC47A92),
          ),
          boxShadow: _HomeStyle.tileShadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: _HomeStyle.tileRadius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            borderRadius: _HomeStyle.tileRadius,
            splashColor: _HomeStyle.splash,
            highlightColor: _HomeStyle.highlight,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 76),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: Ui.sm,
                  vertical: Ui.md,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        gradient: _HomeStyle.iconGradient,
                        borderRadius: Ui.small,
                        border: Border.all(
                          color: const Color(0x38F0A3B8),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14DE7A9B),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Icon(
                        icon,
                        color: Ui.primary,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: Ui.sm),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: Ui.label.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: _HomeStyle.deepRose,
                        height: 1.6,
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
