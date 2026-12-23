import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

const _categories = <(String, IconData)>[
  ('همه', Icons.grid_view_rounded),
  ('کافه', Icons.local_cafe_outlined),
  ('رستوران', Icons.restaurant_outlined),
  ('سینما', Icons.movie_outlined),
  ('پارک', Icons.park_outlined),
  ('تفریح', Icons.attractions_outlined),
  ('گل‌فروشی', Icons.local_florist_outlined),
];

const _places = <_Place>[
  _Place(
    name: 'کافه بهار',
    category: 'کافه',
    neighbourhood: 'سعادت‌آباد',
    rating: '۴٫۸',
    price: 'حدود ۳۲۰ هزار تومان',
    distance: '۱٫۲ کیلومتر',
    image: 'assets/images/place_cafe.webp',
    icon: Icons.local_cafe_outlined,
    mapPosition: Offset(.13, .08),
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
    mapPosition: Offset(-.23, -.20),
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
    mapPosition: Offset(.26, -.31),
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
    mapPosition: Offset(-.26, .31),
  ),
];

const _directionsNotice = 'مسیریابی در قدم بعدی وصل می‌شود';

class _PlacesPageState extends State<PlacesPage> {
  int _selectedCategory = 0;

  final Set<String> _saved = <String>{};
  final List<_PlacesLayer> _layers = <_PlacesLayer>[];

  void _showNotice(String message) {
    if (!mounted) return;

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

  void _pushLayer(_PlacesLayer layer) {
    FocusManager.instance.primaryFocus?.unfocus();

    final route = ModalRoute.of(context);

    if (route != null) {
      final entry = LocalHistoryEntry(
        impliesAppBarDismissal: false,
        onRemove: () {
          if (!mounted) return;

          setState(() {
            _layers.remove(layer);
          });
        },
      );

      layer.historyEntry = entry;
      route.addLocalHistoryEntry(entry);
    }

    setState(() {
      _layers.add(layer);
    });
  }

  void _closeLayer() {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_layers.isEmpty) return;

    final layer = _layers.last;
    final entry = layer.historyEntry;

    if (entry != null) {
      entry.remove();
    } else {
      setState(() {
        _layers.removeLast();
      });
    }
  }

  void _openPlace(_Place place) {
    if (_layers.length >= 2 &&
        _layers.last.isMap &&
        !_layers[_layers.length - 2].isMap &&
        _layers[_layers.length - 2].place == place) {
      _closeLayer();
      return;
    }

    _pushLayer(_PlacesLayer.detail(place));
  }

  void _openMap([_Place? place]) {
    _pushLayer(_PlacesLayer.map(place));
  }

  Widget _buildLayer(_PlacesLayer layer) {
    if (layer.isMap) {
      return _PlacesMapPage(
        initialPlace: layer.place,
        onBack: _closeLayer,
        onOpenPlace: _openPlace,
        onDirections: () => _showNotice(_directionsNotice),
      );
    }

    final place = layer.place!;

    return _PlaceDetailPage(
      place: place,
      saved: _saved.contains(place.name),
      onBack: _closeLayer,
      onFavourite: () => _toggleFavourite(place),
      onShare: () => _showNotice(
        'اشتراک‌گذاری در نسخه نمایشی هنوز فعال نیست',
      ),
      onMap: () => _openMap(place),
      onDirections: () => _showNotice(_directionsNotice),
    );
  }

