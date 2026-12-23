import 'package:flutter/material.dart';

import '../theme.dart';

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  static const _categories = <(String, IconData)>[
    ('همه', Icons.grid_view_rounded),
    ('کافه', Icons.local_cafe_outlined),
    ('رستوران', Icons.restaurant_outlined),
    ('سینما', Icons.movie_outlined),
    ('پارک', Icons.park_outlined),
    ('تفریح', Icons.attractions_outlined),
    ('گل‌فروشی', Icons.local_florist_outlined),
  ];

  static const _places = <_Place>[
    _Place(
      name: 'کافه بهار',
      category: 'کافه',
      neighbourhood: 'سعادت‌آباد',
      rating: '۴٫۸',
      price: 'حدود ۳۲۰ هزار تومان',
      distance: '۱٫۲ کیلومتر',
      image: 'assets/images/place_cafe.webp',
      icon: Icons.local_cafe_outlined,
    ),
    _Place(
      name: 'رستوران ماه',
      category: 'رستوران',
      neighbourhood: 'ونک',
      rating: '۴٫۷',
      price: 'حدود ۶۵۰ هزار تومان',
      distance: '۲٫۴ کیلومتر',
      image: 'assets/images/place_restaurant.webp',
      icon: Icons.restaurant_outlined,
    ),
    _Place(
      name: 'سینما لاله',
      category: 'سینما',
      neighbourhood: 'خیابان ولیعصر',
      rating: '۴٫۶',
      price: 'حدود ۲۴۰ هزار تومان',
      distance: '۳٫۱ کیلومتر',
      image: 'assets/images/place_cinema.webp',
      icon: Icons.movie_outlined,
    ),
    _Place(
      name: 'گل‌فروشی رز',
      category: 'گل‌فروشی',
      neighbourhood: 'تجریش',
      rating: '۴٫۹',
      price: 'حدود ۴۰۰ هزار تومان',
      distance: '۴٫۵ کیلومتر',
      image: 'assets/images/place_flower.webp',
      icon: Icons.local_florist_outlined,
    ),
  ];

  int _selectedCategory = 0;
  final Set<String> _saved = <String>{};
  _Place? _detailPlace;

  void _showNotice(String message) {
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 112),
          content: Text(
            message,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: Ui.button,
          ),
        ),
      );
  }

  void _toggleFavourite(_Place place) {
    setState(() {
      if (!_saved.add(place.name)) {
        _saved.remove(place.name);
      }
    });
  }

  void _openPlace(_Place place) {
    setState(() => _detailPlace = place);
  }

  void _closePlace() {
    if (_detailPlace != null) {
      setState(() => _detailPlace = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final detailPlace = _detailPlace;

    if (detailPlace != null) {
      return WillPopScope(
        onWillPop: () async {
          _closePlace();
          return false;
        },
        child: _PlaceDetailPage(
          place: detailPlace,
          saved: _saved.contains(detailPlace.name),
          onBack: _closePlace,
          onFavourite: () => _toggleFavourite(detailPlace),
          onShare: () => _showNotice(
            'اشتراک‌گذاری در نسخه نمایشی هنوز فعال نیست',
          ),
          onMap: () => _showNotice(
            'نقشه در قدم بعدی ساخته می‌شود',
          ),
          onDirections: () => _showNotice(
            'مسیریابی در قدم بعدی وصل می‌شود',
          ),
        ),
      );
    }

    final category = _categories[_selectedCategory].$1;
    final visiblePlaces = _selectedCategory == 0
        ? _places
        : _places.where((place) => place.category == category).toList();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Ui.white,
        child: SafeArea(
          bottom: false,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.only(top: 14, bottom: 128),
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 18),
                child: _PlacesHeader(),
              ),
              const SizedBox(height: 18),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    for (int index = 0;
                        index < _categories.length;
                        index++) ...[
                      if (index != 0) const SizedBox(width: 8),
                      _CategoryChip(
                        label: _categories[index].$1,
                        icon: _categories[index].$2,
                        selected: _selectedCategory == index,
                        onTap: () {
                          if (_selectedCategory != index) {
                            setState(() => _selectedCategory = index);
                          }
                        },
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _MapButton(
                  onTap: () => _showNotice(
                    'نقشه در قدم بعدی ساخته می‌شود',
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: visiblePlaces.isEmpty
                    ? _EmptyPlaces(
                        icon: _categories[_selectedCategory].$2,
                      )
                    : Column(
                        children: [
                          for (int index = 0;
                              index < visiblePlaces.length;
                              index++) ...[
                            if (index != 0) const SizedBox(height: 12),
                            _PlaceCard(
                              key: ValueKey(visiblePlaces[index].name),
                              place: visiblePlaces[index],
                              saved: _saved.contains(
                                visiblePlaces[index].name,
                              ),
                              onFavourite: () => _toggleFavourite(
                                visiblePlaces[index],
                              ),
                              onTap: () => _openPlace(
                                visiblePlaces[index],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Place {
  const _Place({
    required this.name,
    required this.category,
    required this.neighbourhood,
    required this.rating,
    required this.price,
    required this.distance,
    required this.image,
    required this.icon,
  });

  final String name;
  final String category;
  final String neighbourhood;
  final String rating;
  final String price;
  final String distance;
  final String image;
  final IconData icon;
}

class _PlacesHeader extends StatelessWidget {
  const _PlacesHeader();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 54,
          height: 54,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: Ui.tile,
          ),
          child: const Center(
            child: SizedBox(
              width: 36,
              height: 40,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 1,
                    child: Icon(
                      Icons.location_on_rounded,
                      size: 36,
                      color: Ui.primary,
                    ),
                  ),
                  Positioned(
                    top: 10,
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 13,
                      color: Ui.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'کجا برم',
                textAlign: TextAlign.right,
                style: Ui.hero.copyWith(
                  color: Ui.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'مکان‌های قرار نزدیک تو',
                textAlign: TextAlign.right,
                style: Ui.note.copyWith(
                  fontSize: 13,
                  color: Ui.muted,
                ),
              ),
            ],
          ),
        ),
        const ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(
              Icons.favorite_border_rounded,
              size: 24,
              color: Ui.soft,
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(18);

    return Semantics(
      button: true,
      selected: selected,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        constraints: const BoxConstraints(
          minWidth: 59,
          minHeight: 68,
        ),
        decoration: BoxDecoration(
          color: selected ? Ui.primary : Ui.background,
          borderRadius: radius,
          border: Border.all(
            color: selected ? Ui.primary : Ui.light,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            splashColor: selected ? Ui.shine : Ui.soft,
            highlightColor: Ui.clear,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 24,
                    color: selected ? Ui.white : Ui.ruby,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    maxLines: 1,
                    style: Ui.label.copyWith(
                      fontSize: 12,
                      fontWeight:
                          selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? Ui.white : Ui.muted,
                      height: 1.5,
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

class _MapButton extends StatelessWidget {
  const _MapButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(17);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerRight,
          end: Alignment.centerLeft,
          colors: [Ui.pink, Ui.background],
        ),
        borderRadius: radius,
        border: Border.all(color: Ui.soft),
        boxShadow: Ui.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          splashColor: Ui.soft,
          highlightColor: Ui.clear,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 49),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 11,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.map_outlined,
                    size: 25,
                    color: Ui.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'دیدن روی نقشه',
                      textAlign: TextAlign.right,
                      style: Ui.title.copyWith(
                        color: Ui.primary,
                        fontSize: 15,
                      ),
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

class _PlaceCard extends StatelessWidget {
  const _PlaceCard({
    super.key,
    required this.place,
    required this.saved,
    required this.onFavourite,
    required this.onTap,
  });

  final _Place place;
  final bool saved;
  final VoidCallback onFavourite;
  final VoidCallback onTap;

  static const double _photoWidth = 104;
  static const double _photoInset = 7;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: radius,
        border: Border.all(color: Ui.stroke),
        boxShadow: Ui.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned(
              left: _photoInset,
              top: _photoInset,
              bottom: _photoInset,
              width: _photoWidth,
              child: _PlacePhoto(place: place),
            ),
            InkWell(
              onTap: onTap,
              borderRadius: radius,
              splashColor: Ui.light,
              highlightColor: Ui.clear,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 110),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    _photoWidth + _photoInset + 12,
                    11,
                    13,
                    11,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              place.name,
                              textAlign: TextAlign.right,
                              style: Ui.title.copyWith(
                                fontSize: 16,
                                height: 1.55,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          ExcludeSemantics(
                            child: Icon(
                              place.icon,
                              color: Ui.soft,
                              size: 21,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.location_on_rounded,
                            size: 15,
                            color: Ui.ruby,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              '${place.category}، ${place.neighbourhood}',
                              textAlign: TextAlign.right,
                              style: Ui.note.copyWith(
                                fontSize: 11.5,
                                height: 1.6,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _PlaceMeta(place: place),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: _photoInset + _photoWidth - 40,
              top: _photoInset,
              child: _FavouriteButton(
                saved: saved,
                name: place.name,
                onTap: onFavourite,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlacePhoto extends StatelessWidget {
  const _PlacePhoto({required this.place});

  final _Place place;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            place.image,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
            errorBuilder: (context, error, stackTrace) {
              return DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: Ui.tile,
                ),
                child: Center(
                  child: Icon(
                    place.icon,
                    color: Ui.ruby,
                    size: 32,
                  ),
                ),
              );
            },
          ),
          Positioned(
            left: 0,
            bottom: 0,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 100),
              padding: const EdgeInsets.symmetric(
                horizontal: 7,
                vertical: 4,
              ),
              decoration: const BoxDecoration(
                color: Ui.pink,
                borderRadius: BorderRadius.only(
                  topRight: Radius.circular(12),
                  bottomLeft: Radius.circular(12),
                ),
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.location_on_rounded,
                      color: Ui.primary,
                      size: 13,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      place.distance,
                      maxLines: 1,
                      style: Ui.action.copyWith(
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FavouriteButton extends StatelessWidget {
  const _FavouriteButton({
    required this.saved,
    required this.name,
    required this.onTap,
  });

  final bool saved;
  final String name;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      toggled: saved,
      label: saved
          ? 'حذف $name از علاقه‌مندی‌ها'
          : 'افزودن $name به علاقه‌مندی‌ها',
      child: Material(
        type: MaterialType.transparency,
        child: InkResponse(
          onTap: onTap,
          radius: 20,
          splashColor: Ui.soft,
          highlightColor: Ui.clear,
          child: SizedBox.square(
            dimension: 40,
            child: Center(
              child: Container(
                width: 29,
                height: 29,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: Ui.white,
                  shape: BoxShape.circle,
                  boxShadow: Ui.shadow,
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: child,
                    );
                  },
                  child: Icon(
                    saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey(saved),
                    color: saved ? Ui.primary : Ui.ruby,
                    size: 17,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceMeta extends StatelessWidget {
  const _PlaceMeta({required this.place});

  final _Place place;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(
          Icons.account_balance_wallet_outlined,
          size: 15,
          color: Ui.primary,
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Align(
            alignment: Alignment.centerRight,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                place.price,
                maxLines: 1,
                style: Ui.note.copyWith(
                  color: Ui.ink,
                  fontSize: 11.5,
                  height: 1.6,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              place.rating,
              maxLines: 1,
              style: Ui.label.copyWith(
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(width: 2),
            const Icon(
              Icons.star_rounded,
              size: 17,
              color: Ui.ruby,
            ),
          ],
        ),
      ],
    );
  }
}

class _EmptyPlaces extends StatelessWidget {
  const _EmptyPlaces({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 40,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 78,
            height: 78,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: Ui.tile,
            ),
            alignment: Alignment.center,
            child: Icon(
              icon,
              size: 36,
              color: Ui.ruby,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'هنوز مکانی در این دسته نیست',
            textAlign: TextAlign.center,
            style: Ui.title.copyWith(
              color: Ui.ink,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'فعلاً دسته‌های دیگر را ببین؛ به‌زودی پیشنهادهای تازه‌ای اضافه می‌کنیم.',
            textAlign: TextAlign.center,
            style: Ui.note,
          ),
        ],
      ),
    );
  }
}

class _PlaceDetailPage extends StatelessWidget {
  const _PlaceDetailPage({
    required this.place,
    required this.saved,
    required this.onBack,
    required this.onFavourite,
    required this.onShare,
    required this.onMap,
    required this.onDirections,
  });

  final _Place place;
  final bool saved;
  final VoidCallback onBack;
  final VoidCallback onFavourite;
  final VoidCallback onShare;
  final VoidCallback onMap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    final detail = _PlaceDetailData.forPlace(place);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Ui.white,
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    _DetailPhotoHeader(
                      place: place,
                      saved: saved,
                      onBack: onBack,
                      onFavourite: onFavourite,
                      onShare: onShare,
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _DetailIdentity(
                        place: place,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _AmenityWrap(
                        amenities: detail.amenities,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _DetailSection(
                        title: 'درباره این مکان',
                        child: Text(
                          detail.description,
                          textAlign: TextAlign.right,
                          style: Ui.body.copyWith(
                            fontSize: 13.5,
                            height: 1.9,
                            color: Ui.ink,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _InfoCard(detail: detail),
                    ),
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: _DetailSection(
                        title: 'نظر کاربران',
                        child: Column(
                          children: [
                            for (int index = 0;
                                index < detail.reviews.length;
                                index++) ...[
                              if (index != 0)
                                const SizedBox(height: 10),
                              _ReviewCard(
                                review: detail.reviews[index],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 96),
                child: _StickyDetailActions(
                  onMap: onMap,
                  onDirections: onDirections,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailPhotoHeader extends StatelessWidget {
  const _DetailPhotoHeader({
    required this.place,
    required this.saved,
    required this.onBack,
    required this.onFavourite,
    required this.onShare,
  });

  final _Place place;
  final bool saved;
  final VoidCallback onBack;
  final VoidCallback onFavourite;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.asset(
              place.image,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: (context, error, stackTrace) {
                return DecoratedBox(
                  decoration: const BoxDecoration(
                    gradient: Ui.tile,
                  ),
                  child: Center(
                    child: Icon(
                      place.icon,
                      color: Ui.ruby,
                      size: 58,
                    ),
                  ),
                );
              },
            ),
            Positioned(
              top: 14,
              right: 14,
              child: _PhotoActionButton(
                semanticLabel: 'بازگشت',
                icon: Icons.arrow_forward_rounded,
                onTap: onBack,
              ),
            ),
            Positioned(
              top: 14,
              left: 14,
              child: Row(
                textDirection: TextDirection.ltr,
                children: [
                  _PhotoActionButton(
                    semanticLabel: 'اشتراک‌گذاری',
                    icon: Icons.share_outlined,
                    onTap: onShare,
                  ),
                  const SizedBox(width: 8),
                  _PhotoActionButton(
                    semanticLabel: saved
                        ? 'حذف از علاقه‌مندی‌ها'
                        : 'افزودن به علاقه‌مندی‌ها',
                    icon: saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: saved ? Ui.primary : Ui.ruby,
                    onTap: onFavourite,
                  ),
                ],
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 14,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: TextDirection.ltr,
                children: [
                  _GalleryDot(active: false),
                  const SizedBox(width: 6),
                  _GalleryDot(active: true),
                  const SizedBox(width: 6),
                  _GalleryDot(active: false),
                  const SizedBox(width: 6),
                  _GalleryDot(active: false),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PhotoActionButton extends StatelessWidget {
  const _PhotoActionButton({
    required this.semanticLabel,
    required this.icon,
    required this.onTap,
    this.iconColor = Ui.ruby,
  });

  final String semanticLabel;
  final IconData icon;
  final VoidCallback onTap;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: semanticLabel,
      child: Material(
        color: Ui.white,
        shape: const CircleBorder(),
        elevation: 0,
        shadowColor: Ui.shade,
        child: InkResponse(
          onTap: onTap,
          radius: 23,
          splashColor: Ui.soft,
          highlightColor: Ui.clear,
          child: SizedBox.square(
            dimension: 46,
            child: Icon(
              icon,
              size: 24,
              color: iconColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _GalleryDot extends StatelessWidget {
  const _GalleryDot({required this.active});

  final bool active;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: active ? 22 : 8,
      height: 8,
      decoration: BoxDecoration(
        color: active ? Ui.white : Ui.soft,
        borderRadius: BorderRadius.circular(10),
        boxShadow: active ? Ui.shadow : null,
      ),
    );
  }
}

class _DetailIdentity extends StatelessWidget {
  const _DetailIdentity({required this.place});

  final _Place place;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                place.name,
                textAlign: TextAlign.right,
                style: Ui.hero.copyWith(
                  color: Ui.ink,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  height: 1.4,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: Ui.pink,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Ui.light),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    place.icon,
                    size: 16,
                    color: Ui.primary,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    place.category,
                    style: Ui.action.copyWith(
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(
              Icons.location_on_outlined,
              size: 18,
              color: Ui.ruby,
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                place.neighbourhood,
                textAlign: TextAlign.right,
                style: Ui.note.copyWith(
                  fontSize: 13,
                  color: Ui.muted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 13),
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: [
            _MetricChip(
              icon: Icons.star_rounded,
              text: place.rating,
            ),
            _MetricChip(
              icon: Icons.near_me_outlined,
              text: place.distance,
            ),
            _MetricChip(
              icon: Icons.account_balance_wallet_outlined,
              text: place.price,
              flexible: true,
            ),
          ],
        ),
      ],
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.text,
    this.flexible = false,
  });

  final IconData icon;
  final String text;
  final bool flexible;

  @override
  Widget build(BuildContext context) {
    final child = Container(
      constraints: flexible
          ? const BoxConstraints(maxWidth: 230)
          : null,
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Ui.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Ui.light),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 16,
            color: Ui.ruby,
          ),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Ui.label.copyWith(
                fontSize: 11.5,
                color: Ui.ink,
              ),
            ),
          ),
        ],
      ),
    );

    return child;
  }
}

class _AmenityWrap extends StatelessWidget {
  const _AmenityWrap({required this.amenities});

  final List<_Amenity> amenities;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 7,
      runSpacing: 8,
      children: [
        for (final amenity in amenities)
          _AmenityChip(amenity: amenity),
      ],
    );
  }
}

class _AmenityChip extends StatelessWidget {
  const _AmenityChip({required this.amenity});

  final _Amenity amenity;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: Ui.background,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Ui.light),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            amenity.icon,
            size: 17,
            color: Ui.ruby,
          ),
          const SizedBox(width: 5),
          Text(
            amenity.label,
            style: Ui.label.copyWith(
              color: Ui.ink,
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  const _DetailSection({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.right,
          style: Ui.heading.copyWith(
            color: Ui.ink,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.detail});

  final _PlaceDetailData detail;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Ui.panel(mini: true),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 3,
      ),
      child: Column(
        children: [
          _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'آدرس',
            value: detail.address,
          ),
          const Divider(height: 1),
          _InfoRow(
            icon: Icons.schedule_outlined,
            label: 'ساعت کاری',
            value: detail.hours,
            trailing: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: Ui.background,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Ui.light),
              ),
              child: Text(
                'باز است',
                style: Ui.label.copyWith(
                  color: Ui.primary,
                  fontSize: 10.5,
                ),
              ),
            ),
          ),
          const Divider(height: 1),
          _InfoRow(
            icon: Icons.phone_outlined,
            label: 'تلفن',
            value: detail.phone,
          ),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });

  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: Ui.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 19,
              color: Ui.ruby,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  label,
                  textAlign: TextAlign.right,
                  style: Ui.note.copyWith(
                    fontSize: 10.5,
                    color: Ui.muted,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  textAlign: TextAlign.right,
                  style: Ui.body.copyWith(
                    fontSize: 12.5,
                    height: 1.65,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 8),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final _Review review;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: Ui.panel(mini: true),
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: Ui.tile,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 21,
                  color: Ui.ruby,
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  review.name,
                  textAlign: TextAlign.right,
                  style: Ui.title.copyWith(
                    fontSize: 13.5,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                textDirection: TextDirection.ltr,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 17,
                    color: Ui.ruby,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    review.rating,
                    style: Ui.label.copyWith(
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            review.text,
            textAlign: TextAlign.right,
            style: Ui.body.copyWith(
              fontSize: 12.5,
              height: 1.75,
            ),
          ),
        ],
      ),
    );
  }
}

class _StickyDetailActions extends StatelessWidget {
  const _StickyDetailActions({
    required this.onMap,
    required this.onDirections,
  });

  final VoidCallback onMap;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Ui.stroke),
        boxShadow: Ui.raised,
      ),
      padding: const EdgeInsets.all(8),
      child: Row(
        children: [
          Expanded(
            child: _DetailActionButton(
              label: 'نمایش روی نقشه',
              icon: Icons.location_on_outlined,
              filled: false,
              onTap: onMap,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _DetailActionButton(
              label: 'مسیریابی',
              icon: Icons.near_me_rounded,
              filled: true,
              onTap: onDirections,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailActionButton extends StatelessWidget {
  const _DetailActionButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(17);

    return Material(
      color: filled ? Ui.primary : Ui.background,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        splashColor: filled ? Ui.shine : Ui.soft,
        highlightColor: Ui.clear,
        child: Container(
          constraints: const BoxConstraints(minHeight: 50),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: filled ? Ui.primary : Ui.soft,
            ),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 11,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 20,
                color: filled ? Ui.white : Ui.primary,
              ),
              const SizedBox(width: 7),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: Ui.button.copyWith(
                      color: filled ? Ui.white : Ui.primary,
                      fontSize: 13.5,
                    ),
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

class _Amenity {
  const _Amenity(this.label, this.icon);

  final String label;
  final IconData icon;
}

class _Review {
  const _Review({
    required this.name,
    required this.rating,
    required this.text,
  });

  final String name;
  final String rating;
  final String text;
}

class _PlaceDetailData {
  const _PlaceDetailData({
    required this.amenities,
    required this.description,
    required this.address,
    required this.hours,
    required this.phone,
    required this.reviews,
  });

  final List<_Amenity> amenities;
  final String description;
  final String address;
  final String hours;
  final String phone;
  final List<_Review> reviews;

  factory _PlaceDetailData.forPlace(_Place place) {
    switch (place.category) {
      case 'کافه':
        return const _PlaceDetailData(
          amenities: [
            _Amenity('فضای دنج', Icons.weekend_outlined),
            _Amenity('مناسب قرار اول', Icons.favorite_border_rounded),
            _Amenity('وای‌فای', Icons.wifi_rounded),
            _Amenity('پارکینگ', Icons.local_parking_outlined),
          ],
          description:
              'کافه بهار فضای آرام و صمیمی با نور ملایم، میزهای دونفره و موسیقی دلنشین دارد. برای یک قرار اول، گفت‌وگوی دونفره یا یک عصر آرام انتخاب مناسبی است و منوی کافه شامل نوشیدنی‌های گرم، دسر و میان‌وعده‌های سبک می‌شود.',
          address: 'سعادت‌آباد، خیابان سرو غربی',
          hours: '۹ تا ۲۳',
          phone: '۰۲۱-۲۲۳۳۴۴۵۵',
          reviews: [
            _Review(
              name: 'نگار',
              rating: '۴٫۹',
              text:
                  'فضایش برای قرار اول خیلی آرام و دوست‌داشتنی بود و میزهای دونفره حس خوبی داشت.',
            ),
            _Review(
              name: 'آراد',
              rating: '۴٫۷',
              text:
                  'قهوه خوب بود، محیط شلوغ نبود و برای یک گفت‌وگوی طولانی انتخاب مناسبی است.',
            ),
          ],
        );

      case 'رستوران':
        return const _PlaceDetailData(
          amenities: [
            _Amenity('فضای آرام', Icons.weekend_outlined),
            _Amenity('مناسب دونفره', Icons.favorite_border_rounded),
            _Amenity('رزرو میز', Icons.event_available_outlined),
            _Amenity('پارکینگ', Icons.local_parking_outlined),
          ],
          description:
              'رستوران ماه محیطی مرتب و آرام با میزهای مناسب دونفره دارد و برای قرارهای شام یا مناسبت‌های کوچک گزینه خوبی است. منو ترکیبی از غذاهای ایرانی و چند انتخاب محبوب بین‌المللی دارد و فضای داخلی برای گفت‌وگو راحت و کم‌سر‌وصدا طراحی شده است.',
          address: 'ونک، خیابان ملاصدرا',
          hours: '۱۲ تا ۲۴',
          phone: '۰۲۱-۸۸۷۷۶۶۵۵',
          reviews: [
            _Review(
              name: 'هستی',
              rating: '۴٫۸',
              text:
                  'محیط خیلی مرتب و آرام بود و برای شام دونفره انتخاب خوبی محسوب می‌شود.',
            ),
            _Review(
              name: 'سام',
              rating: '۴٫۶',
              text:
                  'کیفیت غذا خوب بود و فاصله میزها باعث می‌شد گفت‌وگوی راحت‌تری داشته باشیم.',
            ),
          ],
        );

      case 'سینما':
        return const _PlaceDetailData(
          amenities: [
            _Amenity('صندلی راحت', Icons.event_seat_outlined),
            _Amenity('قرار دونفره', Icons.favorite_border_rounded),
            _Amenity('کافه', Icons.local_cafe_outlined),
            _Amenity('پارکینگ', Icons.local_parking_outlined),
          ],
          description:
              'سینما لاله یک انتخاب ساده و راحت برای قرارهای دونفره است. سالن‌ها صندلی‌های مناسب، فضای تمیز و دسترسی خوبی دارند و در بخش انتظار نیز کافه کوچکی برای نوشیدنی و گفت‌وگو پیش یا پس از فیلم در نظر گرفته شده است.',
          address: 'خیابان ولیعصر، بالاتر از میدان ونک',
          hours: '۱۰ تا ۲۴',
          phone: '۰۲۱-۸۸۸۸۱۲۳۴',
          reviews: [
            _Review(
              name: 'رها',
              rating: '۴٫۷',
              text:
                  'سالن تمیز بود و صندلی‌ها راحت بودند؛ برای یک قرار سبک و بدون دردسر خوب است.',
            ),
            _Review(
              name: 'کیان',
              rating: '۴٫۵',
              text:
                  'دسترسی مناسب و فضای انتظار خوبی دارد و بعد از فیلم هم می‌شود کمی نشست و صحبت کرد.',
            ),
          ],
        );

      case 'گل‌فروشی':
        return const _PlaceDetailData(
          amenities: [
            _Amenity('دسته‌گل آماده', Icons.local_florist_outlined),
            _Amenity('سفارش فوری', Icons.schedule_outlined),
            _Amenity('بسته‌بندی هدیه', Icons.card_giftcard_outlined),
            _Amenity('پارکینگ نزدیک', Icons.local_parking_outlined),
          ],
          description:
              'گل‌فروشی رز مجموعه‌ای از گل‌های تازه، دسته‌گل‌های آماده و بسته‌بندی‌های هدیه دارد. برای خرید یک هدیه کوچک پیش از قرار یا انتخاب گل برای مناسبت‌های دونفره، گزینه‌ای سریع و جمع‌وجور با تنوع مناسب است.',
          address: 'تجریش، خیابان شهرداری',
          hours: '۸ تا ۲۲',
          phone: '۰۲۱-۲۲۷۷۴۴۱۱',
          reviews: [
            _Review(
              name: 'سارا',
              rating: '۵',
              text:
                  'گل‌ها خیلی تازه بودند و بسته‌بندی ساده و شیکی برای هدیه آماده کردند.',
            ),
            _Review(
              name: 'امیر',
              rating: '۴٫۸',
              text:
                  'سفارش سریع آماده شد و برای خرید گل قبل از قرار گزینه خیلی راحتی بود.',
            ),
          ],
        );

      default:
        return _PlaceDetailData(
          amenities: const [
            _Amenity('فضای آرام', Icons.weekend_outlined),
            _Amenity('مناسب دونفره', Icons.favorite_border_rounded),
            _Amenity('دسترسی خوب', Icons.directions_outlined),
            _Amenity('پارکینگ', Icons.local_parking_outlined),
          ],
          description:
              '${place.name} یکی از پیشنهادهای نزدیک برای یک قرار دونفره آرام است. فضای این مکان برای گفت‌وگو و وقت‌گذرانی راحت طراحی شده و دسترسی مناسبی از ${place.neighbourhood} دارد.',
          address: '${place.neighbourhood}، محدوده مرکزی',
          hours: '۹ تا ۲۳',
          phone: '۰۲۱-۲۲۳۳۴۴۵۵',
          reviews: const [
            _Review(
              name: 'نیلوفر',
              rating: '۴٫۸',
              text:
                  'محیط آرام و دلنشینی داشت و برای یک قرار دونفره انتخاب خوبی بود.',
            ),
            _Review(
              name: 'بردیا',
              rating: '۴٫۶',
              text:
                  'دسترسی خوب بود و تجربه کلی مکان را دوست داشتم.',
            ),
          ],
        );
    }
  }
}
