import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/photo_viewer.dart';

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
      isLavikPick: true,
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
      isLavikPick: true,
    ),
  ];

  int _selectedCategory = 0;
  final Set<String> _saved = <String>{};
  final List<_Layer> _layers = <_Layer>[];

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
    setState(() => _layers.add(_Layer.detail(place)));
  }

  void _openMap() {
    setState(() => _layers.add(_Layer.map()));
  }

  void _closeLayer() {
    if (_layers.isNotEmpty) {
      setState(() => _layers.removeLast());
    }
  }

  Future<bool> _handleBack() async {
    _closeLayer();
    return false;
  }

  /// Detail → map. Returns to the map underneath when there is one, so the
  /// back history never grows in circles.
  void _showOnMap(_Place place) {
    final below = _layers.length > 1 ? _layers[_layers.length - 2] : null;

    if (below != null && below.isMap) {
      below.mapKey!.currentState?.focusOn(place);
      _closeLayer();
    } else {
      setState(() => _layers.add(_Layer.map(place: place)));
    }
  }

  /// Map → detail. Returns to the same place's detail when it opened the map.
  void _showDetail(_Place place) {
    final below = _layers.length > 1 ? _layers[_layers.length - 2] : null;

    if (below != null && below.place == place) {
      _closeLayer();
    } else {
      _openPlace(place);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Covered pages stay alive, so going back restores them as they were.
    return WillPopScope(
      onWillPop: _layers.isEmpty ? null : _handleBack,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Visibility(
            key: const ValueKey('list'),
            visible: _layers.isEmpty,
            maintainState: true,
            child: _buildList(),
          ),
          for (final layer in _layers)
            Visibility(
              key: layer.key,
              visible: layer == _layers.last,
              maintainState: true,
              child: layer.isMap ? _buildMap(layer) : _buildDetail(layer.place!),
            ),
        ],
      ),
    );
  }

  Widget _buildMap(_Layer layer) {
    return _PlacesMapPage(
      key: layer.mapKey,
      initialPlace: layer.place,
      saved: _saved,
      onBack: _closeLayer,
      onFavourite: _toggleFavourite,
      onOpenPlace: _showDetail,
      onDirections: () => _showNotice(
        'مسیریابی در قدم بعدی وصل می‌شود',
      ),
    );
  }

  Widget _buildDetail(_Place place) {
    return _PlaceDetailPage(
      place: place,
      saved: _saved.contains(place.name),
      onBack: _closeLayer,
      onFavourite: () => _toggleFavourite(place),
      onShare: () => _showNotice(
        'اشتراک‌گذاری در نسخه نمایشی هنوز فعال نیست',
      ),
      onMap: () => _showOnMap(place),
      onDirections: () => _showNotice(
        'مسیریابی در قدم بعدی وصل می‌شود',
      ),
    );
  }

  Widget _buildList() {
    final category = _categories[_selectedCategory].$1;
    final filtered = _selectedCategory == 0
        ? List<_Place>.of(_places)
        : _places.where((place) => place.category == category).toList();
    // «پیشنهاد لاویک» paid boost first; nearest order kept otherwise.
    final indexed = filtered.asMap().entries.toList()
      ..sort((a, b) {
        final boost =
            (b.value.isLavikPick ? 1 : 0) - (a.value.isLavikPick ? 1 : 0);
        return boost != 0 ? boost : a.key.compareTo(b.key);
      });
    final visiblePlaces = indexed.map((e) => e.value).toList();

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
                  onTap: _openMap,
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
    this.isLavikPick = false,
  });

  final String name;
  final String category;
  final String neighbourhood;
  final String rating;
  final String price;
  final String distance;
  final String image;
  final IconData icon;
  // «پیشنهاد لاویک» paid boost badge; badged places list first.
  final bool isLavikPick;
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

class _LavikBadge extends StatelessWidget {
  const _LavikBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.auto_awesome_rounded, size: 12, color: Ui.white),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'پیشنهاد لاویک',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Ui.label.copyWith(color: Ui.white, height: 1.5),
            ),
          ),
        ],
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
                      if (place.isLavikPick) ...[
                        const Align(
                          alignment: Alignment.centerRight,
                          child: _LavikBadge(),
                        ),
                        const SizedBox(height: 5),
                      ],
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

class _PlaceDetailPage extends StatefulWidget {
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
  State<_PlaceDetailPage> createState() => _PlaceDetailPageState();
}

class _PlaceDetailPageState extends State<_PlaceDetailPage> {
  late List<_Review> _reviews;

  @override
  void initState() {
    super.initState();
    _reviews = List<_Review>.of(
      _PlaceDetailData.forPlace(widget.place).reviews,
    );
  }

  @override
  void didUpdateWidget(_PlaceDetailPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.place.name != widget.place.name) {
      _reviews = List<_Review>.of(
        _PlaceDetailData.forPlace(widget.place).reviews,
      );
    }
  }

  Future<void> _openReviewForm() async {
    final review = await showModalBottomSheet<_Review>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _PlaceReviewFormSheet(),
    );
    if (review == null || !mounted) return;
    setState(() => _reviews = [review, ..._reviews]);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'نظرت ثبت شد',
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.center,
          style: Ui.body.copyWith(color: Ui.white),
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Ui.ink,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final saved = widget.saved;
    final onBack = widget.onBack;
    final onFavourite = widget.onFavourite;
    final onShare = widget.onShare;
    final onMap = widget.onMap;
    final onDirections = widget.onDirections;
    final detail = _PlaceDetailData.forPlace(place);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Ui.white,
        child: SafeArea(
          bottom: false,
          child: Stack(
            children: [
              ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.only(bottom: 112),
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
                                index < _reviews.length;
                                index++) ...[
                              if (index != 0)
                                const SizedBox(height: 10),
                              _ReviewCard(
                                review: _reviews[index],
                              ),
                            ],
                            const SizedBox(height: 14),
                            _WriteReviewButton(onTap: _openReviewForm),
                          ],
                        ),
                      ),
                    ),
                  ],
              ),
              Positioned(
                right: 12,
                left: 12,
                bottom: 12,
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

class _DetailPhotoHeader extends StatefulWidget {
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
  State<_DetailPhotoHeader> createState() => _DetailPhotoHeaderState();
}

class _DetailPhotoHeaderState extends State<_DetailPhotoHeader> {
  int _page = 0;

  // Demo gallery until business photos connect: own photo first.
  List<String> get _images => <String>{
        widget.place.image,
        'assets/images/place_cafe.webp',
        'assets/images/place_restaurant.webp',
        'assets/images/place_flower.webp',
      }.take(3).toList();

  @override
  Widget build(BuildContext context) {
    final place = widget.place;
    final images = _images;
    return SizedBox(
      height: 260,
      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              key: const ValueKey<String>('place-gallery'),
              itemCount: images.length,
              onPageChanged: (index) => setState(() => _page = index),
              itemBuilder: (context, index) => GestureDetector(
                key: ValueKey<String>('place-photo-$index'),
                onTap: () => showPhotoViewer(
                  context,
                  images: images,
                  initialIndex: index,
                  fallbackIcon: place.icon,
                ),
                child: Image.asset(
                  images[index],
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
              ),
            ),
            if (images.length > 1)
              Positioned(
                bottom: 12,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(images.length, (index) {
                    final active = index == _page;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 3),
                      width: active ? 18 : 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: active ? Ui.primary : Ui.white.withAlpha(200),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Ui.soft, width: 0.6),
                      ),
                    );
                  }),
                ),
              ),
            Positioned(
              top: 14,
              right: 14,
              child: _PhotoActionButton(
                semanticLabel: 'بازگشت',
                icon: Icons.arrow_forward_rounded,
                onTap: widget.onBack,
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
                    onTap: widget.onShare,
                  ),
                  const SizedBox(width: 8),
                  _PhotoActionButton(
                    semanticLabel: widget.saved
                        ? 'حذف از علاقه‌مندی‌ها'
                        : 'افزودن به علاقه‌مندی‌ها',
                    icon: widget.saved
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    iconColor: widget.saved ? Ui.primary : Ui.ruby,
                    onTap: widget.onFavourite,
                  ),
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
              // Directional icons must not mirror in RTL: the back arrow
              // has to keep pointing right.
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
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
        if (place.isLavikPick) ...[
          const Align(
            alignment: Alignment.centerRight,
            child: _LavikBadge(),
          ),
          const SizedBox(height: 8),
        ],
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
          if (review.text.isNotEmpty) ...[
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
        ],
      ),
    );
  }
}


