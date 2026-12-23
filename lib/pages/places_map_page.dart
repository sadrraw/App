import 'dart:math' as math;

import 'package:flutter/gestures.dart'
    show PointerScrollEvent, PointerSignalEvent;
import 'package:flutter/material.dart';

import '../theme.dart' show Ui;

class PlacesMapPage extends StatefulWidget {
  const PlacesMapPage({
    super.key,
    required this.onBack,
    required this.onOpenPlace,
    this.initialPlaceName,
  });

  final VoidCallback onBack;
  final ValueChanged<String> onOpenPlace;
  final String? initialPlaceName;

  @override
  State<PlacesMapPage> createState() => _PlacesMapPageState();
}

class _Place {
  const _Place({
    required this.name,
    required this.category,
    required this.neighbourhood,
    required this.rating,
    required this.distance,
    required this.asset,
    required this.position,
    required this.icon,
  });

  final String name;
  final String category;
  final String neighbourhood;
  final String rating;
  final String distance;
  final String asset;
  final Offset position;
  final IconData icon;
}

class _PlacesMapPageState extends State<PlacesMapPage>
    with SingleTickerProviderStateMixin {
  static const Size _mapSize = Size(1200, 1000);

  // Space kept free at the bottom for the floating navigation bar.
  static const double _navigationSpace = 100;

  static const List<String> _categories = <String>[
    'همه',
    'کافه',
    'رستوران',
    'سینما',
    'پارک',
    'تفریح',
    'گل‌فروشی',
  ];

  static const List<IconData> _categoryIcons = <IconData>[
    Icons.grid_view_rounded,
    Icons.local_cafe_outlined,
    Icons.restaurant_outlined,
    Icons.movie_outlined,
    Icons.park_outlined,
    Icons.attractions_outlined,
    Icons.local_florist_outlined,
  ];

  static const List<_Place> _places = <_Place>[
    _Place(
      name: 'کافه بهار',
      category: 'کافه',
      neighbourhood: 'سعادت‌آباد',
      rating: '۴٫۸',
      distance: '۱٫۲ کیلومتر',
      asset: 'assets/images/place_cafe.webp',
      position: Offset(0.29, 0.32),
      icon: Icons.local_cafe_outlined,
    ),
    _Place(
      name: 'رستوران ماه',
      category: 'رستوران',
      neighbourhood: 'ونک',
      rating: '۴٫۷',
      distance: '۲٫۴ کیلومتر',
      asset: 'assets/images/place_restaurant.webp',
      position: Offset(0.66, 0.43),
      icon: Icons.restaurant_outlined,
    ),
    _Place(
      name: 'سینما لاله',
      category: 'سینما',
      neighbourhood: 'ولیعصر',
      rating: '۴٫۶',
      distance: '۳٫۱ کیلومتر',
      asset: 'assets/images/place_cinema.webp',
      position: Offset(0.43, 0.70),
      icon: Icons.movie_outlined,
    ),
    _Place(
      name: 'گل‌فروشی رز',
      category: 'گل‌فروشی',
      neighbourhood: 'تجریش',
      rating: '۴٫۹',
      distance: '۴٫۵ کیلومتر',
      asset: 'assets/images/place_flower.webp',
      position: Offset(0.76, 0.23),
      icon: Icons.local_florist_outlined,
    ),
  ];

  final TransformationController _transform = TransformationController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocus = FocusNode();

  late final AnimationController _flight;

  String _category = 'همه';
  String _query = '';
  _Place? _selected;
  Size _viewport = Size.zero;
  bool _cameraReady = false;

  double _startScale = 1;
  Offset _startFocal = Offset.zero;
  Offset _startTranslation = Offset.zero;

  double _flightFromScale = 1;
  double _flightToScale = 1;
  Offset _flightFromTranslation = Offset.zero;
  Offset _flightToTranslation = Offset.zero;

  List<_Place> get _filtered {
    final String query = _query.trim().toLowerCase();
    return _places.where((_Place place) {
      final bool matchesCategory =
          _category == 'همه' || place.category == _category;
      final bool matchesSearch = query.isEmpty ||
          place.name.toLowerCase().contains(query) ||
          place.neighbourhood.toLowerCase().contains(query) ||
          place.category.toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  /// Smallest scale at which the drawn city still covers the whole screen,
  /// so no blank area can ever appear at the edges.
  double get _minimumScale {
    if (_viewport.isEmpty) return 1;
    return math.max(
      _viewport.width / _mapSize.width,
      _viewport.height / _mapSize.height,
    );
  }

  double get _maximumScale => _minimumScale * 3;

  double get _currentScale => _transform.value.getMaxScaleOnAxis();

  Offset get _currentTranslation => Offset(
        _transform.value.storage[12],
        _transform.value.storage[13],
      );

  @override
  void initState() {
    super.initState();
    _selected = _placeNamed(widget.initialPlaceName) ?? _places.first;
    _flight = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addListener(_updateFlight);
  }

  @override
  void didUpdateWidget(PlacesMapPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialPlaceName != oldWidget.initialPlaceName) {
      final _Place? place = _placeNamed(widget.initialPlaceName);
      if (place != null) {
        _selected = place;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusPlace(place);
        });
      }
    }
  }

  @override
  void dispose() {
    _flight.dispose();
    _transform.dispose();
    _searchController.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  _Place? _placeNamed(String? name) {
    if (name == null) return null;
    for (final _Place place in _places) {
      if (place.name == name) return place;
    }
    return null;
  }

  Offset _clampTranslation(double scale, Offset translation) {
    final double scaledWidth = _mapSize.width * scale;
    final double scaledHeight = _mapSize.height * scale;
    final double tx = scaledWidth <= _viewport.width
        ? (_viewport.width - scaledWidth) / 2
        : translation.dx.clamp(_viewport.width - scaledWidth, 0.0);
    final double ty = scaledHeight <= _viewport.height
        ? (_viewport.height - scaledHeight) / 2
        : translation.dy.clamp(_viewport.height - scaledHeight, 0.0);
    return Offset(tx, ty);
  }

  void _setCamera(double scale, Offset translation) {
    if (_viewport.isEmpty) return;
    final double clampedScale = scale.clamp(_minimumScale, _maximumScale);
    final Offset clamped = _clampTranslation(clampedScale, translation);
    _transform.value = Matrix4.identity()
      ..translate(clamped.dx, clamped.dy)
      ..scale(clampedScale);
  }

  void _clampCamera() {
    if (_viewport.isEmpty) return;
    _setCamera(_currentScale, _currentTranslation);
  }

  void _handleViewport(Size size) {
    if (size == _viewport || size.isEmpty) return;
    _viewport = size;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_cameraReady) {
        _cameraReady = true;
        final _Place? place = _selected;
        if (place != null) {
          _focusPlace(place, animate: false);
        } else {
          _clampCamera();
        }
      } else {
        _clampCamera();
      }
    });
  }

  Offset _localToMap(Offset local) {
    final Matrix4 inverse = Matrix4.inverted(_transform.value);
    return MatrixUtils.transformPoint(inverse, local);
  }

  void _select(_Place place) {
    setState(() => _selected = place);
    _focusPlace(place);
  }

  void _focusPlace(_Place place, {bool animate = true}) {
    if (_viewport.isEmpty) return;
    final double desiredScale = math.max(1.0, _minimumScale);
    final double scale = _currentScale.clamp(
      _minimumScale,
      math.max(desiredScale, _minimumScale * 2.2),
    );
    final Offset target = Offset(
      place.position.dx * _mapSize.width,
      place.position.dy * _mapSize.height,
    );
    // Centre the place in the free area: right of the category rail and
    // above the bottom card.
    final Offset centre = Offset(
      _viewport.width / 2 + 28,
      _viewport.height / 2 - 64,
    );
    final Offset translation = centre - target * scale;
    if (animate) {
      _animateCamera(scale, translation);
    } else {
      _setCamera(scale, translation);
    }
  }

  void _animateCamera(double scale, Offset translation) {
    _flightFromScale = _currentScale;
    _flightFromTranslation = _currentTranslation;
    _flightToScale = scale.clamp(_minimumScale, _maximumScale);
    _flightToTranslation = _clampTranslation(_flightToScale, translation);
    _flight.forward(from: 0);
  }

  void _updateFlight() {
    final double t = Curves.easeOutCubic.transform(_flight.value);
    final double scale =
        _flightFromScale + (_flightToScale - _flightFromScale) * t;
    final Offset translation = Offset.lerp(
      _flightFromTranslation,
      _flightToTranslation,
      t,
    )!;
    _setCamera(scale, translation);
  }

  void _beginScale(ScaleStartDetails details) {
    _flight.stop();
    _startScale = _currentScale;
    _startFocal = details.localFocalPoint;
    _startTranslation = _currentTranslation;
  }

  void _updateScale(ScaleUpdateDetails details) {
    if (_viewport.isEmpty || _startScale <= 0) return;
    final double scale =
        (_startScale * details.scale).clamp(_minimumScale, _maximumScale);
    final Offset focal = details.localFocalPoint;
    final Offset translation = _startTranslation +
        (focal - _startFocal) +
        (_startFocal - _startTranslation) * (1 - scale / _startScale);
    _setCamera(scale, translation);
  }

  void _handleWheel(PointerSignalEvent event) {
    if (event is! PointerScrollEvent || _viewport.isEmpty) return;
    _flight.stop();
    final Offset focal = event.localPosition;
    final double oldScale = _currentScale;
    final double scale = (oldScale * (event.scrollDelta.dy < 0 ? 1.12 : 0.89))
        .clamp(_minimumScale, _maximumScale);
    final Offset mapPoint = (focal - _currentTranslation) / oldScale;
    _setCamera(scale, focal - mapPoint * scale);
  }

  void _handleTap(TapUpDetails details) {
    final Offset mapPoint = _localToMap(details.localPosition);
    final double tapRadius = 46 / _currentScale;
    for (final _Place place in _filtered.reversed) {
      final Offset pin = Offset(
        place.position.dx * _mapSize.width,
        place.position.dy * _mapSize.height,
      );
      if ((pin - mapPoint).distance < tapRadius) {
        _select(place);
        return;
      }
    }
  }

  void _showRouteNotice() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('مسیریابی در نسخهٔ نمایشی در دسترس نیست.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<_Place> visiblePlaces = _filtered;
    final double top = MediaQuery.of(context).padding.top + 12;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: const Color(0xFFE8E3DA),
        body: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            _handleViewport(
              Size(constraints.maxWidth, constraints.maxHeight),
            );
            return Stack(
              children: <Widget>[
                Positioned.fill(
                  child: Listener(
                    onPointerSignal: _handleWheel,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onScaleStart: _beginScale,
                      onScaleUpdate: _updateScale,
                      onTapUp: _handleTap,
                      child: AnimatedBuilder(
                        animation: _transform,
                        builder: (BuildContext context, Widget? child) {
                          return Transform(
                            transform: _transform.value,
                            child: CustomPaint(
                              size: _mapSize,
                              painter: _CityPainter(
                                places: visiblePlaces,
                                selected: _selected,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: top,
                  right: 14,
                  child: _roundButton(
                    icon: Icons.arrow_forward_rounded,
                    onPressed: widget.onBack,
                  ),
                ),
                Positioned(
                  top: top,
                  right: 68,
                  left: 68,
                  child: _searchBox(),
                ),
                Positioned(
                  top: top + 66,
                  left: 12,
                  bottom: _selected == null
                      ? _navigationSpace
                      : _navigationSpace + 144,
                  child: _categoryRail(),
                ),
                if (visiblePlaces.isEmpty)
                  Positioned(
                    top: top + 140,
                    left: 76,
                    right: 18,
                    child: _emptyMessage(),
                  ),
                if (_selected != null)
                  Positioned(
                    left: 12,
                    right: 12,
                    bottom: _navigationSpace,
                    child: _placeCard(_selected!),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _roundButton({
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return Material(
      color: Ui.white,
      shape: const CircleBorder(),
      elevation: 4,
      child: IconButton(
        tooltip: 'بازگشت',
        onPressed: onPressed,
        icon: Icon(icon, color: Ui.ink, textDirection: TextDirection.ltr),
      ),
    );
  }

  Widget _searchBox() {
    return Material(
      color: Ui.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 48,
        child: TextField(
          controller: _searchController,
          focusNode: _searchFocus,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            color: Ui.ink,
            fontSize: 13,
          ),
          onChanged: (String value) => setState(() {
            _query = value;
            if (_selected != null && !_filtered.contains(_selected)) {
              _selected = null;
            }
          }),
          decoration: InputDecoration(
            hintText: 'جست‌وجوی مکان یا محله',
            hintStyle: TextStyle(
              fontFamily: 'Vazirmatn',
              color: Ui.muted,
              fontSize: 13,
            ),
            prefixIcon: Icon(Icons.search_rounded, color: Ui.ruby),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                      });
                    },
                    icon: Icon(Icons.close_rounded, color: Ui.muted),
                  ),
            border: InputBorder.none,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          ),
        ),
      ),
    );
  }

  Widget _categoryRail() {
    return Material(
      color: Ui.white,
      elevation: 5,
      borderRadius: BorderRadius.circular(22),
      child: SizedBox(
        width: 54,
        child: ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: _categories.length,
          itemBuilder: (BuildContext context, int index) {
            final bool selected = _category == _categories[index];
            return Tooltip(
              message: _categories[index],
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() {
                      _category = _categories[index];
                      if (_filtered.isNotEmpty) {
                        _selected = _filtered.first;
                      } else {
                        _selected = null;
                      }
                    });
                    final _Place? place = _selected;
                    if (place != null) _focusPlace(place);
                  },
                  icon: Icon(
                    _categoryIcons[index],
                    size: 21,
                    color: selected ? Ui.white : Ui.ruby,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor:
                        selected ? Ui.primary : Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _emptyMessage() {
    return Material(
      color: Ui.white,
      elevation: 4,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          'در این دسته‌بندی مکانی پیدا نشد.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            color: Ui.ink,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  Widget _placeCard(_Place place) {
    return Material(
      color: Ui.white,
      elevation: 8,
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: Image.asset(
                place.asset,
                width: 72,
                height: 82,
                fit: BoxFit.cover,
                errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                ) {
                  return Container(
                    width: 72,
                    height: 82,
                    color: Ui.soft,
                    child: Icon(place.icon, color: Ui.ruby, size: 30),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    place.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: Ui.ink,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${place.category} • ${place.neighbourhood}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Vazirmatn',
                      color: Ui.muted,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 10,
                    runSpacing: 2,
                    children: <Widget>[
                      _detail(Icons.star_rounded, place.rating),
                      _detail(Icons.near_me_outlined, place.distance),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: Ui.primary,
                              foregroundColor: Colors.white,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              textStyle: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 11,
                              ),
                            ),
                            onPressed: () => widget.onOpenPlace(place.name),
                            child: const Text(
                              'مشاهده مکان',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: SizedBox(
                          height: 34,
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Ui.primary,
                              side: BorderSide(color: Ui.primary),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              textStyle: const TextStyle(
                                fontFamily: 'Vazirmatn',
                                fontSize: 11,
                              ),
                            ),
                            onPressed: _showRouteNotice,
                            child: const Text(
                              'مسیریابی',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              visualDensity: VisualDensity.compact,
              onPressed: () => setState(() => _selected = null),
              icon: Icon(Icons.close_rounded, color: Ui.muted, size: 19),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detail(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 14, color: Ui.ruby),
        const SizedBox(width: 3),
        Text(
          text,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            color: Ui.ink,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class _CityPainter extends CustomPainter {
  const _CityPainter({required this.places, required this.selected});

  final List<_Place> places;
  final _Place? selected;

  static const Color _land = Color(0xFFE9E3D8);
  static const Color _road = Color(0xFFFFF9EF);
  static const Color _block = Color(0xFFD7D0C6);
  static const Color _water = Color(0xFFAFC9D0);
  static const Color _green = Color(0xFFBDD0AC);
  static const Color _rose = Color(0xFFD94876);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _land);

    final Paint waterPaint = Paint()..color = _water;
    final Path river = Path()
      ..moveTo(size.width * 0.87, 0)
      ..cubicTo(
        size.width * 0.80,
        size.height * 0.20,
        size.width * 0.99,
        size.height * 0.37,
        size.width * 0.88,
        size.height * 0.54,
      )
      ..cubicTo(
        size.width * 0.78,
        size.height * 0.73,
        size.width * 0.96,
        size.height * 0.83,
        size.width * 0.86,
        size.height,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..close();
    canvas.drawPath(river, waterPaint);

    _drawParks(canvas, size);
    _drawBlocks(canvas, size);
    _drawRoads(canvas, size);
    _drawHighways(canvas, size);
    _drawDistrictLabels(canvas, size);
    _drawPins(canvas, size);
  }

  void _drawParks(Canvas canvas, Size size) {
    final Paint park = Paint()..color = _green;
    final List<Rect> parks = <Rect>[
      Rect.fromLTWH(size.width * .10, size.height * .53, 155, 100),
      Rect.fromLTWH(size.width * .49, size.height * .11, 140, 82),
      Rect.fromLTWH(size.width * .54, size.height * .79, 160, 92),
      Rect.fromLTWH(size.width * .13, size.height * .82, 115, 78),
    ];
    for (final Rect rect in parks) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(23)),
        park,
      );
      final Paint tree = Paint()..color = const Color(0xFF9DB98D);
      for (int i = 0; i < 7; i++) {
        final Offset p = Offset(
          rect.left + 15 + (i * 37) % math.max(1, rect.width.toInt() - 20),
          rect.top + 14 + (i * 29) % math.max(1, rect.height.toInt() - 20),
        );
        canvas.drawCircle(p, 4, tree);
      }
    }
  }

  void _drawBlocks(Canvas canvas, Size size) {
    final Paint building = Paint()..color = _block;
    final Paint roof = Paint()..color = const Color(0xFFE1DBD1);
    for (int row = 0; row < 10; row++) {
      for (int col = 0; col < 12; col++) {
        final double x = col * 92.0 + 18;
        final double y = row * 92.0 + 20;
        final Rect rect = Rect.fromLTWH(x, y, 66, 56);
        if (rect.right > size.width * .84 ||
            rect.bottom > size.height ||
            (x < 300 && y > 490 && y < 640) ||
            (x > 560 && y < 230) ||
            (x > 580 && y > 760)) {
          continue;
        }
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(5)),
          building,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 7, y + 7, 17, 12),
          roof,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 33, y + 7, 23, 12),
          roof,
        );
        canvas.drawRect(
          Rect.fromLTWH(x + 7, y + 29, 50, 17),
          roof,
        );
      }
    }
  }

  void _drawRoads(Canvas canvas, Size size) {
    final Paint road = Paint()
      ..color = _road
      ..strokeWidth = 9
      ..style = PaintingStyle.stroke;
    final Paint fineRoad = Paint()
      ..color = const Color(0xFFF7F0E5)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    for (int i = 0; i <= 12; i++) {
      final double x = i * 92.0 + 8;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), road);
      canvas.drawLine(Offset(x + 20, 0), Offset(x + 20, size.height), fineRoad);
    }
    for (int i = 0; i <= 10; i++) {
      final double y = i * 92.0 + 10;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), road);
      canvas.drawLine(Offset(0, y + 20), Offset(size.width, y + 20), fineRoad);
    }

    final Path bridge = Path()
      ..moveTo(size.width * .58, size.height * .51)
      ..lineTo(size.width * .97, size.height * .51);
    canvas.drawPath(
      bridge,
      Paint()
        ..color = const Color(0xFFCEC6BA)
        ..strokeWidth = 22
        ..style = PaintingStyle.stroke,
    );
    canvas.drawPath(bridge, road);
  }

  void _drawHighways(Canvas canvas, Size size) {
    final Path highway = Path()
      ..moveTo(-20, size.height * .39)
      ..cubicTo(
        size.width * .22,
        size.height * .33,
        size.width * .28,
        size.height * .51,
        size.width * .51,
        size.height * .48,
      )
      ..cubicTo(
        size.width * .68,
        size.height * .46,
        size.width * .67,
        size.height * .62,
        size.width * .91,
        size.height * .59,
      );
    final Paint under = Paint()
      ..color = const Color(0xFFC8C0B6)
      ..strokeWidth = 24
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final Paint top = Paint()
      ..color = const Color(0xFFF5EBDD)
      ..strokeWidth = 15
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    canvas.drawPath(highway, under);
    canvas.drawPath(highway, top);

    final Paint dash = Paint()
      ..color = const Color(0xFFD6C8B7)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    for (int i = 0; i < 5; i++) {
      final double y = size.height * (.37 + i * .045);
      canvas.drawArc(
        Rect.fromLTWH(size.width * .44, y - 32, 155, 125),
        math.pi,
        math.pi * .9,
        false,
        dash,
      );
    }
  }

  void _drawDistrictLabels(Canvas canvas, Size size) {
    _label(canvas, 'سعادت‌آباد', Offset(size.width * .20, size.height * .24));
    _label(canvas, 'ونک', Offset(size.width * .61, size.height * .34));
    _label(canvas, 'ولیعصر', Offset(size.width * .30, size.height * .77));
    _label(canvas, 'تجریش', Offset(size.width * .69, size.height * .14));
    _label(canvas, 'تهران', Offset(size.width * .45, size.height * .56));
  }

  void _label(Canvas canvas, String text, Offset center) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Vazirmatn',
          color: Color(0x8848263D),
          fontSize: 22,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, 0));
  }

  void _pinLabel(Canvas canvas, String text, Offset center) {
    final TextPainter painter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(
          fontFamily: 'Vazirmatn',
          color: Color(0xFF48263D),
          fontSize: 15,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.rtl,
    )..layout();
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  void _drawPins(Canvas canvas, Size size) {
    for (final _Place place in places) {
      final Offset point = Offset(
        place.position.dx * size.width,
        place.position.dy * size.height,
      );
      final bool isSelected = place == selected;
      if (isSelected) {
        final Rect bubble = Rect.fromCenter(
          center: point.translate(0, -40),
          width: 118,
          height: 34,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(bubble, const Radius.circular(17)),
          Paint()..color = Colors.white,
        );
        _pinLabel(canvas, place.name, bubble.center);
        canvas.drawLine(
          point.translate(0, -22),
          point.translate(0, -8),
          Paint()
            ..color = _rose
            ..strokeWidth = 2,
        );
      }

      final double radius = isSelected ? 24 : 18;
      final Paint shadow = Paint()
        ..color = const Color(0x33000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
      canvas.drawCircle(point.translate(0, 3), radius, shadow);

      final Path pin = Path()
        ..moveTo(point.dx, point.dy + radius + 9)
        ..quadraticBezierTo(
          point.dx - radius * .68,
          point.dy + radius * .2,
          point.dx - radius * .68,
          point.dy,
        )
        ..arcToPoint(
          Offset(point.dx + radius * .68, point.dy),
          radius: Radius.circular(radius * .68),
          clockwise: false,
        )
        ..quadraticBezierTo(
          point.dx + radius * .68,
          point.dy + radius * .2,
          point.dx,
          point.dy + radius + 9,
        )
        ..close();
      canvas.drawPath(pin, Paint()..color = _rose);
      canvas.drawCircle(
        point,
        radius * .66,
        Paint()..color = Colors.white,
      );

      final IconData icon = isSelected ? Icons.favorite_rounded : place.icon;
      final TextPainter iconPainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(icon.codePoint),
          style: TextStyle(
            fontFamily: icon.fontFamily,
            package: icon.fontPackage,
            fontSize: radius * .92,
            color: _rose,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      iconPainter.paint(
        canvas,
        point - Offset(iconPainter.width / 2, iconPainter.height / 2),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CityPainter oldDelegate) =>
      oldDelegate.places != places || oldDelegate.selected != selected;
}