  Widget _buildList() {
    final category = _categories[_selectedCategory].$1;

    final visiblePlaces = _selectedCategory == 0
        ? _places
        : _places.where((place) => place.category == category).toList();

    return Material(
      color: Ui.white,
      child: SafeArea(
        bottom: false,
        child: ListView(
          key: const PageStorageKey<String>('places-list'),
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
                  for (int index = 0; index < _categories.length; index++) ...[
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
              child: _MapButton(onTap: () => _openMap()),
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
                            saved: _saved.contains(visiblePlaces[index].name),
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
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: IndexedStack(
        index: _layers.length,
        sizing: StackFit.expand,
        children: [
          TickerMode(
            enabled: _layers.isEmpty,
            child: _buildList(),
          ),
          for (final layer in _layers)
            TickerMode(
              key: ObjectKey(layer),
              enabled: layer == _layers.last,
              child: _buildLayer(layer),
            ),
        ],
      ),
    );
  }
}

class _PlacesLayer {
  _PlacesLayer.detail(this.place) : isMap = false;

  _PlacesLayer.map(this.place) : isMap = true;

  final bool isMap;
  final _Place? place;

  LocalHistoryEntry? historyEntry;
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
    required this.mapPosition,
  });

  final String name;
  final String category;
  final String neighbourhood;
  final String rating;
  final String price;
  final String distance;
  final String image;
  final IconData icon;

  // Fictional coordinates in the locally drawn demonstration map.
  final Offset mapPosition;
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

// -----------------------------------------------------------------------------
// Places map
// -----------------------------------------------------------------------------

class _PlacesMapPage extends StatefulWidget {
  const _PlacesMapPage({
    required this.initialPlace,
    required this.onBack,
    required this.onOpenPlace,
    required this.onDirections,
  });

  final _Place? initialPlace;
  final VoidCallback onBack;
  final ValueChanged<_Place> onOpenPlace;
  final VoidCallback onDirections;

  @override
  State<_PlacesMapPage> createState() => _PlacesMapPageState();
}

class _PlacesMapPageState extends State<_PlacesMapPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  int _category = 0;
  String _query = '';

  late _Place? _selectedPlace;

  @override
  void initState() {
    super.initState();
    _selectedPlace = widget.initialPlace ?? _places.first;
    _searchFocus.addListener(_handleFocus);
  }

  @override
  void dispose() {
    _searchFocus.removeListener(_handleFocus);
    _searchFocus.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _handleFocus() {
    if (mounted) setState(() {});
  }

  String _normalise(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll('ي', 'ی')
        .replaceAll('ى', 'ی')
        .replaceAll('ك', 'ک')
        .replaceAll('آ', 'ا')
        .replaceAll(RegExp(r'[\s\u200C\u200D]+'), '');
  }

  List<_Place> get _visiblePlaces {
    final category = _categories[_category].$1;
    final query = _normalise(_query);

    return _places.where((place) {
      final matchesCategory =
          _category == 0 || place.category == category;

      final matchesSearch = query.isEmpty ||
          _normalise(place.name).contains(query) ||
          _normalise(place.neighbourhood).contains(query);

      return matchesCategory && matchesSearch;
    }).toList(growable: false);
  }

  void _syncSelection() {
    final visible = _visiblePlaces;

    if (visible.isEmpty) {
      _selectedPlace = null;
    } else if (!visible.contains(_selectedPlace)) {
      _selectedPlace = visible.first;
    }
  }

  void _selectCategory(int index) {
    _searchFocus.unfocus();

    if (_category == index) return;

    setState(() {
      _category = index;
      _syncSelection();
    });
  }

  void _changeSearch(String value) {
    setState(() {
      _query = value;
      _syncSelection();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _changeSearch('');
    _searchFocus.unfocus();
  }

  void _selectPlace(_Place place) {
    _searchFocus.unfocus();

    if (_selectedPlace == place) return;

    setState(() => _selectedPlace = place);
  }

  double _navigationClearance(BuildContext context) {
    final scaffold = context.findAncestorWidgetOfExactType<Scaffold>();

    if (scaffold != null &&
        scaffold.bottomNavigationBar != null &&
        !scaffold.extendBody) {
      return 12;
    }

    return 102 + MediaQuery.paddingOf(context).bottom;
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visiblePlaces;
    final selected = _selectedPlace;
    final media = MediaQuery.of(context);
    final keyboardOpen = media.viewInsets.bottom > 0;

    return Material(
      color: Ui.background,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final height = constraints.maxHeight;

          final safeTop = media.padding.top + 12;
          final compact = width < 380;
          final shortScreen = height < 620;

          final navigationClearance = keyboardOpen
              ? 10.0
              : math.min(
                  _navigationClearance(context),
                  height * .22,
                );

          final cardHeight = compact ? 132.0 : 138.0;

          final showCard = selected != null &&
              !keyboardOpen &&
              height - safeTop - navigationClearance > 330;

          final mapTop = safeTop + 56;
          final mapBottom = navigationClearance +
              (showCard ? cardHeight + 12 : 8);

          final availableHeight = math.max(
            1.0,
            height - mapTop - mapBottom,
          );

          final railHeight = math.min(
            shortScreen ? 310.0 : 350.0,
            availableHeight,
          );

          final railWidth = compact ? 48.0 : 52.0;
          final railTop = mapTop + (availableHeight - railHeight) / 2;

          final fieldLeft = railWidth + 20;
          final fieldRight = width - 12;
          final fieldWidth = math.max(1.0, fieldRight - fieldLeft);

          final field = Rect.fromLTWH(
            fieldLeft,
            mapTop,
            fieldWidth,
            availableHeight,
          );

          final geometry = _MapGeometry(
            field: field,
            selected: selected?.mapPosition ?? Offset.zero,
            singlePlace: visible.length == 1,
          );

          final compactPins = availableHeight < 255;

          return ClipRect(
            child: Stack(
              fit: StackFit.expand,
              children: [
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _searchFocus.unfocus,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: _GameMapPainter(
                        origin: geometry.origin,
                        mapScale: geometry.mapScale,
                        showLandmarks: visible.isNotEmpty,
                      ),
                    ),
                  ),
                ),
                if (visible.isNotEmpty && availableHeight > 90)
                  for (final place in visible)
                    if (place != selected)
                      _positionPin(
                        place: place,
                        geometry: geometry,
                        selected: false,
                        compact: compactPins,
                      ),
                if (selected != null && availableHeight > 90)
                  _positionPin(
                    place: selected,
                    geometry: geometry,
                    selected: true,
                    compact: compactPins,
                  ),
                if (visible.isEmpty && availableHeight > 80)
                  Positioned(
                    left: field.left + 8,
                    right: 15,
                    top: field.top,
                    height: field.height,
                    child: Center(
                      child: _MapEmptyMessage(
                        icon: _categories[_category].$2,
                        searching: _query.trim().isNotEmpty,
                        compact: availableHeight < 160,
                      ),
                    ),
                  ),
                if (railHeight >= 70)
                  Positioned(
                    left: 9,
                    top: railTop,
                    width: railWidth,
                    height: railHeight,
                    child: _MapCategoryRail(
                      selected: _category,
                      onChanged: _selectCategory,
                    ),
                  ),
                Positioned(
                  left: 12,
                  top: safeTop,
                  child: _MapBackButton(
                    onTap: widget.onBack,
                  ),
                ),
                Positioned(
                  right: 12,
                  top: safeTop,
                  width: math.min(
                    width - 78,
                    compact ? 232.0 : 252.0,
                  ),
                  child: _MapSearchField(
                    controller: _searchController,
                    focusNode: _searchFocus,
                    hasText: _query.isNotEmpty,
                    onChanged: _changeSearch,
                    onClear: _clearSearch,
                  ),
                ),
                if (showCard)
                  Positioned(
                    right: 10,
                    left: 10,
                    bottom: navigationClearance,
                    height: cardHeight,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, .055),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        );
                      },
                      child: _MapPlaceCard(
                        key: ValueKey(selected.name),
                        place: selected,
                        onOpen: () => widget.onOpenPlace(selected),
                        onDirections: widget.onDirections,
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _positionPin({
    required _Place place,
    required _MapGeometry geometry,
    required bool selected,
    required bool compact,
  }) {
    final point = geometry.positionFor(place.mapPosition);

    final width = selected
        ? (compact ? 94.0 : 112.0)
        : (compact ? 40.0 : 48.0);

    final height = selected
        ? (compact ? 66.0 : 84.0)
        : (compact ? 43.0 : 53.0);

    final field = geometry.field;

    final left = _clampDouble(
      point.dx - width / 2,
      field.left,
      field.right - width,
    );

    final top = _clampDouble(
      point.dy - height / 2,
      field.top + 1,
      field.bottom - height - 1,
    );

    return AnimatedPositioned(
      key: ValueKey('map-pin-${place.name}'),
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      left: left,
      top: top,
      width: width,
      height: height,
      child: _MapPlacePin(
        place: place,
        selected: selected,
        compact: compact,
        onTap: () => _selectPlace(place),
      ),
    );
  }
}

double _clampDouble(double value, double lower, double upper) {
  if (upper < lower) return lower;
  return value.clamp(lower, upper).toDouble();
}

class _MapGeometry {
  _MapGeometry({
    required this.field,
    required Offset selected,
    required bool singlePlace,
  }) {
    final horizontalSpan = math.max(1.0, field.width * .92);
    final verticalSpan = math.max(
      1.0,
      math.min(field.height * .95, 475.0),
    );

    span = Offset(horizontalSpan, verticalSpan);

    final shiftX = singlePlace
        ? selected.dx
        : _clampDouble(selected.dx * .55, -.12, .12);

    final shiftY = singlePlace
        ? selected.dy
        : _clampDouble(selected.dy * .58, -.15, .15);

    origin = field.center -
        Offset(
          shiftX * horizontalSpan,
          shiftY * verticalSpan,
        );

    mapScale = _clampDouble(field.width / 305, .78, 1.35);
  }

  final Rect field;

  late final Offset span;
  late final Offset origin;
  late final double mapScale;

  Offset positionFor(Offset position) {
    return origin +
        Offset(
          position.dx * span.dx,
          position.dy * span.dy,
        );
  }
}

class _MapBackButton extends StatelessWidget {
  const _MapBackButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'بازگشت',
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Ui.white,
          shape: BoxShape.circle,
          border: Border.all(color: Ui.stroke),
          boxShadow: Ui.shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            splashColor: Ui.soft,
            highlightColor: Ui.clear,
            child: const SizedBox.square(
              dimension: 44,
              child: Icon(
                Icons.arrow_forward_rounded,
                textDirection: TextDirection.ltr,
                color: Ui.ruby,
                size: 23,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MapSearchField extends StatelessWidget {
  const _MapSearchField({
    required this.controller,
    required this.focusNode,
    required this.hasText,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool hasText;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(23);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 46,
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: radius,
        border: Border.all(
          color: focusNode.hasFocus ? Ui.rose : Ui.stroke,
          width: focusNode.hasFocus ? 1.3 : 1,
        ),
        boxShadow: Ui.shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            const SizedBox(width: 12),
            const Icon(
              Icons.search_rounded,
              color: Ui.ruby,
              size: 23,
            ),
            const SizedBox(width: 7),
            Expanded(
              child: TextField(
                controller: controller,
                focusNode: focusNode,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                textAlignVertical: TextAlignVertical.center,
                textInputAction: TextInputAction.search,
                maxLines: 1,
                cursorColor: Ui.primary,
                style: Ui.body.copyWith(
                  fontSize: 13,
                  height: 1.5,
                ),
                onChanged: onChanged,
                onSubmitted: (_) => focusNode.unfocus(),
                decoration: InputDecoration(
                  isDense: true,
                  filled: false,
                  contentPadding: EdgeInsets.zero,
                  hintText: 'جست‌وجوی مکان یا محله',
                  hintStyle: Ui.note.copyWith(
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  disabledBorder: InputBorder.none,
                ),
              ),
            ),
            if (hasText)
              Semantics(
                button: true,
                label: 'پاک کردن جست‌وجو',
                child: InkResponse(
                  onTap: onClear,
                  radius: 18,
                  child: const SizedBox.square(
                    dimension: 36,
                    child: Icon(
                      Icons.close_rounded,
                      color: Ui.muted,
                      size: 18,
                    ),
                  ),
                ),
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}

class _MapCategoryRail extends StatelessWidget {
  const _MapCategoryRail({
    required this.selected,
    required this.onChanged,
  });

  final int selected;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(color: Ui.stroke),
        boxShadow: Ui.raised,
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 4,
          vertical: 5,
        ),
        child: Column(
          children: [
            for (int index = 0; index < _categories.length; index++)
              Expanded(
                child: _MapRailItem(
                  label: _categories[index].$1,
                  icon: _categories[index].$2,
                  selected: selected == index,
                  onTap: () => onChanged(index),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MapRailItem extends StatelessWidget {
  const _MapRailItem({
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
    return LayoutBuilder(
      builder: (context, constraints) {
        final diameter = math.max(
          1.0,
          math.min(
            constraints.maxWidth,
            constraints.maxHeight - 3,
          ),
        );

        return Semantics(
          button: true,
          selected: selected,
          label: label,
          child: Tooltip(
            message: label,
            preferBelow: false,
            child: Material(
              type: MaterialType.transparency,
              child: InkResponse(
                onTap: onTap,
                radius: diameter / 2,
                splashColor: Ui.soft,
                highlightColor: Ui.clear,
                child: Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    width: diameter,
                    height: diameter,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? Ui.primary : Ui.background,
                      border: Border.all(
                        color: selected ? Ui.primary : Ui.light,
                      ),
                      boxShadow: selected ? Ui.glow : null,
                    ),
                    child: Icon(
                      icon,
                      size: math.min(22.0, diameter * .57),
                      color: selected ? Ui.white : Ui.ruby,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MapPlacePin extends StatelessWidget {
  const _MapPlacePin({
    required this.place,
    required this.selected,
    required this.compact,
    required this.onTap,
  });

  final _Place place;
  final bool selected;
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final pinWidth = selected
        ? (compact ? 39.0 : 49.0)
        : (compact ? 31.0 : 37.0);

    final pinHeight = pinWidth * 1.18;

    return Semantics(
      button: true,
      selected: selected,
      label: '${place.name}، ${place.category}، ${place.distance}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (selected) ...[
              Flexible(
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
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      place.name,
                      maxLines: 1,
                      style: Ui.label.copyWith(
                        fontSize: compact ? 10.5 : 11.5,
                        height: 1.45,
                        color: Ui.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
            ],
            SizedBox(
              width: pinWidth,
              height: pinHeight,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  if (selected)
                    Positioned(
                      left: -9,
                      right: -9,
                      top: -9,
                      height: pinWidth + 18,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Ui.rose.withOpacity(.25),
                          border: Border.all(
                            color: Ui.white.withOpacity(.65),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  Positioned.fill(
                    child: CustomPaint(
                      painter: _PlacePinPainter(selected: selected),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    height: pinWidth,
                    child: Center(
                      child: Icon(
                        selected ? Icons.favorite_rounded : place.icon,
                        size: selected ? pinWidth * .49 : pinWidth * .54,
                        color: selected ? Ui.white : Ui.primary,
                      ),
                    ),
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

class _PlacePinPainter extends CustomPainter {
  const _PlacePinPainter({required this.selected});

  final bool selected;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    final path = Path()
      ..moveTo(width * .5, height - 1)
      ..cubicTo(
        width * .43,
        height * .88,
        1.5,
        width * .83,
        1.5,
        width * .49,
      )
      ..cubicTo(
        1.5,
        width * .22,
        width * .22,
        1.5,
        width * .5,
        1.5,
      )
      ..cubicTo(
        width * .78,
        1.5,
        width - 1.5,
        width * .22,
        width - 1.5,
        width * .49,
      )
      ..cubicTo(
        width - 1.5,
        width * .83,
        width * .57,
        height * .88,
        width * .5,
        height - 1,
      )
      ..close();

    canvas.drawShadow(
      path,
      Ui.primary.withOpacity(.38),
      selected ? 6 : 4,
      false,
    );

    final fill = Paint()
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    if (selected) {
      fill.shader = Ui.accent.createShader(Offset.zero & size);
    } else {
      fill.color = Ui.white;
    }

    canvas.drawPath(path, fill);

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = selected ? 2.6 : 1.5
        ..strokeJoin = StrokeJoin.round
        ..color = selected ? Ui.white : Ui.blush
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _PlacePinPainter oldDelegate) {
    return selected != oldDelegate.selected;
  }
}

class _MapEmptyMessage extends StatelessWidget {
  const _MapEmptyMessage({
    required this.icon,
    required this.searching,
    required this.compact,
  });

  final IconData icon;
  final bool searching;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 245),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Container(
          width: 228,
          padding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: compact ? 10 : 17,
          ),
          decoration: Ui.panel(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!compact) ...[
                Container(
                  width: 46,
                  height: 46,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: Ui.tile,
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    searching ? Icons.search_off_rounded : icon,
                    color: Ui.ruby,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                searching
                    ? 'مکانی پیدا نشد'
                    : 'هنوز مکانی در این دسته نیست',
                textAlign: TextAlign.center,
                style: Ui.title.copyWith(fontSize: 13.5),
              ),
              const SizedBox(height: 4),
              Text(
                searching
                    ? 'نام مکان یا محله دیگری را امتحان کن.'
                    : 'فعلاً دسته‌های دیگر را ببین؛ پیشنهادهای تازه در راه‌اند.',
                textAlign: TextAlign.center,
                style: Ui.note.copyWith(fontSize: 11.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MapPlaceCard extends StatelessWidget {
  const _MapPlaceCard({
    super.key,
    required this.place,
    required this.onOpen,
    required this.onDirections,
  });

  final _Place place;
  final VoidCallback onOpen;
  final VoidCallback onDirections;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: Ui.round,
        border: Border.all(color: Ui.stroke),
        boxShadow: Ui.raised,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: Ui.round,
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final photoWidth = _clampDouble(
                constraints.maxWidth * .29,
                80,
                110,
              );

              return Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: photoWidth,
                    child: Semantics(
                      button: true,
                      label: 'مشاهده ${place.name}',
                      child: GestureDetector(
                        onTap: onOpen,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(17),
                          child: Image.asset(
                            place.image,
                            fit: BoxFit.cover,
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
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 1,
                        bottom: 1,
                        left: 1,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: onOpen,
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.stretch,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Flexible(
                                    flex: 4,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              place.name,
                                              maxLines: 1,
                                              style: Ui.title.copyWith(
                                                fontSize: 18,
                                                height: 1.4,
                                                color: Ui.ink,
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                            const SizedBox(width: 6),
                                            const Icon(
                                              Icons.favorite_rounded,
                                              color: Ui.rose,
                                              size: 16,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Flexible(
                                    flex: 3,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.location_on_rounded,
                                              size: 15,
                                              color: Ui.ruby,
                                            ),
                                            const SizedBox(width: 3),
                                            Text(
                                              place.distance,
                                              style: Ui.label.copyWith(
                                                fontSize: 11.5,
                                                color: Ui.ink,
                                              ),
                                            ),
                                            const SizedBox(width: 7),
                                            const Icon(
                                              Icons.circle,
                                              color: Ui.soft,
                                              size: 4,
                                            ),
                                            const SizedBox(width: 7),
                                            Text(
                                              place.rating,
                                              style: Ui.label.copyWith(
                                                fontSize: 11.5,
                                              ),
                                            ),
                                            const SizedBox(width: 2),
                                            const Icon(
                                              Icons.star_rounded,
                                              size: 16,
                                              color: Ui.ruby,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Flexible(
                                    flex: 3,
                                    child: Align(
                                      alignment: Alignment.centerRight,
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerRight,
                                        child: Text(
                                          '${place.category}  •  ${place.neighbourhood}',
                                          maxLines: 1,
                                          style: Ui.note.copyWith(
                                            fontSize: 11.5,
                                            height: 1.45,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 7),
                          SizedBox(
                            height: 36,
                            child: Row(
                              children: [
                                Expanded(
                                  flex: 11,
                                  child: _MapCardButton(
                                    label: 'مشاهده مکان',
                                    icon: Icons.location_on_outlined,
                                    filled: true,
                                    onTap: onOpen,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  flex: 9,
                                  child: _MapCardButton(
                                    label: 'مسیریابی',
                                    icon: Icons.near_me_rounded,
                                    filled: false,
                                    onTap: onDirections,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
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
    final radius = BorderRadius.circular(15);

    return Material(
      color: filled ? Ui.primary : Ui.background,
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: filled ? Ui.shine : Ui.soft,
        highlightColor: Ui.clear,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: filled ? Ui.primary : Ui.light,
            ),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 15,
                  color: filled ? Ui.white : Ui.primary,
                ),
                const SizedBox(width: 4),
                Text(
                  label,
                  maxLines: 1,
                  style: Ui.button.copyWith(
                    fontSize: 11.5,
                    height: 1.45,
                    color: filled ? Ui.white : Ui.primary,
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

// -----------------------------------------------------------------------------
// Fictional, deterministic, locally drawn city map.
// All map shades are derived from the existing application palette.
// -----------------------------------------------------------------------------

abstract final class _MapPalette {
  static Color _mix(Color a, Color b, double amount) {
    return Color.lerp(a, b, amount)!;
  }

  static Color _terrain(
    Color source, {
    required double hue,
    required double saturation,
    required double lightness,
  }) {
    return HSLColor.fromColor(source)
        .withHue(hue)
        .withSaturation(saturation)
        .withLightness(lightness)
        .toColor();
  }

  static final land = _mix(Ui.pearl, Ui.muted, .16);
  static final block = _mix(Ui.background, Ui.muted, .20);
  static final blockLight = _mix(Ui.pearl, Ui.muted, .13);
  static final blockDark = _mix(Ui.light, Ui.muted, .29);

  static final building = _mix(Ui.background, Ui.muted, .31);
  static final buildingLight = _mix(Ui.pearl, Ui.muted, .23);
  static final buildingDark = _mix(Ui.light, Ui.ink, .20);
  static final buildingEdge = Ui.muted.withOpacity(.26);

  static final street = _mix(Ui.white, Ui.pearl, .55);
  static final streetEdge = Ui.muted.withOpacity(.22);
  static final road = _mix(Ui.white, Ui.pearl, .73);
  static final roadEdge = Ui.muted.withOpacity(.40);
  static final median = _mix(Ui.soft, Ui.pearl, .62);

  static final water = _terrain(
    Ui.rose,
    hue: 190,
    saturation: .38,
    lightness: .72,
  ).withOpacity(.94);

  static final deepWater = _terrain(
    Ui.ruby,
    hue: 191,
    saturation: .34,
    lightness: .62,
  ).withOpacity(.65);

  static final shallowWater = _terrain(
    Ui.blush,
    hue: 184,
    saturation: .36,
    lightness: .81,
  ).withOpacity(.83);

  static final park = _terrain(
    Ui.soft,
    hue: 137,
    saturation: .21,
    lightness: .71,
  ).withOpacity(.96);

  static final parkLight = _terrain(
    Ui.pink,
    hue: 119,
    saturation: .24,
    lightness: .79,
  ).withOpacity(.92);

  static final foliage = _terrain(
    Ui.muted,
    hue: 139,
    saturation: .22,
    lightness: .56,
  ).withOpacity(.50);

  static final foliageLight = _terrain(
    Ui.blush,
    hue: 108,
    saturation: .25,
    lightness: .67,
  ).withOpacity(.66);

  static final sand = _mix(Ui.pearl, Ui.blush, .22);
  static final district = _mix(Ui.ink, Ui.muted, .48);
}

class _GameMapPainter extends CustomPainter {
  const _GameMapPainter({
    required this.origin,
    required this.mapScale,
    required this.showLandmarks,
  });

  final Offset origin;
  final double mapScale;
  final bool showLandmarks;

  static const Offset _worldCenter = Offset(230, 340);

  static const List<(Offset, String, double)> _districts = [
    (Offset(117, 92), 'محله شمالی', 14),
    (Offset(307, 158), 'باغستان', 13),
    (Offset(81, 230), 'پارک مرکزی', 14),
    (Offset(253, 259), 'مرکز شهر', 14),
    (Offset(353, 367), 'محله ساحلی', 13),
    (Offset(111, 453), 'محله قدیم', 13),
    (Offset(285, 525), 'رودکنار', 12),
    (Offset(166, 616), 'بندر', 14),
    (Offset(78, -48), 'باغ‌های شمالی', 12),
    (Offset(400, 5), 'شرق شهر', 13),
    (Offset(371, 681), 'جزیره جنوبی', 12),
  ];

  static const List<(Offset, int)> _landmarks = [
    (Offset(169, 76), 1),
    (Offset(285, 96), 2),
    (Offset(345, 130), 3),
    (Offset(383, 175), 5),
    (Offset(226, 175), 1),
    (Offset(178, 215), 4),
    (Offset(303, 215), 6),
    (Offset(368, 246), 2),
    (Offset(118, 279), 4),
    (Offset(201, 287), 2),
    (Offset(279, 301), 1),
    (Offset(329, 282), 3),
    (Offset(130, 323), 6),
    (Offset(161, 350), 1),
    (Offset(217, 375), 3),
    (Offset(304, 341), 2),
    (Offset(355, 325), 5),
    (Offset(102, 382), 2),
    (Offset(148, 401), 3),
    (Offset(272, 410), 6),
    (Offset(343, 422), 1),
    (Offset(68, 424), 5),
    (Offset(197, 444), 1),
    (Offset(231, 472), 3),
    (Offset(126, 490), 6),
    (Offset(319, 489), 2),
    (Offset(370, 531), 1),
    (Offset(88, 552), 2),
    (Offset(175, 577), 4),
    (Offset(243, 591), 1),
    (Offset(327, 623), 5),
    (Offset(279, 664), 3),
    (Offset(102, 689), 2),
    (Offset(397, 720), 1),
    (Offset(152, 22), 5),
    (Offset(253, -35), 1),
    (Offset(350, -18), 6),
    (Offset(64, 27), 4),
    (Offset(59, 612), 1),
    (Offset(432, 290), 4),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = _MapPalette.land,
    );

    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.translate(origin.dx, origin.dy);
    canvas.scale(mapScale);
    canvas.translate(-_worldCenter.dx, -_worldCenter.dy);

    final bounds = Rect.fromLTWH(
      _worldCenter.dx - origin.dx / mapScale,
      _worldCenter.dy - origin.dy / mapScale,
      size.width / mapScale,
      size.height / mapScale,
    ).inflate(45);

    _drawCity(canvas, bounds);
    _drawParks(canvas);
    _drawWater(canvas);
    _drawHarbour(canvas);
    _drawAvenues(canvas);
    _drawHighways(canvas);
    _drawRailway(canvas);
    _drawSpecialBlocks(canvas);

    if (showLandmarks) {
      _drawLandmarks(canvas, bounds);
    }

    _drawDistricts(canvas, bounds);

    canvas.restore();

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = Ui.background.withOpacity(.055),
    );
  }

  void _drawCity(Canvas canvas, Rect bounds) {
    _drawDistrictGrid(
      canvas,
      boundary: Path()..addRect(bounds.inflate(90)),
      center: const Offset(230, 340),
      angle: .13,
      blockWidth: 28,
      blockHeight: 21,
      seed: 17,
      bounds: bounds,
    );

    final north = Path()
      ..moveTo(-160, -400)
      ..lineTo(660, -400)
      ..lineTo(660, 113)
      ..lineTo(347, 127)
      ..lineTo(247, 156)
      ..lineTo(150, 132)
      ..lineTo(-160, 70)
      ..close();

    _drawDistrictGrid(
      canvas,
      boundary: north,
      center: const Offset(242, 45),
      angle: .39,
      blockWidth: 32,
      blockHeight: 20,
      seed: 43,
      bounds: bounds,
    );

    final downtown = Path()
      ..moveTo(209, 151)
      ..lineTo(332, 129)
      ..lineTo(404, 204)
      ..lineTo(390, 342)
      ..lineTo(287, 373)
      ..lineTo(184, 317)
      ..lineTo(160, 242)
      ..close();

    _drawDistrictGrid(
      canvas,
      boundary: downtown,
      center: const Offset(286, 259),
      angle: .34,
      blockWidth: 23,
      blockHeight: 17,
      seed: 89,
      bounds: bounds,
    );

    final west = Path()
      ..moveTo(-180, 294)
      ..lineTo(128, 295)
      ..lineTo(202, 338)
      ..lineTo(218, 410)
      ..lineTo(157, 510)
      ..lineTo(-180, 562)
      ..close();

    _drawDistrictGrid(
      canvas,
      boundary: west,
      center: const Offset(111, 397),
      angle: -.31,
      blockWidth: 25,
      blockHeight: 18,
      seed: 106,
      bounds: bounds,
    );

    final south = Path()
      ..moveTo(-180, 546)
      ..lineTo(150, 498)
      ..lineTo(277, 535)
      ..lineTo(429, 560)
      ..lineTo(600, 1030)
      ..lineTo(-180, 1030)
      ..close();

    _drawDistrictGrid(
      canvas,
      boundary: south,
      center: const Offset(172, 608),
      angle: -.08,
      blockWidth: 33,
      blockHeight: 22,
      seed: 225,
      bounds: bounds,
    );

    final eastern = Path()
      ..moveTo(325, 315)
      ..lineTo(529, 285)
      ..lineTo(550, 563)
      ..lineTo(339, 540)
      ..lineTo(284, 445)
      ..close();

    _drawDistrictGrid(
      canvas,
      boundary: eastern,
      center: const Offset(365, 421),
      angle: -.19,
      blockWidth: 21,
      blockHeight: 16,
      seed: 318,
      bounds: bounds,
    );
  }

  void _drawDistrictGrid(
    Canvas canvas, {
    required Path boundary,
    required Offset center,
    required double angle,
    required double blockWidth,
    required double blockHeight,
    required int seed,
    required Rect bounds,
  }) {
    if (!boundary.getBounds().overlaps(bounds)) return;

    canvas.save();
    canvas.clipPath(boundary);
    canvas.drawPath(
      boundary,
      Paint()..color = _MapPalette.land,
    );

    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final cosine = math.cos(angle);
    final sine = math.sin(angle);

    Offset inverse(Offset p) {
      final d = p - center;
      return Offset(
        d.dx * cosine + d.dy * sine,
        -d.dx * sine + d.dy * cosine,
      );
    }

    final corners = [
      inverse(bounds.topLeft),
      inverse(bounds.topRight),
      inverse(bounds.bottomLeft),
      inverse(bounds.bottomRight),
    ];

    final left = corners.map((p) => p.dx).reduce(math.min);
    final right = corners.map((p) => p.dx).reduce(math.max);
    final top = corners.map((p) => p.dy).reduce(math.min);
    final bottom = corners.map((p) => p.dy).reduce(math.max);

    final firstX = (left / blockWidth).floor() - 1;
    final lastX = (right / blockWidth).ceil() + 1;
    final firstY = (top / blockHeight).floor() - 1;
    final lastY = (bottom / blockHeight).ceil() + 1;

    final fill = Paint()..isAntiAlias = true;
    final edge = Paint()
      ..color = _MapPalette.buildingEdge
      ..style = PaintingStyle.stroke
      ..strokeWidth = .32
      ..isAntiAlias = true;

    final streets = Path();
    final majorStreets = Path();

    for (int x = firstX; x <= lastX; x++) {
      final px = x * blockWidth;

      final target = x % 4 == 0 ? majorStreets : streets;

      target
        ..moveTo(px, firstY * blockHeight)
        ..lineTo(px, (lastY + 1) * blockHeight);
    }

    for (int y = firstY; y <= lastY; y++) {
      final py = y * blockHeight;

      final target = y % 5 == 0 ? majorStreets : streets;

      target
        ..moveTo(firstX * blockWidth, py)
        ..lineTo((lastX + 1) * blockWidth, py);
    }

    for (int x = firstX; x <= lastX; x++) {
      for (int y = firstY; y <= lastY; y++) {
        final random = math.Random(
          (seed * 7919 + x * 15485863 + y * 32452843) & 0x7fffffff,
        );

        final px = x * blockWidth;
        final py = y * blockHeight;

        final insetX = x % 4 == 0 ? 2.1 : 1.2;
        final insetY = y % 5 == 0 ? 2.0 : 1.2;

        final rect = Rect.fromLTRB(
          px + insetX,
          py + insetY,
          px + blockWidth - 1.4,
          py + blockHeight - 1.4,
        );

        final variant = random.nextInt(12);

        fill.color = variant < 3
            ? _MapPalette.blockLight
            : variant == 4
                ? _MapPalette.blockDark
                : _MapPalette.block;

        final block = RRect.fromRectAndRadius(
          rect,
          const Radius.circular(1.3),
        );

        canvas.drawRRect(block, fill);

        if (variant == 11 && random.nextDouble() < .22) {
          canvas.drawRRect(
            block,
            fill..color = _MapPalette.parkLight,
          );

          for (int i = 0; i < 6; i++) {
            canvas.drawCircle(
              Offset(
                rect.left + 2 + random.nextDouble() * (rect.width - 4),
                rect.top + 2 + random.nextDouble() * (rect.height - 4),
              ),
              .9 + random.nextDouble() * 1.4,
              fill..color = _MapPalette.foliage,
            );
          }

          continue;
        }

        if (random.nextDouble() < .055) continue;

        final columns = blockWidth > 29
            ? 3 + random.nextInt(2)
            : 2 + random.nextInt(2);

        final rows = random.nextDouble() < .18 ? 1 : 2;

        final cellWidth = (rect.width - 2) / columns;
        final cellHeight = (rect.height - 2) / rows;

        for (int column = 0; column < columns; column++) {
          for (int row = 0; row < rows; row++) {
            if (random.nextDouble() < .10) continue;

            final bx = rect.left +
                1 +
                column * cellWidth +
                random.nextDouble() * .8;

            final by = rect.top +
                1 +
                row * cellHeight +
                random.nextDouble() * .8;

            final bw = cellWidth * (.58 + random.nextDouble() * .34);
            final bh = cellHeight * (.52 + random.nextDouble() * .40);

            final building = Rect.fromLTWH(bx, by, bw, bh);

            final shade = random.nextInt(6);

            fill.color = shade < 2
                ? _MapPalette.buildingLight
                : shade == 4
                    ? _MapPalette.buildingDark
                    : _MapPalette.building;

            if (random.nextDouble() < .19 && bw > 4 && bh > 4) {
              final shape = Path()
                ..moveTo(bx, by)
                ..lineTo(bx + bw, by)
                ..lineTo(bx + bw, by + bh * .55)
                ..lineTo(bx + bw * .55, by + bh * .55)
                ..lineTo(bx + bw * .55, by + bh)
                ..lineTo(bx, by + bh)
                ..close();

              canvas.drawPath(shape, fill);
              canvas.drawPath(shape, edge);
            } else {
              canvas.drawRect(building, fill);
              canvas.drawRect(building, edge);
            }

            if (bw > 6 && bh > 5 && random.nextDouble() < .32) {
              canvas.drawLine(
                Offset(bx + .6, by + bh * .48),
                Offset(bx + bw - .6, by + bh * .48),
                edge,
              );
            }
          }
        }
      }
    }

    _stroke(canvas, streets, _MapPalette.streetEdge, 2.25);
    _stroke(canvas, streets, _MapPalette.street, 1.55);
    _stroke(canvas, majorStreets, _MapPalette.streetEdge, 3.55);
    _stroke(canvas, majorStreets, _MapPalette.street, 2.8);

    canvas.restore();
  }

  void _drawParks(Canvas canvas) {
    final centralPark = Path()
      ..moveTo(-75, 59)
      ..cubicTo(-5, 60, 32, 72, 79, 94)
      ..cubicTo(121, 111, 166, 134, 178, 159)
      ..cubicTo(184, 179, 158, 213, 142, 241)
      ..cubicTo(119, 277, 94, 302, 51, 307)
      ..cubicTo(8, 313, -31, 279, -69, 257)
      ..close();

    _paintPark(
      canvas,
      centralPark,
      seed: 827,
      treeCount: 900,
    );

    final parkTrails = [
      Path()
        ..moveTo(-10, 109)
        ..cubicTo(29, 128, 22, 142, 36, 172)
        ..cubicTo(54, 197, 95, 178, 101, 211)
        ..cubicTo(107, 243, 59, 268, 41, 297),
      Path()
        ..moveTo(70, 94)
        ..cubicTo(49, 128, 78, 147, 104, 149)
        ..cubicTo(139, 153, 134, 190, 163, 194),
      Path()
        ..moveTo(5, 258)
        ..cubicTo(33, 230, 7, 206, 31, 191)
        ..cubicTo(62, 174, 74, 217, 105, 208)
        ..cubicTo(129, 198, 122, 157, 145, 138),
      Path()
        ..moveTo(79, 115)
        ..cubicTo(43, 133, 34, 160, 57, 186)
        ..cubicTo(66, 206, 43, 236, 64, 254)
        ..cubicTo(83, 267, 119, 242, 141, 246),
      Path()
        ..moveTo(-12, 151)
        ..cubicTo(20, 138, 55, 159, 67, 145)
        ..cubicTo(98, 109, 133, 177, 155, 169),
    ];

    canvas.save();
    canvas.clipPath(centralPark);

    for (final path in parkTrails) {
      _stroke(canvas, path, Ui.pearl.withOpacity(.82), 1.7);
    }

    final lake = Path()
      ..moveTo(17, 139)
      ..cubicTo(22, 125, 32, 130, 44, 141)
      ..cubicTo(55, 150, 75, 128, 86, 146)
      ..cubicTo(93, 155, 72, 168, 68, 181)
      ..cubicTo(62, 191, 48, 173, 37, 177)
      ..cubicTo(25, 181, 9, 154, 17, 139)
      ..close();

    canvas.drawPath(
      lake,
      Paint()..color = _MapPalette.water,
    );

    final secondLake = Path()
      ..moveTo(105, 181)
      ..cubicTo(115, 165, 132, 170, 131, 184)
      ..cubicTo(126, 197, 135, 204, 117, 214)
      ..cubicTo(98, 221, 115, 203, 105, 196)
      ..close();

    canvas.drawPath(
      secondLake,
      Paint()..color = _MapPalette.water,
    );

    canvas.drawOval(
      const Rect.fromLTWH(21, 223, 23, 33),
      Paint()..color = _MapPalette.shallowWater,
    );

    canvas.restore();

    final southPark = Path()
      ..moveTo(-60, 400)
      ..cubicTo(3, 379, 35, 399, 67, 414)
      ..cubicTo(76, 430, 50, 448, 58, 468)
      ..cubicTo(36, 486, -10, 486, -60, 490)
      ..close();

    _paintPark(
      canvas,
      southPark,
      seed: 101,
      treeCount: 130,
    );

    final eastPark = Path()
      ..moveTo(341, 180)
      ..lineTo(382, 164)
      ..lineTo(399, 187)
      ..lineTo(387, 219)
      ..lineTo(350, 210)
      ..close();

    _paintPark(
      canvas,
      eastPark,
      seed: 341,
      treeCount: 65,
    );

    final garden = Path()
      ..moveTo(178, 322)
      ..lineTo(205, 332)
      ..lineTo(197, 356)
      ..lineTo(164, 348)
      ..close();

    _paintPark(
      canvas,
      garden,
      seed: 455,
      treeCount: 32,
    );

    final lowerPark = Path()
      ..moveTo(65, 565)
      ..cubicTo(92, 543, 137, 551, 145, 572)
      ..lineTo(126, 611)
      ..lineTo(66, 604)
      ..close();

    _paintPark(
      canvas,
      lowerPark,
      seed: 704,
      treeCount: 90,
    );
  }

  void _paintPark(
    Canvas canvas,
    Path path, {
    required int seed,
    required int treeCount,
  }) {
    final random = math.Random(seed);
    final bounds = path.getBounds();

    canvas.drawPath(
      path,
      Paint()..color = _MapPalette.park,
    );

    canvas.save();
    canvas.clipPath(path);

    final paint = Paint();

    for (int i = 0; i < treeCount; i++) {
      final point = Offset(
        bounds.left + random.nextDouble() * bounds.width,
        bounds.top + random.nextDouble() * bounds.height,
      );

      final radius = 1.1 + random.nextDouble() * 3.5;

      paint.color = random.nextBool()
          ? _MapPalette.foliage
          : _MapPalette.foliageLight;

      canvas.drawCircle(point, radius, paint);
    }

    canvas.restore();

    _stroke(
      canvas,
      path,
      Ui.pearl.withOpacity(.72),
      1.8,
    );
  }

  void _drawWater(Canvas canvas) {
    final coast = Path()
      ..moveTo(437, -400)
      ..lineTo(432, -50)
      ..cubicTo(427, 27, 416, 83, 421, 145)
      ..cubicTo(427, 201, 394, 236, 409, 286)
      ..cubicTo(421, 335, 402, 361, 413, 393)
      ..cubicTo(431, 450, 399, 484, 416, 522)
      ..cubicTo(429, 561, 393, 605, 409, 665)
      ..cubicTo(428, 752, 390, 800, 403, 1050)
      ..lineTo(1100, 1050)
      ..lineTo(1100, -400)
      ..close();

    _stroke(canvas, coast, _MapPalette.sand, 13);

    canvas.drawPath(
      coast,
      Paint()..color = _MapPalette.water,
    );

    _stroke(
      canvas,
      coast,
      _MapPalette.shallowWater,
      3,
    );

    final bay = Path()
      ..moveTo(439, 411)
      ..cubicTo(416, 393, 398, 421, 375, 417)
      ..cubicTo(353, 415, 354, 388, 331, 389)
      ..cubicTo(305, 392, 304, 429, 278, 431)
      ..cubicTo(251, 432, 217, 417, 211, 441)
      ..cubicTo(205, 460, 230, 478, 215, 501)
      ..cubicTo(201, 522, 212, 546, 236, 547)
      ..lineTo(255, 548)
      ..lineTo(254, 565)
      ..lineTo(283, 573)
      ..lineTo(297, 559)
      ..cubicTo(322, 558, 339, 579, 359, 573)
      ..cubicTo(385, 566, 421, 545, 448, 567)
      ..close();

    _stroke(canvas, bay, _MapPalette.sand, 5);

    canvas.drawPath(
      bay,
      Paint()..color = _MapPalette.water,
    );

    final river = Path()
      ..moveTo(-135, 490)
      ..cubicTo(-12, 487, 34, 459, 91, 465)
      ..cubicTo(143, 472, 159, 428, 189, 430)
      ..cubicTo(214, 433, 238, 458, 268, 449);

    _stroke(canvas, river, _MapPalette.sand, 17);
    _stroke(canvas, river, _MapPalette.water, 12);
    _stroke(canvas, river, _MapPalette.shallowWater, 3);

    final upperCanal = Path()
      ..moveTo(337, -200)
      ..cubicTo(320, -20, 353, 37, 299, 79)
      ..cubicTo(273, 102, 238, 102, 228, 139)
      ..cubicTo(213, 177, 182, 207, 159, 235)
      ..cubicTo(141, 258, 128, 280, 101, 291);

    _stroke(canvas, upperCanal, _MapPalette.sand, 8);
    _stroke(canvas, upperCanal, _MapPalette.water, 5);

    final lowerCanal = Path()
      ..moveTo(237, 530)
      ..cubicTo(213, 554, 197, 579, 195, 611)
      ..cubicTo(189, 656, 235, 675, 221, 710)
      ..cubicTo(207, 747, 155, 750, 164, 900);

    _stroke(canvas, lowerCanal, _MapPalette.sand, 19);
    _stroke(canvas, lowerCanal, _MapPalette.water, 14);

    final island = Path()
      ..moveTo(294, 445)
      ..cubicTo(306, 435, 327, 435, 339, 448)
      ..cubicTo(347, 463, 331, 485, 315, 490)
      ..cubicTo(292, 489, 279, 480, 284, 462)
      ..close();

    canvas.drawPath(
      island,
      Paint()..color = _MapPalette.parkLight,
    );

    _stroke(canvas, island, _MapPalette.sand, 2.4);

    final islandTrail = Path()
      ..moveTo(293, 459)
      ..cubicTo(306, 447, 325, 449, 332, 458)
      ..cubicTo(330, 470, 308, 481, 297, 473)
      ..close();

    _stroke(canvas, islandTrail, Ui.pearl, 1.4);

    final current = Path()
      ..moveTo(447, 147)
      ..cubicTo(432, 242, 451, 278, 437, 341)
      ..cubicTo(428, 383, 468, 439, 447, 481);

    _stroke(
      canvas,
      current,
      _MapPalette.deepWater.withOpacity(.25),
      1.2,
    );
  }

  void _drawHarbour(Canvas canvas) {
    final docks = Path()
      ..moveTo(244, 520)
      ..lineTo(266, 505)
      ..lineTo(304, 509)
      ..lineTo(317, 521)
      ..lineTo(347, 517)
      ..lineTo(361, 533)
      ..lineTo(350, 549)
      ..lineTo(322, 554)
      ..lineTo(296, 546)
      ..lineTo(271, 547)
      ..lineTo(252, 538)
      ..close();

    canvas.drawPath(
      docks,
      Paint()..color = _MapPalette.blockLight,
    );

    _stroke(canvas, docks, Ui.pearl, 3.2);

    final dockRoad = Path()
      ..moveTo(237, 526)
      ..lineTo(266, 522)
      ..lineTo(294, 526)
      ..lineTo(313, 538)
      ..lineTo(342, 535);

    _stroke(canvas, dockRoad, _MapPalette.streetEdge, 4.2);
    _stroke(canvas, dockRoad, Ui.white, 2.9);

    final warehouses = [
      const Rect.fromLTWH(266, 512, 19, 7),
      const Rect.fromLTWH(287, 514, 13, 8),
      const Rect.fromLTWH(274, 530, 21, 8),
      const Rect.fromLTWH(316, 525, 23, 6),
      const Rect.fromLTWH(327, 541, 14, 5),
    ];

    for (final rect in warehouses) {
      canvas.drawRect(
        rect,
        Paint()..color = _MapPalette.buildingDark,
      );

      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .6
          ..color = _MapPalette.buildingEdge,
      );
    }

    for (int i = 0; i < 7; i++) {
      final x = 224.0 + i * 5.1;

      final pier = Path()
        ..moveTo(x, 435 + i * .7)
        ..lineTo(x - 3, 447 + i * .7);

      _stroke(canvas, pier, Ui.pearl, 1.6);
    }

    for (int i = 0; i < 5; i++) {
      final y = 475.0 + i * 6;

      final pier = Path()
        ..moveTo(382, y)
        ..lineTo(367, y + 2);

      _stroke(canvas, pier, Ui.pearl, 2.1);
    }
  }

  void _drawAvenues(Canvas canvas) {
    final avenues = <Path>[
      Path()
        ..moveTo(-150, 30)
        ..cubicTo(35, 52, 131, 104, 221, 126)
        ..cubicTo(274, 140, 338, 114, 447, 111),
      Path()
        ..moveTo(21, -130)
        ..cubicTo(82, 0, 140, 34, 215, 77)
        ..cubicTo(265, 105, 325, 118, 355, 175)
        ..lineTo(392, 251),
      Path()
        ..moveTo(130, 5)
        ..lineTo(194, 56)
        ..lineTo(245, 85)
        ..lineTo(310, 89)
        ..lineTo(385, 38),
      Path()
        ..moveTo(152, 276)
        ..cubicTo(201, 229, 218, 204, 244, 171)
        ..lineTo(277, 133)
        ..lineTo(296, 53),
      Path()
        ..moveTo(193, 148)
        ..cubicTo(240, 185, 286, 188, 326, 202)
        ..lineTo(409, 230),
      Path()
        ..moveTo(182, 236)
        ..lineTo(260, 262)
        ..lineTo(330, 285)
        ..lineTo(409, 298),
      Path()
        ..moveTo(166, 272)
        ..lineTo(239, 295)
        ..lineTo(299, 319)
        ..lineTo(397, 332),
      Path()
        ..moveTo(331, 134)
        ..lineTo(295, 226)
        ..lineTo(269, 305)
        ..lineTo(244, 370)
        ..lineTo(220, 425),
      Path()
        ..moveTo(374, 166)
        ..lineTo(354, 241)
        ..lineTo(325, 327)
        ..lineTo(326, 376),
      Path()
        ..moveTo(-100, 369)
        ..cubicTo(32, 353, 103, 308, 162, 316)
        ..lineTo(204, 331)
        ..lineTo(251, 350)
        ..lineTo(296, 366),
      Path()
        ..moveTo(-100, 427)
        ..lineTo(49, 388)
        ..lineTo(124, 364)
        ..lineTo(190, 356)
        ..lineTo(213, 380),
      Path()
        ..moveTo(33, 310)
        ..lineTo(61, 361)
        ..lineTo(88, 412)
        ..lineTo(101, 461)
        ..lineTo(131, 517),
      Path()
        ..moveTo(124, 291)
        ..lineTo(156, 358)
        ..lineTo(176, 399)
        ..lineTo(195, 449)
        ..lineTo(191, 503),
      Path()
        ..moveTo(11, 499)
        ..lineTo(80, 482)
        ..lineTo(130, 475)
        ..lineTo(166, 480)
        ..lineTo(211, 500),
      Path()
        ..moveTo(34, 521)
        ..lineTo(142, 516)
        ..lineTo(184, 531)
        ..lineTo(204, 570)
        ..lineTo(245, 599),
      Path()
        ..moveTo(-70, 591)
        ..lineTo(96, 581)
        ..lineTo(156, 579)
        ..lineTo(194, 602)
        ..lineTo(266, 612)
        ..lineTo(346, 613)
        ..lineTo(408, 601),
      Path()
        ..moveTo(81, 485)
        ..lineTo(98, 543)
        ..lineTo(106, 607)
        ..lineTo(108, 738),
      Path()
        ..moveTo(151, 476)
        ..lineTo(152, 524)
        ..lineTo(163, 589)
        ..lineTo(181, 672)
        ..lineTo(173, 893),
      Path()
        ..moveTo(354, 366)
        ..lineTo(382, 398)
        ..lineTo(388, 458)
        ..lineTo(384, 525)
        ..lineTo(389, 605)
        ..lineTo(365, 691),
      Path()
        ..moveTo(356, 310)
        ..lineTo(379, 343)
        ..lineTo(395, 399)
        ..lineTo(409, 461),
      Path()
        ..moveTo(253, 535)
        ..lineTo(267, 586)
        ..lineTo(295, 647)
        ..lineTo(331, 754),
    ];

    for (final path in avenues) {
      _stroke(canvas, path, _MapPalette.roadEdge, 4.1);
    }

    for (final path in avenues) {
      _stroke(canvas, path, _MapPalette.road, 3.0);
    }

    final roundabouts = <(Offset, double)>[
      (const Offset(244, 171), 6),
      (const Offset(269, 305), 5.5),
      (const Offset(156, 358), 7),
      (const Offset(191, 503), 6),
      (const Offset(326, 376), 7.5),
      (const Offset(106, 607), 6.5),
    ];

    for (final item in roundabouts) {
      final center = item.$1;
      final radius = item.$2;

      canvas.drawCircle(
        center,
        radius + .8,
        Paint()..color = _MapPalette.roadEdge,
      );

      canvas.drawCircle(
        center,
        radius,
        Paint()..color = _MapPalette.road,
      );

      canvas.drawCircle(
        center,
        radius * .54,
        Paint()..color = _MapPalette.parkLight,
      );

      canvas.drawCircle(
        center,
        radius * .26,
        Paint()..color = _MapPalette.foliage,
      );
    }
  }

  void _drawHighways(Canvas canvas) {
    final westernExpressway = Path()
      ..moveTo(-160, 348)
      ..cubicTo(-51, 355, 41, 333, 94, 301)
      ..cubicTo(143, 271, 153, 225, 188, 183)
      ..cubicTo(216, 148, 239, 122, 266, 91)
      ..cubicTo(315, 34, 301, -35, 320, -160);

    final northernExpressway = Path()
      ..moveTo(-170, 14)
      ..cubicTo(-38, 24, 25, 61, 90, 92)
      ..cubicTo(155, 123, 188, 123, 230, 142)
      ..cubicTo(282, 162, 294, 190, 347, 203)
      ..cubicTo(399, 216, 437, 218, 565, 261);

    final ringRoad = Path()
      ..moveTo(375, -180)
      ..cubicTo(397, -42, 331, 26, 312, 90)
      ..cubicTo(292, 154, 312, 189, 302, 231)
      ..cubicTo(292, 273, 260, 309, 232, 348)
      ..cubicTo(200, 393, 173, 390, 144, 425)
      ..cubicTo(100, 474, 131, 538, 142, 581)
      ..cubicTo(157, 640, 133, 710, 123, 877);

    final southernBypass = Path()
      ..moveTo(-140, 514)
      ..cubicTo(-28, 513, 45, 535, 110, 520)
      ..cubicTo(181, 504, 204, 477, 234, 466)
      ..cubicTo(264, 456, 300, 470, 323, 491)
      ..cubicTo(350, 516, 374, 537, 403, 548)
      ..cubicTo(435, 559, 471, 566, 560, 588);

    final centerConnector = Path()
      ..moveTo(-145, 240)
      ..cubicTo(-41, 269, 22, 307, 78, 315)
      ..cubicTo(137, 323, 173, 291, 211, 306)
      ..cubicTo(253, 323, 286, 360, 325, 367)
      ..cubicTo(363, 374, 397, 358, 474, 375);

    final coastalRoad = Path()
      ..moveTo(407, -140)
      ..cubicTo(405, 22, 404, 78, 404, 146)
      ..cubicTo(408, 208, 382, 239, 394, 285)
      ..cubicTo(406, 332, 386, 364, 400, 401)
      ..cubicTo(413, 444, 388, 493, 400, 530)
      ..cubicTo(414, 574, 377, 616, 392, 685);

    _drawHighway(canvas, westernExpressway, 10.5);
    _drawHighway(canvas, northernExpressway, 9.5);
    _drawHighway(canvas, coastalRoad, 6.2);
    _drawHighway(canvas, centerConnector, 7.5);

    _drawInterchange(
      canvas,
      const Offset(219, 138),
      angle: .43,
      scale: 1.0,
    );

    _drawInterchange(
      canvas,
      const Offset(101, 309),
      angle: -.23,
      scale: .81,
    );

    _drawHighway(canvas, ringRoad, 9.4);

    _drawInterchange(
      canvas,
      const Offset(239, 327),
      angle: .59,
      scale: .88,
    );

    _drawInterchange(
      canvas,
      const Offset(304, 191),
      angle: .36,
      scale: .77,
    );

    _drawHighway(canvas, southernBypass, 8.4);

    _drawInterchange(
      canvas,
      const Offset(130, 512),
      angle: -.12,
      scale: .85,
    );

    final bridge = Path()
      ..moveTo(266, 363)
      ..cubicTo(294, 364, 321, 366, 349, 367);

    _stroke(canvas, bridge, _MapPalette.roadEdge, 6.5);
    _stroke(canvas, bridge, Ui.pearl, 4.8);
    _stroke(canvas, bridge, _MapPalette.median, .7);

    final feeders = [
      Path()
        ..moveTo(143, 279)
        ..cubicTo(161, 258, 185, 261, 208, 270),
      Path()
        ..moveTo(190, 180)
        ..cubicTo(165, 211, 168, 230, 187, 240),
      Path()
        ..moveTo(279, 275)
        ..cubicTo(267, 290, 282, 313, 310, 321),
      Path()
        ..moveTo(126, 460)
        ..cubicTo(138, 419, 179, 446, 189, 424),
      Path()
        ..moveTo(158, 403)
        ..cubicTo(178, 383, 196, 388, 208, 404),
      Path()
        ..moveTo(314, 477)
        ..cubicTo(342, 502, 363, 487, 387, 480),
      Path()
        ..moveTo(349, 515)
        ..cubicTo(370, 535, 378, 515, 393, 525),
    ];

    for (final path in feeders) {
      _stroke(canvas, path, _MapPalette.roadEdge, 3.7);
      _stroke(canvas, path, Ui.pearl, 2.6);
    }
  }

  void _drawHighway(
    Canvas canvas,
    Path path,
    double width,
  ) {
    _stroke(
      canvas,
      path,
      Ui.ink.withOpacity(.10),
      width + 2.8,
    );

    _stroke(
      canvas,
      path,
      _MapPalette.roadEdge,
      width + 1.3,
    );

    _stroke(
      canvas,
      path,
      _MapPalette.road,
      width,
    );

    _stroke(
      canvas,
      path,
      _MapPalette.median,
      width * .16,
    );

    _stroke(
      canvas,
      path,
      Ui.white.withOpacity(.75),
      .52,
    );
  }

  void _drawInterchange(
    Canvas canvas,
    Offset center, {
    required double angle,
    required double scale,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);
    canvas.scale(scale);

    final ramps = <Path>[
      Path()
        ..moveTo(-43, -4)
        ..cubicTo(-18, -4, -10, -11, -7, -35),
      Path()
        ..moveTo(43, 4)
        ..cubicTo(19, 4, 10, 12, 7, 35),
      Path()
        ..moveTo(-6, 37)
        ..cubicTo(-6, 12, -14, 7, -43, 5),
      Path()
        ..moveTo(6, -37)
        ..cubicTo(5, -12, 15, -5, 43, -5),
      Path()
        ..moveTo(-7, -27)
        ..cubicTo(-7, -9, -31, -9, -27, -23)
        ..cubicTo(-23, -36, -10, -26, -7, -7)
        ..cubicTo(-5, 0, -16, 5, -39, 5),
      Path()
        ..moveTo(7, 27)
        ..cubicTo(7, 9, 31, 9, 27, 23)
        ..cubicTo(23, 36, 10, 26, 7, 7)
        ..cubicTo(5, 0, 16, -5, 39, -5),
    ];

    for (final path in ramps) {
      _stroke(canvas, path, _MapPalette.roadEdge, 3.8);
    }

    for (final path in ramps) {
      _stroke(canvas, path, Ui.pearl, 2.7);
    }

    canvas.restore();
  }

  void _drawRailway(Canvas canvas) {
    final railway = Path()
      ..moveTo(-130, 635)
      ..cubicTo(14, 627, 59, 611, 85, 555)
      ..cubicTo(111, 498, 87, 453, 123, 414)
      ..cubicTo(146, 390, 191, 386, 218, 343)
      ..cubicTo(257, 282, 253, 251, 281, 190)
      ..cubicTo(300, 151, 277, 102, 294, 65);

    _stroke(
      canvas,
      railway,
      Ui.muted.withOpacity(.26),
      2.3,
    );

    _stroke(
      canvas,
      railway,
      Ui.pearl.withOpacity(.75),
      1.2,
    );

    final sleepers = Paint()
      ..color = Ui.muted.withOpacity(.34)
      ..strokeWidth = .6;

    for (final metric in railway.computeMetrics()) {
      for (double d = 0; d < metric.length; d += 4.2) {
        final tangent = metric.getTangentForOffset(d);
        if (tangent == null) continue;

        final normal = Offset(
          -tangent.vector.dy,
          tangent.vector.dx,
        );

        canvas.drawLine(
          tangent.position - normal * 1.35,
          tangent.position + normal * 1.35,
          sleepers,
        );
      }
    }
  }

  void _drawSpecialBlocks(Canvas canvas) {
    _drawStadium(
      canvas,
      const Offset(165, 381),
      .37,
    );

    _drawStadium(
      canvas,
      const Offset(344, 75),
      -.2,
    );

    _drawCampus(
      canvas,
      const Offset(245, 227),
      .32,
    );

    _drawCampus(
      canvas,
      const Offset(81, 537),
      -.09,
    );

    final plaza = Path()
      ..moveTo(279, 342)
      ..lineTo(310, 350)
      ..lineTo(317, 339)
      ..lineTo(285, 327)
      ..close();

    canvas.drawPath(
      plaza,
      Paint()..color = _MapPalette.parkLight,
    );

    _stroke(canvas, plaza, Ui.pearl, 1.4);

    canvas.drawCircle(
      const Offset(298, 339),
      4.2,
      Paint()..color = _MapPalette.shallowWater,
    );

    canvas.drawCircle(
      const Offset(298, 339),
      4.2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .9
        ..color = Ui.pearl,
    );
  }

  void _drawStadium(
    Canvas canvas,
    Offset center,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    final outer = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-10, -17, 20, 34),
      const Radius.circular(10),
    );

    final inner = RRect.fromRectAndRadius(
      const Rect.fromLTWH(-6, -12, 12, 24),
      const Radius.circular(6),
    );

    canvas.drawRRect(
      outer,
      Paint()..color = _MapPalette.buildingDark,
    );

    canvas.drawRRect(
      outer,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = Ui.pearl,
    );

    canvas.drawRRect(
      inner,
      Paint()..color = _MapPalette.park,
    );

    canvas.drawRRect(
      inner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Ui.pearl,
    );

    canvas.drawRect(
      const Rect.fromLTWH(-3.8, -7.5, 7.6, 15),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = .5
        ..color = Ui.white,
    );

    canvas.drawLine(
      const Offset(-3.8, 0),
      const Offset(3.8, 0),
      Paint()
        ..strokeWidth = .55
        ..color = Ui.white,
    );

    canvas.restore();
  }

  void _drawCampus(
    Canvas canvas,
    Offset center,
    double angle,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(angle);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-15, -11, 30, 22),
        const Radius.circular(2),
      ),
      Paint()..color = _MapPalette.blockLight,
    );

    final footprints = [
      const Rect.fromLTWH(-12, -8, 7, 16),
      const Rect.fromLTWH(-3, -8, 15, 5),
      const Rect.fromLTWH(-3, 3, 15, 5),
    ];

    for (final rect in footprints) {
      canvas.drawRect(
        rect,
        Paint()..color = _MapPalette.buildingDark,
      );

      canvas.drawRect(
        rect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .5
          ..color = _MapPalette.buildingEdge,
      );
    }

    canvas.drawRect(
      const Rect.fromLTWH(0, -1.8, 9, 3.6),
      Paint()..color = _MapPalette.parkLight,
    );

    canvas.restore();
  }

  void _drawLandmarks(Canvas canvas, Rect bounds) {
    for (final item in _landmarks) {
      final point = item.$1;

      if (!bounds.contains(point)) continue;

      final icon = _categories[item.$2].$2;

      final radius = item.$2 == 4 ? 6.1 : 5.5;

      canvas.drawCircle(
        point + const Offset(0, .7),
        radius + .6,
        Paint()..color = Ui.muted.withOpacity(.13),
      );

      canvas.drawCircle(
        point,
        radius,
        Paint()..color = Ui.white.withOpacity(.91),
      );

      canvas.drawCircle(
        point,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = .55
          ..color = Ui.blush.withOpacity(.92),
      );

      final painter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: 7.8,
            height: 1,
            color: Ui.ruby.withOpacity(.88),
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout();

      painter.paint(
        canvas,
        point - Offset(painter.width / 2, painter.height / 2),
      );

      painter.dispose();
    }
  }

  void _drawDistricts(Canvas canvas, Rect bounds) {
    for (final district in _districts) {
      final point = district.$1;

      if (!bounds.inflate(65).contains(point)) continue;

      final style = Ui.heading.copyWith(
        fontFamily: 'Vazirmatn',
        fontSize: district.$3,
        fontWeight: FontWeight.w800,
        height: 1.3,
      );

      final outline = TextPainter(
        text: TextSpan(
          text: district.$2,
          style: style.copyWith(
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeJoin = StrokeJoin.round
              ..strokeWidth = 2.7
              ..color = Ui.white.withOpacity(.78),
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout();

      final text = TextPainter(
        text: TextSpan(
          text: district.$2,
          style: style.copyWith(
            color: _MapPalette.district.withOpacity(.80),
          ),
        ),
        textDirection: TextDirection.rtl,
        maxLines: 1,
      )..layout();

      final position = point - Offset(text.width / 2, text.height / 2);

      outline.paint(canvas, position);
      text.paint(canvas, position);

      outline.dispose();
      text.dispose();
    }
  }

  void _stroke(
    Canvas canvas,
    Path path,
    Color color,
    double width,
  ) {
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(covariant _GameMapPainter oldDelegate) {
    return origin != oldDelegate.origin ||
        mapScale != oldDelegate.mapScale ||
        showLandmarks != oldDelegate.showLandmarks;
  }
}

// -----------------------------------------------------------------------------
// Place detail
// -----------------------------------------------------------------------------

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
                    child: _DetailIdentity(place: place),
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
                            if (index != 0) const SizedBox(height: 10),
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
    return Container(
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
        return _PlaceDe
