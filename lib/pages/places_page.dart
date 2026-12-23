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

  @override
  Widget build(BuildContext context) {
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
                            if (index != 0)
                              const SizedBox(height: 12),
                            _PlaceCard(
                              key: ValueKey(visiblePlaces[index].name),
                              place: visiblePlaces[index],
                              saved: _saved.contains(
                                visiblePlaces[index].name,
                              ),
                              onFavourite: () => _toggleFavourite(
                                visiblePlaces[index],
                              ),
                              onTap: () => _showNotice(
                                'صفحه اطلاعات مکان در قدم بعدی ساخته می‌شود',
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