class _WriteReviewButton extends StatelessWidget {
  const _WriteReviewButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);
    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        color: Ui.light,
        borderRadius: radius,
        border: Border.all(color: Ui.soft),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: Ui.soft.withAlpha(90),
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.rate_review_outlined, size: 20, color: Ui.primary),
                const SizedBox(width: 8),
                Text('ثبت نظر', style: Ui.action),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PlaceReviewFormSheet extends StatefulWidget {
  const _PlaceReviewFormSheet();

  @override
  State<_PlaceReviewFormSheet> createState() => _PlaceReviewFormSheetState();
}

class _PlaceReviewFormSheetState extends State<_PlaceReviewFormSheet> {
  int _stars = 0;
  bool _showStarError = false;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_stars == 0) {
      setState(() => _showStarError = true);
      return;
    }
    const persianDigits = ['۰', '۱', '۲', '۳', '۴', '۵'];
    Navigator.of(context).pop(
      _Review(
        name: 'شما',
        rating: persianDigits[_stars],
        text: _controller.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Container(
          decoration: const BoxDecoration(
            color: Ui.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Ui.soft,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'ثبت نظر',
                textAlign: TextAlign.right,
                style: Ui.heading.copyWith(
                  color: Ui.ink,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                textDirection: TextDirection.ltr,
                children: [
                  for (int i = 1; i <= 5; i++)
                    IconButton(
                      onPressed: () => setState(() {
                        _stars = i;
                        _showStarError = false;
                      }),
                      icon: i <= _stars
                          ? const Icon(
                              Icons.star_rounded,
                              size: 34,
                              color: Ui.ruby,
                            )
                          : const Stack(
                              alignment: Alignment.center,
                              children: [
                                Icon(
                                  Icons.star_rounded,
                                  size: 34,
                                  color: Ui.white,
                                ),
                                Icon(
                                  Icons.star_border_rounded,
                                  size: 34,
                                  color: Ui.rose,
                                ),
                              ],
                            ),
                    ),
                ],
              ),
              if (_showStarError) ...[
                const SizedBox(height: 4),
                Text(
                  'اول ستاره بده',
                  textAlign: TextAlign.center,
                  style: Ui.note.copyWith(color: Ui.primary),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                controller: _controller,
                maxLines: 3,
                textAlign: TextAlign.right,
                style: Ui.body.copyWith(fontSize: 13.5, height: 1.8),
                decoration: InputDecoration(
                  hintText: 'نظرت را بنویس… (اختیاری)',
                  hintStyle: Ui.note,
                  filled: true,
                  fillColor: Ui.white,
                  contentPadding: const EdgeInsets.all(14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.stroke),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.stroke),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Ui.primary),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                height: 52,
                decoration: BoxDecoration(
                  gradient: Ui.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    onTap: _submit,
                    borderRadius: BorderRadius.circular(16),
                    child: Center(
                      child: Text('ثبت نظر', style: Ui.button),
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
/// One subpage stacked above the list: a place detail or the demo map.
class _Layer {
  _Layer.detail(_Place this.place) : mapKey = null;

  _Layer.map({this.place}) : mapKey = GlobalKey<_PlacesMapPageState>();

  final _Place? place;
  final GlobalKey<_PlacesMapPageState>? mapKey;
  final Key key = UniqueKey();

  bool get isMap => mapKey != null;
}

class _PlacesMapPage extends StatefulWidget {
  const _PlacesMapPage({
    super.key,
    required this.initialPlace,
    required this.saved,
    required this.onBack,
    required this.onFavourite,
    required this.onOpenPlace,
    required this.onDirections,
  });

  final _Place? initialPlace;
  final Set<String> saved;
  final VoidCallback onBack;
  final ValueChanged<_Place> onFavourite;
  final ValueChanged<_Place> onOpenPlace;
  final VoidCallback onDirections;

  @override
  State<_PlacesMapPage> createState() => _PlacesMapPageState();
}

class _PlacesMapPageState extends State<_PlacesMapPage> {
  static const _allPlaces = _PlacesPageState._places;
  static const _categories = _PlacesPageState._categories;

  /// Fixed demo positions on the drawn city; not real coordinates.
  static const _spots = <String, Offset>{
    'کافه بهار': Offset(455, 545),
    'رستوران ماه': Offset(560, 530),
    'سینما لاله': Offset(540, 412),
    'گل‌فروشی رز': Offset(385, 630),
  };

  static const double _railWidth = 50;
  static const double _edge = 12;
  static const double _navSpace = 98;

  final TextEditingController _search = TextEditingController();
  late _Place _selected = widget.initialPlace ?? _allPlaces.first;
  int _category = 0;
  double _mapWidth = 0;
  double _mapHeight = 0;
  Offset _pan = Offset.zero;
  double _zoom = 1;
  double _zoomStart = 1;
  bool _gesturing = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void focusOn(_Place place) {
    setState(() {
      _category = 0;
      _search.clear();
      _selected = place;
      _pan = Offset.zero;
      _zoom = 1;
    });
  }

  static String _normalise(String text) {
    return text
        .replaceAll('ي', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('آ', 'ا')
        .replaceAll(RegExp('[\\s\u200c]'), '')
        .toLowerCase();
  }

  List<_Place> get _visible {
    final query = _normalise(_search.text);
    final category = _categories[_category].$1;

    return [
      for (final place in _allPlaces)
        if ((_category == 0 || place.category == category) &&
            (query.isEmpty ||
                _normalise(place.name).contains(query) ||
                _normalise(place.neighbourhood).contains(query)))
          place,
    ];
  }

  void _applyFilter(VoidCallback change) {
    setState(() {
      change();
      final visible = _visible;
      if (visible.isNotEmpty && !visible.contains(_selected)) {
        _selected = visible.first;
      }
    });
  }

  /// Centres the selected pin as far as possible while every visible pin
  /// stays clear of the rail, the search pill and the bottom card.
  Offset _camera(Rect free, double scale, List<_Place> visible, Size view) {
    Offset spot(_Place place) =>
        (_spots[place.name]! - _DemoCity.bounds.topLeft) * scale;

    double fit(double wanted, double low, double high) =>
        low > high ? (low + high) / 2 : wanted.clamp(low, high);

    final target = spot(_selected);
    var x = free.center.dx - target.dx;
    var y = free.center.dy + 18 - target.dy;

    if (visible.isNotEmpty) {
      final points = visible.map(spot);
      final minX = points.map((p) => p.dx).reduce(math.min);
      final maxX = points.map((p) => p.dx).reduce(math.max);
      final minY = points.map((p) => p.dy).reduce(math.min);
      final maxY = points.map((p) => p.dy).reduce(math.max);
      x = fit(x, free.left + 44 - minX, free.right - 44 - maxX);
      y = fit(y, free.top + 66 - minY, free.bottom - 34 - maxY);
    }

    final world = _DemoCity.bounds.size * scale;
    return Offset(
      x.clamp(math.min(0, view.width - world.width), 0),
      y.clamp(math.min(0, view.height - world.height), 0),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: Ui.background,
        clipBehavior: Clip.hardEdge,
        child: LayoutBuilder(builder: _buildMap),
      ),
    );
  }

  Widget _buildMap(BuildContext context, BoxConstraints constraints) {
    final media = MediaQuery.of(context);
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    final keyboard = View.of(context).viewInsets.bottom > 0;

    // The map keeps its full height while the keyboard is open.
    if (_mapWidth != width || !keyboard) {
      _mapWidth = width;
      _mapHeight = height;
    }
    final view = Size(width, math.max(height, _mapHeight));

    // Clears the floating navigation whether it overlays the page or not.
    final overlaid = !keyboard && height > media.size.height - 72;
    final bottom = overlaid
        ? math.max(media.padding.bottom, _navSpace + media.viewPadding.bottom)
        : 0.0;

    final visible = _visible;
    final showCard = visible.isNotEmpty && !keyboard;
    final cardHeight = showCard ? media.textScaler.scale(70) + 74 : 0.0;
    final top = media.padding.top + _edge;
    final cardTop = height - bottom - _edge - cardHeight;
    final free = Rect.fromLTRB(
      _edge + _railWidth,
      top + 48,
      width,
      math.max(top + 120, cardTop - 4),
    );

    final scale = [
      math
          .min((free.width - 88) / 215, (view.height - 334) / 245)
          .clamp(.78, 1.25),
      width / _DemoCity.bounds.width,
      view.height / _DemoCity.bounds.height,
    ].reduce(math.max).toDouble() * _zoom;

    final railItem = ((cardTop - 10 - top - 10) / _categories.length)
        .clamp(40.0, 46.0)
        .toDouble();

    final baseCamera = _camera(free, scale, visible, view);
    final world = _DemoCity.bounds.size * scale;
    double fitAxis(double value, double viewSize, double worldSize) {
      final slack = viewSize - worldSize;
      // Zoomed far out the whole city is smaller than the screen: centre it.
      return slack >= 0 ? slack / 2 : value.clamp(slack, 0);
    }

    final camera = Offset(
      fitAxis(baseCamera.dx + _pan.dx, view.width, world.width),
      fitAxis(baseCamera.dy + _pan.dy, view.height, world.height),
    );
    _pan = camera - baseCamera;

    return Stack(
      alignment: Alignment.topLeft,
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onScaleStart: (_) => setState(() {
              _zoomStart = _zoom;
              _gesturing = true;
            }),
            onScaleUpdate: (d) => setState(() {
              final nextZoom = (_zoomStart * d.scale).clamp(0.5, 4.2);
              if (_zoom > 0) _pan *= nextZoom / _zoom;
              _zoom = nextZoom;
              _pan += d.focalPointDelta;
            }),
            onScaleEnd: (_) => setState(() => _gesturing = false),
            child: const SizedBox.expand(),
          ),
        ),
        TweenAnimationBuilder<Offset>(
          tween: Tween<Offset>(end: camera),
          duration: _gesturing
              ? Duration.zero
              : const Duration(milliseconds: 420),
          curve: Curves.easeOutCubic,
          child: _MapWorld(
            scale: scale,
            places: visible,
            spots: _spots,
            selected: _selected,
            onSelect: (place) {
              FocusScope.of(context).unfocus();
              setState(() => _selected = place);
            },
          ),
          builder: (context, camera, child) {
            return Transform.translate(
              offset: camera,
              child: SizedBox(
                width: _DemoCity.bounds.width * scale,
                height: _DemoCity.bounds.height * scale,
                child: child,
              ),
            );
          },
        ),
        if (visible.isEmpty)
          Positioned.fromRect(
            rect: free,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(Ui.md),
                child: _MapMessage(
                  icon: _categories[_category].$2,
                  searching: _search.text.trim().isNotEmpty,
                ),
              ),
            ),
          ),
        Positioned(
          left: _edge,
          top: top,
          width: _railWidth,
          height: math.max(0, cardTop - 10 - top),
          child: Center(
            child: _MapRail(
              itemHeight: railItem,
              selected: _category,
              onSelect: (index) => _applyFilter(() => _category = index),
            ),
          ),
        ),
        Positioned(
          top: top,
          right: _edge,
          child: _MapBackButton(onTap: widget.onBack),
        ),
        Positioned(
          top: top,
          left: 68,
          right: 68,
          child: _MapSearch(
            controller: _search,
            onChanged: () => _applyFilter(() {}),
          ),
        ),
        if (showCard)
          Positioned(
            left: _edge,
            right: _edge,
            bottom: bottom + _edge,
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 460),
                child: _MapPlaceCard(
                  place: _selected,
                  saved: widget.saved.contains(_selected.name),
                  onFavourite: () => widget.onFavourite(_selected),
                  onOpen: () {
                    FocusScope.of(context).unfocus();
                    widget.onOpenPlace(_selected);
                  },
                  onDirections: widget.onDirections,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _MapWorld extends StatelessWidget {
  const _MapWorld({
    required this.scale,
    required this.places,
    required this.spots,
    required this.selected,
    required this.onSelect,
  });

  final double scale;
  final List<_Place> places;
  final Map<String, Offset> spots;
  final _Place selected;
  final ValueChanged<_Place> onSelect;

  @override
  Widget build(BuildContext context) {
    final ordered = [...places]
      ..sort((a, b) {
        if (a == selected) return 1;
        if (b == selected) return -1;
        return spots[a.name]!.dy.compareTo(spots[b.name]!.dy);
      });

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: ExcludeSemantics(
            child: RepaintBoundary(
              child: CustomPaint(
                isComplex: true,
                painter: _CityPainter(scale),
                foregroundPainter: _CityLabelPainter(
                  scale: scale,
                  fontFamily: Theme.of(context)
                      .textTheme
                      .bodyMedium
                      ?.fontFamily,
                ),
              ),
            ),
          ),
        ),
        for (final place in ordered) ..._pin(place),
      ],
    );
  }

  List<Widget> _pin(_Place place) {
    final active = place == selected;
    final tip = (spots[place.name]! - _DemoCity.bounds.topLeft) * scale;
    final size = active ? const Size(52, 62) : const Size(44, 48);

    return [
      if (active) ...[
        Positioned(
          left: tip.dx - 46,
          top: tip.dy - 82,
          width: 92,
          height: 92,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Ui.rose.withValues(alpha: .38),
                border: Border.all(color: Ui.shine, width: 5),
              ),
            ),
          ),
        ),
        Positioned(
          left: tip.dx - 70,
          top: tip.dy + 3,
          width: 140,
          child: IgnorePointer(
            child: ExcludeSemantics(
              child: Center(
                heightFactor: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: Ui.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Ui.soft),
                    boxShadow: Ui.shadow,
                  ),
                  child: Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Ui.label.copyWith(fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
      Positioned(
        key: ValueKey(place.name),
        left: tip.dx - size.width / 2,
        top: tip.dy - size.height,
        width: size.width,
        height: size.height,
        child: Semantics(
          button: true,
          selected: active,
          label: '${place.name}، ${place.category}',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelect(place),
            child: CustomPaint(
              painter: _PinPainter(active: active),
              child: Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: active ? 52 : 41,
                  child: Icon(
                    active ? Icons.favorite_rounded : place.icon,
                    color: Ui.white,
                    size: active ? 26 : 19,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

class _PinPainter extends CustomPainter {
  const _PinPainter({required this.active});

  final bool active;

  @override
  void paint(Canvas canvas, Size size) {
    final radius = active ? 24.0 : 17.5;
    final centre = Offset(size.width / 2, active ? 26 : 20.5);
    final circle = Path()
      ..addOval(Rect.fromCircle(center: centre, radius: radius));
    final tail = Path()
      ..moveTo(centre.dx - radius * .62, centre.dy + radius * .7)
      ..quadraticBezierTo(
        centre.dx - radius * .16,
        centre.dy + radius * 1.12,
        centre.dx,
        size.height - 1,
      )
      ..quadraticBezierTo(
        centre.dx + radius * .16,
        centre.dy + radius * 1.12,
        centre.dx + radius * .62,
        centre.dy + radius * .7,
      )
      ..close();
    final pin = Path.combine(PathOperation.union, circle, tail);

    canvas
      ..drawPath(
        pin.shift(const Offset(0, 3)),
        Paint()
          ..color = Ui.center.withValues(alpha: .35)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(
        pin,
        Paint()
          ..shader =
              (active
                      ? Ui.accent
                      : const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Ui.ruby, Ui.primary],
                        ))
                  .createShader(Offset.zero & size),
      )
      ..drawPath(
        pin,
        Paint()
          ..color = Ui.white
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = active ? 3 : 2,
      );
  }

  @override
  bool shouldRepaint(covariant _PinPainter oldDelegate) {
    return oldDelegate.active != active;
  }
}

class _MapRail extends StatelessWidget {
  const _MapRail({
    required this.itemHeight,
    required this.selected,
    required this.onSelect,
  });

  final double itemHeight;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    const categories = _PlacesPageState._categories;
    final radius = BorderRadius.circular(25);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: radius,
        boxShadow: Ui.raised,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int index = 0; index < categories.length; index++)
                Semantics(
                  button: true,
                  selected: selected == index,
                  label: categories[index].$1,
                  child: InkResponse(
                    onTap: () => onSelect(index),
                    radius: 24,
                    splashColor: Ui.soft,
                    highlightColor: Ui.clear,
                    child: SizedBox(
                      width: 50,
                      height: itemHeight,
                      child: Center(
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: Curves.easeOut,
                          width: 38,
                          height: 38,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selected == index
                                ? Ui.primary
                                : Ui.background,
                            border: Border.all(
                              color: selected == index ? Ui.primary : Ui.light,
                            ),
                          ),
                          child: Icon(
                            categories[index].$2,
                            size: 21,
                            color: selected == index ? Ui.white : Ui.ruby,
                          ),
                        ),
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

class _MapBackButton extends StatelessWidget {
  const _MapBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: Ui.raised,
      ),
      child: _PhotoActionButton(
        semanticLabel: 'بازگشت',
        icon: Icons.arrow_forward_rounded,
        onTap: onTap,
      ),
    );
  }
}

class _MapSearch extends StatelessWidget {
  const _MapSearch({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      padding: const EdgeInsets.only(right: 13, left: 5),
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(23),
        boxShadow: Ui.raised,
      ),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, size: 22, color: Ui.ruby),
          const SizedBox(width: 7),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: (_) => onChanged(),
              onTapOutside: (_) => FocusScope.of(context).unfocus(),
              textInputAction: TextInputAction.search,
              textAlign: TextAlign.right,
              cursorColor: Ui.primary,
              style: Ui.note.copyWith(color: Ui.ink),
              decoration: const InputDecoration(
                hintText: 'جست‌وجوی مکان یا محله',
                hintMaxLines: 1,
                hintStyle: Ui.note,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.symmetric(vertical: 9),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
              ),
            ),
          ),
          if (controller.text.isNotEmpty)
            Semantics(
              button: true,
              label: 'پاک کردن جست‌وجو',
              child: InkResponse(
                onTap: () {
                  controller.clear();
                  onChanged();
                },
                radius: 18,
                child: const SizedBox(
                  width: 32,
                  height: 44,
                  child: Icon(Icons.close_rounded, size: 18, color: Ui.muted),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MapMessage extends StatelessWidget {
  const _MapMessage({required this.icon, required this.searching});

  final IconData icon;
  final bool searching;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 250),
      decoration: Ui.panel(),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 58,
            height: 58,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: Ui.tile,
              border: Border.all(color: Ui.light, width: 2),
            ),
            child: Icon(
              searching ? Icons.search_off_rounded : icon,
              size: 28,
              color: Ui.ruby,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            searching
                ? 'مکانی با این نام پیدا نشد'
                : 'هنوز مکانی در این دسته نیست',
            textAlign: TextAlign.center,
            style: Ui.title,
          ),
          const SizedBox(height: 4),
          Text(
            searching
                ? 'نام یا محله دیگری را امتحان کن.'
                : 'به‌زودی پیشنهادهای قشنگی به نقشه اضافه می‌کنیم.',
            textAlign: TextAlign.center,
            style: Ui.note,
          ),
        ],
      ),
    );
  }
}

class _MapPlaceCard extends StatelessWidget {
  const _MapPlaceCard({
    required this.place,
    required this.saved,
    required this.onFavourite,
    required this.onOpen,
    required this.onDirections,
  });

  final _Place place;
  final bool saved;
  final VoidCallback onFavourite;
  final VoidCallback onOpen;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: Ui.round,
        border: Border.all(color: Ui.stroke),
        boxShadow: Ui.raised,
      ),
      padding: const EdgeInsets.all(10),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 100,
              child: ClipRRect(
                borderRadius: Ui.small,
                child: Image.asset(
                  place.image,
                  key: ValueKey(place.image),
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stackTrace) {
                    return DecoratedBox(
                      decoration: const BoxDecoration(gradient: Ui.tile),
                      child: Center(
                        child: Icon(place.icon, color: Ui.ruby, size: 32),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _facts()),
                      _FavouriteButton(
                        saved: saved,
                        name: place.name,
                        onTap: onFavourite,
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: _MapCardButton(
                          label: 'مشاهده مکان',
                          icon: Icons.location_on_rounded,
                          filled: true,
                          onTap: onOpen,
                        ),
                      ),
                      const SizedBox(width: 7),
                      Expanded(
                        flex: 4,
                        child: _MapCardButton(
                          label: 'مسیریابی',
                          icon: Icons.near_me_rounded,
                          filled: false,
                          onTap: onDirections,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _facts() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          place.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: Ui.title.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            height: 1.5,
          ),
        ),
        Text(
          '${place.category} • ${place.neighbourhood}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: Ui.note.copyWith(fontSize: 12),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerRight,
          child: Row(
            children: [
              const Icon(Icons.location_on_rounded, size: 15, color: Ui.ruby),
              const SizedBox(width: 3),
              Text(
                place.distance,
                style: Ui.label.copyWith(fontWeight: FontWeight.w500),
              ),
              const SizedBox(width: 10),
              const Icon(Icons.star_rounded, size: 17, color: Ui.ruby),
              const SizedBox(width: 2),
              Text(place.rating, style: Ui.label.copyWith(fontSize: 12)),
            ],
          ),
        ),
      ],
    );
  }
}

class _MapCardButton extends StatelessWidget {
  const _MapCardButton({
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
    final radius = BorderRadius.circular(22);
    final colour = filled ? Ui.white : Ui.primary;

    return Semantics(
      button: true,
      child: Material(
        color: filled ? Ui.primary : Ui.pink,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: filled ? Ui.shine : Ui.soft,
          highlightColor: Ui.clear,
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 17, color: colour),
                  const SizedBox(width: 4),
                  Text(
                    label,
                    maxLines: 1,
                    style: Ui.button.copyWith(color: colour, fontSize: 12.5),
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

/// Natural game-map shades, used only by the map drawing.
abstract final class _MapInk {
  static const street = Color(0xFFEDE8EA);
  static const block = Color(0xFFCFCBD1);
  static const yard = Color(0xFFC3BFC8);
  static const roofs = [
    Color(0xFFB2B4C9),
    Color(0xFFBEBDCB),
    Color(0xFFA7ABC4),
    Color(0xFFD9D4D8),
  ];
  static const stand = Color(0xFFA7ABC4);
  static const roofShade = Color(0x40585470);
  static const road = Color(0xFFFFF9EF);
  static const roadEdge = Color(0xFFB9B1B4);
  static const lane = Color(0xFFDDCFC0);
  static const park = Color(0xFF85BE8E);
  static const parkDark = Color(0xFF6FAE7D);
  static const parkLight = Color(0xFF9CCDA0);
  static const trail = Color(0xFFE9DDB9);
  static const water = Color(0xFF7FC9DE);
  static const waterDeep = Color(0xFF69BBD4);
  static const waterLight = Color(0xFFA5DCEA);
  static const sand = Color(0xFFF5E1AE);
  static const quay = Color(0xFFE2DBD6);
}

class _District {
  const _District(this.outline, this.angle, this.cell, this.seed);

  final List<Offset> outline;
  final double angle;
  final Size cell;
  final int seed;
}

/// Small deterministic generator, identical on mobile and web.
class _Dice {
  _Dice(this._state);

  int _state;

  double next() {
    _state = (_state * 16807) % 2147483647;
    return _state / 2147483647;
  }

  double range(double low, double high) => low + (high - low) * next();
}

/// Fictional demo city, recorded once and replayed by [_CityPainter].
abstract final class _DemoCity {
  static const bounds = Rect.fromLTRB(60, 60, 840, 1100);

  static final ui.Picture picture = _record();

  static const _junction = Offset(455, 430);
  static const _split = Offset(536, 468);

  static const _highwayA = [
    Offset(650, 40),
    Offset(596, 180),
    Offset(530, 310),
    _junction,
    Offset(384, 540),
    Offset(290, 626),
    Offset(170, 676),
    Offset(40, 700),
  ];
  static const _highwayB = [
    Offset(40, 205),
    Offset(200, 290),
    Offset(330, 364),
    _junction,
    _split,
    Offset(640, 508),
    Offset(740, 540),
    Offset(860, 570),
  ];
  static const _highwayC = [
    _split,
    Offset(516, 530),
    Offset(502, 600),
    Offset(470, 676),
    Offset(474, 750),
    Offset(512, 830),
    Offset(530, 920),
    Offset(500, 1010),
    Offset(470, 1120),
  ];
  static const _ring = [
    Offset(290, 626),
    Offset(352, 666),
    Offset(420, 668),
    Offset(470, 676),
    Offset(548, 652),
    Offset(604, 612),
  ];
  static const _coast = [
    Offset(684, 40),
    Offset(672, 160),
    Offset(650, 280),
    Offset(640, 400),
    Offset(634, 510),
    Offset(622, 600),
    Offset(596, 664),
  ];
  static const _bay = [
    Offset(596, 664),
    Offset(550, 684),
    Offset(500, 704),
    Offset(450, 722),
    Offset(432, 770),
    Offset(452, 826),
    Offset(436, 886),
    Offset(462, 950),
    Offset(530, 1010),
    Offset(580, 1120),
  ];
  static const _river = [
    Offset(40, 812),
    Offset(150, 770),
    Offset(250, 752),
    Offset(330, 762),
    Offset(400, 728),
    Offset(470, 738),
  ];
  static const _canal = [
    Offset(610, 40),
    Offset(560, 175),
    Offset(494, 302),
    Offset(424, 398),
    Offset(374, 436),
  ];
  static const _parkEdge = [
    Offset(40, 225),
    Offset(200, 308),
    Offset(330, 382),
    Offset(436, 436),
    Offset(370, 530),
    Offset(280, 610),
    Offset(165, 658),
    Offset(40, 682),
  ];

  static const _districts = [
    _District(
      [
        Offset(40, 40),
        Offset(650, 40),
        Offset(596, 180),
        Offset(530, 310),
        _junction,
        Offset(330, 364),
        Offset(200, 290),
        Offset(40, 205),
      ],
      .48,
      Size(31, 21),
      11,
    ),
    _District(
      [
        Offset(650, 40),
        Offset(700, 40),
        Offset(680, 280),
        Offset(660, 520),
        _split,
        _junction,
        Offset(530, 310),
        Offset(596, 180),
      ],
      -.2,
      Size(22, 30),
      29,
    ),
    _District(
      [
        _junction,
        _split,
        Offset(660, 512),
        Offset(650, 640),
        Offset(590, 690),
        Offset(478, 730),
        Offset(470, 676),
        Offset(420, 668),
        Offset(352, 666),
        Offset(290, 626),
        Offset(384, 540),
      ],
      -.38,
      Size(29, 20),
      47,
    ),
    _District(
      [
        Offset(40, 700),
        Offset(170, 676),
        Offset(290, 626),
        Offset(352, 666),
        Offset(470, 676),
        Offset(480, 750),
        Offset(330, 775),
        Offset(40, 815),
      ],
      .3,
      Size(25, 18),
      71,
    ),
    _District(
      [
        Offset(40, 800),
        Offset(250, 750),
        Offset(400, 726),
        Offset(460, 760),
        Offset(480, 960),
        Offset(600, 1120),
        Offset(40, 1120),
      ],
      .1,
      Size(20, 27),
      97,
    ),
  ];

  static const _islands = [
    [
      Offset(520, 742),
      Offset(566, 730),
      Offset(590, 756),
      Offset(572, 786),
      Offset(530, 780),
    ],
    [
      Offset(600, 806),
      Offset(660, 790),
      Offset(726, 824),
      Offset(716, 880),
      Offset(650, 900),
      Offset(598, 866),
    ],
    [
      Offset(570, 940),
      Offset(630, 930),
      Offset(670, 970),
      Offset(640, 1020),
      Offset(582, 1000),
    ],
  ];

  /// Smooth curve through [points].
  static Path _curve(List<Offset> points, {bool closed = false}) {
    final count = points.length;
    Offset at(int index) => closed
        ? points[(index + count) % count]
        : points[index.clamp(0, count - 1)];

    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (int i = 0; i < (closed ? count : count - 1); i++) {
      final c1 = at(i) + (at(i + 1) - at(i - 1)) / 6;
      final c2 = at(i + 1) - (at(i + 2) - at(i)) / 6;
      final end = at(i + 1);
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy);
    }
    if (closed) path.close();
    return path;
  }

  static Paint _fill(Color color) => Paint()..color = color;

  static Paint _line(
    Color color,
    double width, [
    StrokeCap cap = StrokeCap.round,
  ]) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = cap
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  static ui.Picture _record() {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder, bounds)
      ..clipRect(bounds)
      ..drawRect(bounds, _fill(_MapInk.street));

    for (final district in _districts) {
      _drawDistrict(canvas, district);
    }
    for (final highway in const [_highwayA, _highwayB]) {
      canvas.drawPath(_curve(highway), _line(_MapInk.park, 31));
    }
    _drawAirport(canvas);
    _drawPark(canvas);
    _drawWater(canvas);
    _drawStadium(canvas, const Offset(398, 698));
    _drawRoads(canvas);
    return recorder.endRecording();
  }

  static void _drawDistrict(Canvas canvas, _District district) {
    final outline = Path()..addPolygon(district.outline, true);
    final box = outline.getBounds();
    final reach = box.longestSide * .75;
    final dice = _Dice(district.seed);
    final cosA = math.cos(district.angle);
    final sinA = math.sin(district.angle);

    // Rotates the grid and bends it gently, so streets are never ruler-straight.
    Offset place(double u, double v) {
      final bentU = u + 7 * math.sin(v / 62 + district.seed);
      final bentV = v + 6 * math.sin(u / 74 + district.seed * 2);
      return box.center +
          Offset(bentU * cosA - bentV * sinA, bentU * sinA + bentV * cosA);
    }

    List<double> cuts(double step) {
      final values = <double>[-reach];
      while (values.last < reach) {
        values.add(values.last + step * dice.range(.72, 1.35));
      }
      return values;
    }

    final columns = cuts(district.cell.width);
    final rows = cuts(district.cell.height);
    final blocks = Path();
    final yards = Path();
    final greens = Path();
    final trees = Path();
    final shade = Path();
    final roofs = [for (final _ in _MapInk.roofs) Path()];

    for (int c = 0; c < columns.length - 1; c++) {
      for (int r = 0; r < rows.length - 1; r++) {
        final left = columns[c] + (c % 4 == 0 ? 2.5 : 1.2);
        final right = columns[c + 1] - (c % 4 == 3 ? 2.5 : 1.2);
        final top = rows[r] + (r % 5 == 0 ? 2.5 : 1.2);
        final low = rows[r + 1] - (r % 5 == 4 ? 2.5 : 1.2);
        final centre = place((left + right) / 2, (top + low) / 2);
        if (!box.inflate(16).contains(centre)) continue;

        List<Offset> quad(double x0, double y0, double x1, double y1) => [
          place(x0, y0),
          place(x1, y0),
          place(x1, y1),
          place(x0, y1),
        ];

        final kind = dice.next();
        if (kind < .05) {
          greens.addPolygon(quad(left, top, right, low), true);
          for (int i = 0; i < 6; i++) {
            trees.addOval(
              Rect.fromCircle(
                center: place(
                  dice.range(left + 2, right - 2),
                  dice.range(top + 2, low - 2),
                ),
                radius: dice.range(1, 1.9),
              ),
            );
          }
          continue;
        }

        blocks.addPolygon(quad(left, top, right, low), true);
        if (kind < .1) {
          // Car park with bay markings.
          yards.addPolygon(quad(left + 2, top + 2, right - 2, low - 2), true);
          for (double x = left + 4; x < right - 4; x += 3.2) {
            roofs.last.addPolygon(quad(x, top + 4, x + .8, low - 4), true);
          }
          continue;
        }

        final across = math.max(1, ((right - left) / 8.5).round());
        final down = math.max(1, ((low - top) / 9).round());
        final lotW = (right - left - 1.6) / across;
        final lotH = (low - top - 1.6) / down;
        for (int i = 0; i < across; i++) {
          for (int j = 0; j < down; j++) {
            if (dice.next() < .1) continue;
            final x0 = left + .8 + i * lotW + dice.range(.3, 1.3);
            final y0 = top + .8 + j * lotH + dice.range(.3, 1.4);
            final x1 = left + .8 + (i + 1) * lotW - dice.range(.3, 1.3);
            final y1 = top + .8 + (j + 1) * lotH - dice.range(.3, 1.4);
            final shape = dice.next() < .32
                ? [
                    place(x0, y0),
                    place(x1, y0),
                    place(x1, y0 + (y1 - y0) * .5),
                    place(x0 + (x1 - x0) * .55, y0 + (y1 - y0) * .5),
                    place(x0 + (x1 - x0) * .55, y1),
                    place(x0, y1),
                  ]
                : quad(x0, y0, x1, y1);
            shade.addPolygon([
              for (final p in shape) p + const Offset(.7, .9),
            ], true);
            roofs[(dice.next() * roofs.length).floor()].addPolygon(shape, true);
          }
        }
      }
    }

    canvas
      ..save()
      ..clipPath(outline)
      ..drawPath(blocks, _fill(_MapInk.block))
      ..drawPath(yards, _fill(_MapInk.yard))
      ..drawPath(greens, _fill(_MapInk.park))
      ..drawPath(trees, _fill(_MapInk.parkDark))
      ..drawPath(shade, _fill(_MapInk.roofShade));
    for (int i = 0; i < roofs.length; i++) {
      canvas.drawPath(roofs[i], _fill(_MapInk.roofs[i]));
    }
    canvas.restore();
  }

  static void _drawPark(Canvas canvas) {
    final park = _curve(_parkEdge, closed: true);
    final dice = _Dice(5);

    canvas
      ..drawPath(park, _line(_MapInk.park, 12))
      ..save()
      ..clipPath(park)
      ..drawPath(park, _fill(_MapInk.park));

    // Soft hills, then scattered trees.
    for (int i = 0; i < 46; i++) {
      final centre = Offset(dice.range(50, 430), dice.range(240, 670));
      final hill = _curve([
        for (int k = 0; k < 7; k++)
          centre + Offset.fromDirection(k * math.pi * 2 / 7, dice.range(9, 27)),
      ], closed: true);
      canvas
        ..drawPath(
          hill.shift(const Offset(2, 3)),
          _fill(_MapInk.parkDark.withValues(alpha: .4)),
        )
        ..drawPath(hill, _fill(_MapInk.parkLight.withValues(alpha: .45)));
    }
    final trees = Path();
    for (int i = 0; i < 520; i++) {
      trees.addOval(
        Rect.fromCircle(
          center: Offset(dice.range(50, 435), dice.range(230, 680)),
          radius: dice.range(1, 2.5),
        ),
      );
    }
    canvas.drawPath(trees, _fill(_MapInk.parkDark.withValues(alpha: .75)));

    final lakes = [
      _curve(const [
        Offset(318, 424),
        Offset(352, 414),
        Offset(376, 438),
        Offset(360, 462),
        Offset(334, 456),
        Offset(312, 446),
      ], closed: true),
      _curve(const [
        Offset(300, 516),
        Offset(330, 502),
        Offset(346, 524),
        Offset(322, 550),
        Offset(290, 546),
      ], closed: true),
      _curve(const [
        Offset(150, 350),
        Offset(210, 340),
        Offset(250, 380),
        Offset(210, 420),
        Offset(160, 400),
      ], closed: true),
      _curve(const [
        Offset(120, 520),
        Offset(180, 500),
        Offset(226, 540),
        Offset(170, 590),
        Offset(110, 570),
      ], closed: true),
    ];
    for (final lake in lakes) {
      canvas
        ..drawPath(lake, _line(_MapInk.trail, 3))
        ..drawPath(lake, _fill(_MapInk.water))
        ..drawPath(lake, _line(_MapInk.waterLight, .8));
    }

    final trails = [
      _curve(const [
        Offset(40, 300),
        Offset(140, 325),
        Offset(262, 372),
        Offset(300, 440),
        Offset(290, 495),
        Offset(240, 560),
        Offset(130, 610),
        Offset(40, 630),
      ]),
      _curve(const [
        Offset(262, 372),
        Offset(330, 394),
        Offset(396, 440),
        Offset(372, 490),
        Offset(352, 548),
        Offset(276, 588),
        Offset(240, 560),
      ]),
      _curve(const [Offset(300, 440), Offset(336, 480), Offset(372, 490)]),
      _curve(const [
        Offset(40, 450),
        Offset(120, 460),
        Offset(210, 450),
        Offset(300, 440),
      ]),
      _curve(const [
        Offset(140, 325),
        Offset(120, 460),
        Offset(100, 540),
        Offset(130, 610),
      ]),
    ];
    for (final trail in trails) {
      canvas
        ..drawPath(trail, _line(_MapInk.parkDark, 3.6))
        ..drawPath(trail, _line(_MapInk.trail, 2.3));
    }
    canvas
      ..drawCircle(const Offset(300, 440), 6, _fill(_MapInk.trail))
      ..drawCircle(const Offset(300, 440), 3, _fill(_MapInk.parkDark))
      ..restore();
  }

  static void _drawWater(Canvas canvas) {
    final shore = _curve([..._coast, ..._bay.skip(1)]);
    final sea = Path.from(shore)
      ..lineTo(860, 1120)
      ..lineTo(860, 40)
      ..close();
    final river = _curve(_river);
    final canal = _curve(_canal);

    canvas
      ..drawPath(canal, _line(_MapInk.parkLight, 15, StrokeCap.butt))
      ..drawPath(canal, _line(_MapInk.quay, 10, StrokeCap.butt))
      ..drawPath(canal, _line(_MapInk.water, 7.5))
      ..drawPath(river, _line(_MapInk.parkLight, 27))
      ..drawPath(river, _line(_MapInk.quay, 20))
      ..drawPath(shore, _line(_MapInk.quay, 6))
      ..drawPath(
        _curve(_coast).shift(const Offset(-9, 0)),
        _line(_MapInk.park, 13, StrokeCap.butt),
      )
      ..drawPath(_curve(_coast), _line(_MapInk.sand, 17))
      ..drawPath(sea, _fill(_MapInk.water))
      ..drawPath(river, _line(_MapInk.water, 17))
      ..drawPath(
        _curve(_coast).shift(const Offset(5, 0)),
        _line(_MapInk.waterLight, 5),
      );

    // Deeper water, then gentle ripples.
    canvas
      ..save()
      ..clipPath(sea)
      ..drawPath(
        _curve(const [
          Offset(700, 40),
          Offset(692, 260),
          Offset(676, 480),
          Offset(668, 640),
          Offset(610, 710),
          Offset(596, 780),
          Offset(740, 790),
          Offset(760, 910),
          Offset(700, 1000),
          Offset(690, 1120),
          Offset(880, 1120),
          Offset(880, 40),
        ], closed: true),
        _fill(_MapInk.waterDeep.withValues(alpha: .6)),
      );
    final dice = _Dice(17);
    final ripples = Path();
    for (int i = 0; i < 130; i++) {
      final x = dice.range(440, 830);
      final y = dice.range(80, 1090);
      ripples
        ..moveTo(x, y)
        ..quadraticBezierTo(x + 3, y - 1.8, x + 6, y)
        ..quadraticBezierTo(x + 9, y + 1.8, x + 12, y);
    }
    canvas
      ..drawPath(ripples, _line(_MapInk.waterLight.withValues(alpha: .7), .8))
      ..restore();

    for (int i = 0; i < _islands.length; i++) {
      final island = _curve(_islands[i], closed: true);
      canvas
        ..drawPath(island, _line(_MapInk.waterLight, 7))
        ..drawPath(island, _line(_MapInk.quay, 3.5))
        ..save()
        ..clipPath(island)
        ..drawPath(island, _fill(_MapInk.street));
      _drawDistrict(
        canvas,
        _District(_islands[i], .35 * i - .2, const Size(19, 15), 131 + i),
      );
      canvas.restore();
    }
    final garden = _curve(const [
      Offset(466, 846),
      Offset(490, 838),
      Offset(498, 868),
      Offset(484, 896),
      Offset(464, 880),
    ], closed: true);
    canvas
      ..drawPath(garden, _line(_MapInk.sand, 4))
      ..drawPath(garden, _fill(_MapInk.park));

    // Marina piers with moored boats.
    final piers = Path();
    final boats = Path();
    void marina(Offset from, Offset to, double length) {
      final along = to - from;
      final step = along / along.distance;
      final out = Offset(-step.dy, step.dx) * length;
      for (double d = 0; d < along.distance; d += 9) {
        final base = from + step * d;
        piers
          ..moveTo(base.dx, base.dy)
          ..lineTo(base.dx + out.dx, base.dy + out.dy);
        for (final part in const [.45, .75]) {
          final berth = base + out * part + step * 3.4;
          boats.addOval(Rect.fromCenter(center: berth, width: 3.4, height: 2));
        }
      }
    }

    marina(const Offset(588, 672), const Offset(556, 685), -15);
    marina(const Offset(444, 800), const Offset(446, 760), 15);
    marina(const Offset(622, 802), const Offset(652, 793), -14);
    marina(const Offset(600, 862), const Offset(600, 816), -14);
    canvas
      ..drawPath(piers, _line(_MapInk.quay, 1.6))
      ..drawPath(boats, _fill(Ui.white));

    _dashes(
      canvas,
      _curve(const [
        Offset(584, 700),
        Offset(612, 740),
        Offset(690, 760),
        Offset(780, 820),
        Offset(860, 850),
      ]),
      Ui.white.withValues(alpha: .85),
    );
  }

  static void _dashes(Canvas canvas, Path path, Color color) {
    final dashes = Path();
    for (final metric in path.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 8) {
        dashes.addPath(metric.extractPath(d, d + 4), Offset.zero);
      }
    }
    canvas.drawPath(dashes, _line(color, 1));
  }

  static void _drawAirport(Canvas canvas) {
    canvas
      ..save()
      ..translate(200, 940)
      ..rotate(.28)
      ..drawRRect(
        RRect.fromRectXY(const Rect.fromLTRB(-150, -58, 130, 66), 12, 12),
        _fill(_MapInk.parkLight),
      )
      ..drawRRect(
        RRect.fromRectXY(const Rect.fromLTRB(-60, -22, 60, 24), 6, 6),
        _fill(_MapInk.block),
      );
    for (final y in const [-40.0, 46.0]) {
      canvas
        ..drawLine(Offset(-136, y), Offset(116, y), _line(_MapInk.yard, 15))
        ..drawLine(Offset(-136, y), Offset(116, y), _line(_MapInk.street, 12));
      _dashes(
        canvas,
        Path()
          ..moveTo(-130, y)
          ..lineTo(110, y),
        _MapInk.roadEdge,
      );
    }
    for (final x in const [-90.0, 84.0]) {
      canvas.drawLine(Offset(x, -40), Offset(x, 46), _line(_MapInk.street, 6));
    }
    canvas.drawRRect(
      RRect.fromRectXY(const Rect.fromLTRB(-44, -6, 44, 8), 5, 5),
      _fill(_MapInk.roofs[2]),
    );
    for (double x = -36; x <= 36; x += 18) {
      canvas.drawLine(
        Offset(x, -15),
        Offset(x, 17),
        _line(_MapInk.roofs[0], 4),
      );
    }
    canvas.restore();
  }

  static void _drawStadium(Canvas canvas, Offset centre) {
    canvas
      ..save()
      ..translate(centre.dx, centre.dy)
      ..rotate(-.2);
    for (final (size, color) in const [
      (Size(46, 34), _MapInk.street),
      (Size(40, 29), _MapInk.stand),
      (Size(31, 21), _MapInk.street),
      (Size(26, 16), _MapInk.park),
    ]) {
      canvas.drawRRect(
        RRect.fromRectXY(
          Rect.fromCenter(
            center: Offset.zero,
            width: size.width,
            height: size.height,
          ),
          size.height / 2,
          size.height / 2,
        ),
        _fill(color),
      );
    }
    canvas
      ..drawLine(const Offset(0, -8), const Offset(0, 8), _line(Ui.white, .8))
      ..drawCircle(Offset.zero, 3, _line(Ui.white, .8))
      ..restore();
  }

  static void _drawRoads(Canvas canvas) {
    final avenues = [
      _curve(_ring),
      _curve(const [
        Offset(120, 40),
        Offset(230, 130),
        Offset(360, 190),
        Offset(480, 268),
        Offset(534, 302),
      ]),
      _curve(const [
        Offset(470, 40),
        Offset(400, 160),
        Offset(352, 270),
        Offset(330, 364),
      ]),
      _curve(const [
        Offset(560, 262),
        Offset(600, 300),
        Offset(612, 390),
        Offset(604, 496),
        Offset(596, 560),
        Offset(604, 612),
      ]),
      _curve(const [Offset(528, 312), Offset(570, 350), Offset(612, 372)]),
      _curve(const [
        Offset(384, 540),
        Offset(440, 574),
        Offset(502, 600),
        Offset(556, 600),
        Offset(600, 584),
      ]),
      _curve(const [
        Offset(440, 574),
        Offset(424, 620),
        Offset(420, 668),
        Offset(424, 732),
        Offset(400, 800),
        Offset(410, 890),
        Offset(400, 990),
        Offset(420, 1120),
      ]),
      _curve(const [
        Offset(290, 626),
        Offset(310, 700),
        Offset(300, 780),
        Offset(330, 860),
        Offset(410, 890),
      ]),
      _curve(const [
        Offset(40, 860),
        Offset(170, 820),
        Offset(300, 806),
        Offset(400, 800),
      ]),
      _curve(const [
        Offset(512, 830),
        Offset(556, 806),
        Offset(612, 830),
        Offset(668, 846),
      ]),
      _curve(const [Offset(556, 806), Offset(552, 756)]),
    ];
    for (final (color, width) in const [
      (_MapInk.roadEdge, 6.4),
      (_MapInk.road, 4.8),
    ]) {
      for (final avenue in avenues) {
        canvas.drawPath(avenue, _line(color, width));
      }
    }

    // Grass inside the junctions, then ramps under the main carriageways.
    canvas
      ..drawCircle(_junction, 34, _fill(_MapInk.park))
      ..drawCircle(_split, 20, _fill(_MapInk.park));
    final ramps = [
      ..._cloverleaf(
        _junction,
        const Offset(-.55, .835),
        const Offset(.905, .425),
        17,
      ),
      _curve(const [
        Offset(494, 449),
        Offset(516, 468),
        Offset(521, 492),
        Offset(517, 524),
      ]),
      _curve(const [
        Offset(580, 484),
        Offset(550, 484),
        Offset(530, 500),
        Offset(516, 530),
      ]),
      _curve(const [
        Offset(330, 592),
        Offset(322, 620),
        Offset(334, 646),
        Offset(364, 668),
      ]),
      _curve(const [
        Offset(226, 655),
        Offset(270, 645),
        Offset(310, 648),
        Offset(352, 666),
      ]),
      _curve(const [
        Offset(486, 640),
        Offset(492, 660),
        Offset(510, 666),
        Offset(530, 660),
      ]),
      _curve(const [
        Offset(484, 646),
        Offset(466, 660),
        Offset(448, 668),
        Offset(424, 668),
      ]),
    ];
    for (final (color, width) in const [
      (_MapInk.roadEdge, 4.6),
      (_MapInk.road, 3.2),
    ]) {
      for (final ramp in ramps) {
        canvas.drawPath(ramp, _line(color, width));
      }
    }
    // Repaints the avenue surface, so ramps merge into it without end caps.
    for (final avenue in avenues) {
      canvas.drawPath(avenue, _line(_MapInk.road, 4.8));
    }

    for (final points in const [_highwayC, _highwayB, _highwayA]) {
      final path = _curve(points);
      canvas
        ..drawPath(
          path.shift(const Offset(1.5, 2.5)),
          _line(_MapInk.roofShade, 13),
        )
        ..drawPath(path, _line(_MapInk.roadEdge, 13))
        ..drawPath(path, _line(_MapInk.road, 11.4))
        ..drawPath(path, _line(_MapInk.lane, 6.2))
        ..drawPath(path, _line(_MapInk.road, 5))
        ..drawPath(path, _line(_MapInk.roadEdge, 1));
    }

    for (final centre in const [Offset(502, 600), Offset(410, 890)]) {
      canvas
        ..drawCircle(centre, 9, _fill(_MapInk.roadEdge))
        ..drawCircle(centre, 8.2, _fill(_MapInk.road))
        ..drawCircle(centre, 3.8, _fill(_MapInk.park));
    }
  }

  static List<Path> _cloverleaf(Offset c, Offset a, Offset b, double r) {
    final paths = <Path>[];
    for (final (p, q) in [(a, b), (b, -a), (-a, -b), (-b, a)]) {
      final start = c + p * (r * .3);
      final c1 = c + p * (r * 1.9) + q * (r * .3);
      final c2 = c + q * (r * 1.9) + p * (r * .3);
      final end = c + q * (r * .3);
      paths.add(
        Path()
          ..moveTo(start.dx, start.dy)
          ..cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, end.dx, end.dy),
      );
      final from = c + p * (r * 3.1);
      final bend = c + (p + q) * (r * .95);
      final to = c + q * (r * 3.1);
      paths.add(
        Path()
          ..moveTo(from.dx, from.dy)
          ..quadraticBezierTo(bend.dx, bend.dy, to.dx, to.dy),
      );
    }
    return paths;
  }
}

class _CityPainter extends CustomPainter {
  const _CityPainter(this.scale);

  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(scale)
      ..translate(-_DemoCity.bounds.left, -_DemoCity.bounds.top)
      ..drawPicture(_DemoCity.picture)
      ..restore();
  }

  @override
  bool shouldRepaint(covariant _CityPainter oldDelegate) {
    return oldDelegate.scale != scale;
  }
}

class _CityLabelPainter extends CustomPainter {
  const _CityLabelPainter({required this.scale, required this.fontFamily});

  final double scale;
  final String? fontFamily;

  static const _labels = <(String, Offset, double)>[
    ('محله شمالی', Offset(400, 318), 16),
    ('پارک مرکزی', Offset(346, 484), 16),
    ('شهرک ساحلی', Offset(556, 346), 15),
    ('مرکز شهر', Offset(545, 628), 16),
    ('محله قدیم', Offset(352, 790), 15),
    ('خلیج', Offset(618, 742), 15),
    ('بندر', Offset(660, 846), 14),
  ];

  static const _icons = <(IconData, Offset)>[
    (Icons.local_cafe_outlined, Offset(420, 262)),
    (Icons.restaurant_outlined, Offset(476, 336)),
    (Icons.local_florist_outlined, Offset(372, 340)),
    (Icons.movie_outlined, Offset(318, 296)),
    (Icons.local_cafe_outlined, Offset(596, 440)),
    (Icons.attractions_outlined, Offset(628, 392)),
    (Icons.restaurant_outlined, Offset(556, 300)),
    (Icons.park_outlined, Offset(392, 470)),
    (Icons.park_outlined, Offset(312, 566)),
    (Icons.shopping_bag_outlined, Offset(498, 548)),
    (Icons.local_cafe_outlined, Offset(576, 578)),
    (Icons.local_florist_outlined, Offset(470, 622)),
    (Icons.hotel_outlined, Offset(594, 614)),
    (Icons.restaurant_outlined, Offset(424, 648)),
    (Icons.stadium_outlined, Offset(398, 698)),
    (Icons.local_cafe_outlined, Offset(340, 706)),
    (Icons.movie_outlined, Offset(328, 662)),
    (Icons.directions_boat_outlined, Offset(566, 706)),
    (Icons.restaurant_outlined, Offset(550, 754)),
    (Icons.shopping_bag_outlined, Offset(388, 770)),
    (Icons.local_florist_outlined, Offset(300, 828)),
    (Icons.attractions_outlined, Offset(482, 866)),
    (Icons.local_cafe_outlined, Offset(380, 852)),
    (Icons.flight_outlined, Offset(200, 940)),
    (Icons.restaurant_outlined, Offset(436, 930)),
    (Icons.hotel_outlined, Offset(350, 930)),
    (Icons.directions_boat_outlined, Offset(684, 812)),
    (Icons.movie_outlined, Offset(250, 180)),
    (Icons.restaurant_outlined, Offset(520, 130)),
    (Icons.park_outlined, Offset(190, 460)),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    Offset at(Offset spot) => (spot - _DemoCity.bounds.topLeft) * scale;

    for (final (icon, spot) in _icons) {
      final box = RRect.fromRectXY(
        Rect.fromCircle(center: at(spot), radius: 8),
        5,
        5,
      );
      canvas
        ..drawRRect(
          box.shift(const Offset(0, 1.2)),
          Paint()..color = _MapInk.roofShade,
        )
        ..drawRRect(box, Paint()..color = Ui.white);
      _text(
        canvas,
        String.fromCharCode(icon.codePoint),
        at(spot),
        TextStyle(
          fontFamily: icon.fontFamily,
          package: icon.fontPackage,
          fontSize: 11,
          height: 1,
          color: Ui.ruby,
        ),
      );
    }

    for (final (label, spot, fontSize) in _labels) {
      final style = TextStyle(
        fontFamily: fontFamily,
        fontSize: fontSize,
        fontWeight: FontWeight.w800,
        height: 1.4,
      );
      _text(
        canvas,
        label,
        at(spot),
        style.copyWith(
          foreground: Paint()
            ..style = PaintingStyle.stroke
            ..strokeJoin = StrokeJoin.round
            ..strokeWidth = 3.4
            ..color = Ui.ink.withValues(alpha: .72),
        ),
      );
      _text(canvas, label, at(spot), style.copyWith(color: Ui.blush));
    }
  }

  void _text(Canvas canvas, String text, Offset centre, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    painter.paint(
      canvas,
      centre - Offset(painter.width / 2, painter.height / 2),
    );
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant _CityLabelPainter oldDelegate) {
    return oldDelegate.scale != scale || oldDelegate.fontFamily != fontFamily;
  }
}
