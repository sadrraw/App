import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';

// Demo build: the diary lives in memory only. With the backend, this shared
// diary syncs between both partners, who can both view and edit the same pages.

const Color _red = Color(0xFFD9364F);
const double _fixedBlocks = 290;
const List<String> _sceneNames = ['کافه', 'پارک', 'دریا', 'سینما', 'هدیه', 'خانه'];
const List<String> _typeNames = ['عکس', 'متن', 'صدا', 'مکان', 'برچسب', 'نقاشی'];
const List<IconData> _typeIcons = [
  Icons.image_outlined,
  Icons.edit_outlined,
  Icons.mic_none_rounded,
  Icons.location_on_outlined,
  Icons.favorite_border_rounded,
  Icons.brush_outlined,
];
const int _stickerCount = 8;

String _fa(Object value) => value.toString().replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
    );

String _clock(int seconds) =>
    _fa('${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}');

void _pop(BuildContext context, [Object? result]) {
  final route = ModalRoute.of(context);
  if (route == null || !route.isCurrent) return;
  FocusManager.instance.primaryFocus?.unfocus();
  Navigator.of(context).pop(result);
}

class _Stroke {
  _Stroke(this.color, this.width, this.points);
  final Color color;
  final double width; // relative to the canvas width
  final List<Offset> points; // normalized 0..1
  _Stroke copy() => _Stroke(color, width, List<Offset>.of(points));
}

class _Drawing {
  _Drawing(this.strokes, this.aspect);
  final List<_Stroke> strokes;
  final double aspect;
}

class _Memory {
  _Memory({
    required this.id,
    required this.date,
    this.title = '',
    this.body = '',
    this.place = '',
    this.scene,
    this.voice = 0,
    List<int>? stickers,
  }) : stickers = stickers ?? <int>[];

  final int id;
  final String date;
  String title;
  String body;
  String place;
  int? scene;
  int voice;
  final List<int> stickers;
  List<_Stroke> strokes = <_Stroke>[];
  double aspect = 1.2;
}

List<_Memory> _seed() => <_Memory>[
      _Memory(id: 1, title: 'اولین پیام', date: '۳ فروردین', body: 'یک سلام ساده که تا نیمه‌شب ادامه پیدا کرد و شد شروع قشنگ‌ترین قصه‌مون.', stickers: [3]),
      _Memory(id: 2, title: 'قهوه و حرف‌های طولانی', date: '۲۰ فروردین', body: 'قهوه سرد شد ولی حرف‌هامون تموم نشد.', scene: 0, voice: 52),
      _Memory(id: 3, title: 'اولین قرارمون', date: '۱۲ اردیبهشت', body: 'روزی که همه‌چیز شروع شد...', place: 'کافه بهار', scene: 0, voice: 24, stickers: [0, 1, 2]),
      _Memory(id: 4, title: 'پیاده‌روی پارک', date: '۲۵ اردیبهشت', body: 'زیر درخت‌ها آروم قدم زدیم.', place: 'پارک ملت', scene: 1, stickers: [2]),
      _Memory(id: 5, title: 'سینما و پاپ‌کورن', date: '۸ خرداد', body: 'فیلم یادم نیست، خنده‌هات یادمه.', scene: 3, stickers: [5, 1]),
      _Memory(id: 6, title: 'سفر کوتاه', date: '۲۱ تیر', body: 'یک جاده، یک آهنگ و کلی ذوق.', place: 'رامسر', scene: 2, voice: 18),
      _Memory(id: 7, title: 'تولدت مبارک', date: '۵ مرداد', body: 'آرزوی تو رو من هم آرزو کردم.', scene: 4, stickers: [7, 0, 3]),
      _Memory(id: 8, title: 'باران و چتر مشترک', date: '۱۴ مهر', body: 'چتر کوچک بود و همین بهترین قسمتش بود.', voice: 41, stickers: [4]),
      _Memory(id: 9, title: 'آشپزی دونفره', date: '۲ آبان', body: 'غذا کمی سوخت، ولی خوشمزه‌ترین شام بود.', scene: 5, stickers: [6]),
      _Memory(id: 10, title: 'غروب کنار دریا', date: '۱۹ آذر', body: 'تا آخرین نور خورشید کنارت موندم.', place: 'ساحل انزلی', scene: 2),
      _Memory(id: 11, title: 'هدیه کوچک', date: '۱۰ دی', body: 'یک جعبه کوچک و یک لبخند بزرگ.', scene: 4, voice: 9, stickers: [0]),
      _Memory(id: 12, title: 'یک سال با هم', date: '۱۲ اردیبهشت', body: 'یک سال گذشت و هنوز همون ذوق اول.', place: 'کافه بهار', scene: 5, voice: 33, stickers: [4, 0, 1]),
    ];

class MemoriesPage extends StatefulWidget {
  const MemoriesPage({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  State<MemoriesPage> createState() => _MemoriesPageState();
}

class _MemoriesPageState extends State<MemoriesPage> {
  final List<_Memory> _pages = _seed();
  int _index = 2;
  late final PageController _controller;
  late int _nextId;
  bool _busy = false;

  Timer? _playTimer;
  int? _playId;
  int _playMs = 0;
  bool _paused = false;
  bool _painted = false;
  int _misses = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(initialPage: _index);
    _nextId = _pages.length + 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Only playback stops when the page is hidden; diary state is kept.
    if (!TickerMode.of(context)) _resetPlayback();
  }

  @override
  void dispose() {
    _playTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- playback

  void _resetPlayback() {
    _playTimer?.cancel();
    _playTimer = null;
    _playId = null;
    _playMs = 0;
    _paused = false;
  }

  void _stopPlayback() {
    if (_playId != null && mounted) setState(_resetPlayback);
  }

  // Demo progress only. Real audio playback arrives with the backend.
  void _togglePlay(_Memory m) {
    if (_playId == m.id) {
      setState(() => _paused = !_paused);
      return;
    }
    setState(() {
      _resetPlayback();
      _playId = m.id;
      _painted = true;
      _misses = 0;
    });
    _playTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      // A hidden page is not painted, so playback stops after leaving it.
      _misses = _painted ? 0 : _misses + 1;
      _painted = false;
      if (_misses > 5) {
        _stopPlayback();
        return;
      }
      setState(() {
        if (!_paused) _playMs += 100;
        if (_playMs >= m.voice * 1000) _resetPlayback();
      });
    });
  }

  // ---------------------------------------------------------------- paging

  void _onPageChanged(int value) {
    if (_pages.isEmpty) return;
    final target = value.clamp(0, _pages.length - 1).toInt();
    if (target == _index) return;
    setState(() {
      _resetPlayback();
      _index = target;
    });
  }

  void _scrubTo(int value) {
    if (_pages.isEmpty) return;
    final target = value.clamp(0, _pages.length - 1).toInt();
    if (target == _index) return;
    setState(() {
      _resetPlayback();
      _index = target;
    });
    if (_controller.hasClients) _controller.jumpToPage(target);
  }

  void _jumpAfterFrame() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_controller.hasClients || _pages.isEmpty) return;
      _controller.jumpToPage(_index.clamp(0, _pages.length - 1).toInt());
    });
  }

  // ---------------------------------------------------------------- actions

  Future<void> _guard(Future<void> Function() action) async {
    if (_busy || !mounted) return;
    _busy = true;
    _stopPlayback();
    try {
      await action();
    } finally {
      _busy = false;
    }
  }

  Future<T?> _sheet<T>(Widget child, {bool drag = true}) {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      useRootNavigator: true,
      enableDrag: drag,
      backgroundColor: Colors.transparent,
      builder: (_) => child,
    );
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  Future<void> _runEditor(int type, _Memory m) async {
    if (!mounted) return;
    if (type == 0) {
      final result = await _sheet<int>(_PhotoSheet(current: m.scene));
      if (!mounted || result == null) return;
      setState(() => m.scene = result < 0 ? null : result);
    } else if (type == 1) {
      final result = await _sheet<List<String>>(
        _TextSheet(title: m.title, body: m.body),
        drag: false,
      );
      if (!mounted || result == null) return;
      setState(() {
        m.title = _fa(result[0]);
        m.body = _fa(result[1]);
      });
    } else if (type == 2) {
      final result = await _sheet<int>(_VoiceSheet(seconds: m.voice));
      if (!mounted || result == null) return;
      setState(() => m.voice = result);
    } else if (type == 3) {
      final result = await _sheet<String>(_PlaceSheet(place: m.place), drag: false);
      if (!mounted || result == null) return;
      setState(() => m.place = _fa(result));
    } else if (type == 4) {
      await _sheet<void>(_StickerSheet(memory: m, onChanged: _refresh));
    } else {
      final result = await _sheet<_Drawing>(
        _DrawSheet(strokes: m.strokes),
        drag: false,
      );
      if (!mounted || result == null) return;
      setState(() {
        m.strokes = result.strokes;
        m.aspect = result.aspect;
      });
    }
  }

  _Memory _createPage() {
    final m = _Memory(id: _nextId++, date: 'امروز');
    setState(() {
      _pages.add(m);
      _index = _pages.length - 1;
    });
    _jumpAfterFrame();
    return m;
  }

  void _chip(int type) {
    _guard(() async {
      final m = _pages.isEmpty
          ? _createPage()
          : _pages[_index.clamp(0, _pages.length - 1).toInt()];
      await _runEditor(type, m);
    });
  }

  void _addMemory() {
    _guard(() async {
      final type = await _sheet<int>(const _AddSheet());
      if (type == null || !mounted) return;
      await _runEditor(type, _createPage());
    });
  }

  void _openViewer(_Memory m) {
    final scene = m.scene;
    if (scene == null) return;
    _guard(() async {
      await showDialog<void>(
        context: context,
        builder: (_) => _PhotoViewer(
          scene: scene,
          title: m.title.isEmpty ? 'خاطره تازه' : m.title,
        ),
      );
    });
  }

  void _openMenu() {
    _guard(() async {
      if (_pages.isEmpty) return;
      final m = _pages[_index.clamp(0, _pages.length - 1).toInt()];
      final wanted = await _sheet<bool>(
        _MenuSheet(title: 'صفحه ${_fa(_index + 1)} از ${_fa(_pages.length)}'),
      );
      if (wanted != true || !mounted) return;
      if (_pages.length <= 1) {
        _snack('آخرین صفحه دفتر را نمی‌شود حذف کرد');
        return;
      }
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (_) => const _DeleteDialog(),
      );
      if (confirmed != true || !mounted) return;
      final at = _pages.indexOf(m);
      if (at < 0 || _pages.length <= 1) return;
      setState(() {
        _pages.removeAt(at);
        _index = math.min(at, _pages.length - 1);
      });
      _jumpAfterFrame();
    });
  }

  void _snack(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null || Scaffold.maybeOf(context) == null) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 80),
      duration: const Duration(seconds: 2),
      backgroundColor: Ui.ink,
      content: Text(message, textAlign: TextAlign.center),
    ));
  }

  // ---------------------------------------------------------------- layout

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final scaler = media.textScaler.clamp(maxScaleFactor: 1.3);
    final double ts = math.max(1.0, scaler.scale(14) / 14);
    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: MediaQuery(
          data: media.copyWith(textScaler: scaler),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: IgnorePointer(child: CustomPaint(painter: _BackdropPainter())),
              ),
              LayoutBuilder(builder: (context, box) {
                final double height = box.maxHeight.isFinite ? box.maxHeight : media.size.height;
                final double inner = math.max(0.0, height - 24);
                final double diary = (inner - _fixedBlocks).clamp(340.0, 400.0).toDouble();
                return SingleChildScrollView(
                  physics: const ClampingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: inner),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            _header(),
                            Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 36),
                                  child: SizedBox(
                                    height: diary,
                                    width: double.infinity,
                                    child: _diary(ts),
                                  ),
                                ),
                                Positioned(
                                  top: 0,
                                  left: 0,
                                  right: 0,
                                  child: IgnorePointer(child: Center(child: _profiles())),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            _scrubber(),
                            const SizedBox(height: 8),
                            _chips(),
                            const SizedBox(height: 10),
                          ],
                        ),
                        _addButton(),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          Positioned.fill(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 50),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('خاطره‌ها', style: Ui.hero.copyWith(fontSize: 25, height: 1.25)),
                        const SizedBox(width: 5),
                        Icon(Icons.favorite_rounded, size: 15, color: Ui.ruby),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text('دفتر خاطره‌های دونفره', style: Ui.note.copyWith(height: 1.4)),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 6,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                _stopPlayback();
                widget.onHome();
              },
              child: SizedBox(
                width: 44,
                height: 44,
                child: Center(
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Ui.white,
                      shape: BoxShape.circle,
                      border: Border.all(color: Ui.stroke),
                      boxShadow: [
                        BoxShadow(color: Ui.primary.withAlpha(25), blurRadius: 10, offset: const Offset(0, 4)),
                      ],
                    ),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      color: Ui.primary,
                      size: 26,
                      textDirection: TextDirection.ltr,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Both initials are replaced by the partners' real profile photos (or
  // ready-made avatars) when accounts are connected.
  Widget _profiles() {
    Widget avatar(String letter, List<Color> colors) {
      return Container(
        width: 58,
        height: 58,
        padding: const EdgeInsets.all(9),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(colors: colors, begin: Alignment.topRight, end: Alignment.bottomLeft),
          border: Border.all(color: Ui.white, width: 3),
          boxShadow: [BoxShadow(color: Ui.primary.withAlpha(45), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: FittedBox(
          child: Text(letter, style: TextStyle(color: Ui.white, fontWeight: FontWeight.w800, fontSize: 22)),
        ),
      );
    }

    return SizedBox(
      width: 106,
      height: 62,
      child: Stack(
        children: [
          Positioned(right: 0, top: 0, child: avatar('ش', [Ui.rose, Ui.primary])),
          Positioned(left: 0, top: 0, child: avatar('س', [Ui.blush, Ui.ruby])),
          Positioned(
            left: 41,
            bottom: 0,
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Ui.accent,
                border: Border.all(color: Ui.white, width: 2),
              ),
              child: Icon(Icons.favorite_rounded, size: 12, color: Ui.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _diary(double ts) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: Ui.pearl,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: Ui.stroke),
            boxShadow: [BoxShadow(color: Ui.primary.withAlpha(32), blurRadius: 18, offset: const Offset(0, 7))],
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(3),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: _pages.isEmpty
                ? Center(child: Text('هنوز خاطره‌ای نیست', style: Ui.title))
                : Directionality(
                    textDirection: TextDirection.rtl,
                    child: PageView.builder(
                      controller: _controller,
                      physics: const PageScrollPhysics(parent: ClampingScrollPhysics()),
                      itemCount: _pages.length,
                      onPageChanged: _onPageChanged,
                      itemBuilder: (context, i) => AnimatedBuilder(
                        animation: _controller,
                        child: _page(_pages[i], i, ts),
                        builder: (context, child) {
                          double delta = 0;
                          if (_controller.hasClients &&
                              _controller.position.hasPixels &&
                              _controller.position.hasContentDimensions) {
                            delta = ((_controller.page ?? i.toDouble()) - i).clamp(-1.0, 1.0).toDouble();
                          }
                          return Transform(
                            alignment: delta > 0 ? Alignment.centerRight : Alignment.centerLeft,
                            transform: Matrix4.identity()
                              ..setEntry(3, 2, 0.0012)
                              ..rotateY(delta * 0.4),
                            child: Transform.scale(scale: 1 - delta.abs() * 0.04, child: child),
                          );
                        },
                      ),
                    ),
                  ),
          ),
        ),
        Positioned(
          right: 3,
          bottom: 3,
          child: IgnorePointer(child: CustomPaint(size: const Size(28, 28), painter: _CurlPainter())),
        ),
        if (_pages.isNotEmpty)
          Positioned(
            left: 6,
            top: 6,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _openMenu,
              child: SizedBox(
                width: 34,
                height: 34,
                child: Icon(Icons.more_horiz_rounded, color: Ui.muted, size: 22),
              ),
            ),
          ),
      ],
    );
  }

  Widget _decor(IconData icon, double size, {double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(child: Icon(icon, size: size, color: Ui.rose)),
    );
  }

  Widget _page(_Memory m, int i, double ts) {
    return LayoutBuilder(builder: (context, box) {
      final double caption = 34 * ts;
      final double body = 42 * ts;
      final double number = 18 * ts;
      const double top = 31;
      const double bottom = 6;
      final double free = box.maxHeight - top - bottom - caption - body - number - 44 - 6;
      final double photo = math.max(0.0, math.min(free, (box.maxHeight + 6) * 0.46));
      return Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [Ui.white, Ui.pearl],
              ),
            ),
          ),
          CustomPaint(painter: _DashedBorderPainter()),
          if (m.strokes.isNotEmpty)
            IgnorePointer(child: CustomPaint(painter: _StrokePainter(m.strokes, m.aspect))),
          _decor(Icons.auto_awesome_rounded, 13, top: 13, right: 17),
          _decor(Icons.favorite_border_rounded, 15, top: 22, right: 42),
          _decor(Icons.local_florist_outlined, 14, bottom: 8, left: 13),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, top, 14, bottom),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (m.scene != null) ...[
                  SizedBox(height: photo, child: _photoArea(m, photo)),
                  const SizedBox(height: 4),
                  SizedBox(height: caption, child: _caption(m)),
                  SizedBox(
                    height: body,
                    child: Center(
                      child: Text(
                        _fa(m.body),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Ui.body.copyWith(fontSize: 14, height: 1.45),
                      ),
                    ),
                  ),
                ] else ...[
                  SizedBox(
                    height: caption,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 26),
                      child: _caption(m),
                    ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(height: photo + body, child: _textArea(m, photo + body, ts)),
                ],
                const Spacer(),
                SizedBox(
                  height: 44,
                  child: Row(
                    children: [
                      Expanded(
                        child: m.place.isEmpty
                            ? const SizedBox()
                            : Align(alignment: Alignment.centerRight, child: _placeChip(m.place)),
                      ),
                      if (m.voice > 0) ...[
                        const SizedBox(width: 8),
                        _VoiceBar(
                          width: 148,
                          seconds: m.voice,
                          elapsedMs: _playId == m.id ? _playMs : 0,
                          started: _playId == m.id,
                          playing: _playId == m.id && !_paused,
                          onToggle: () => _togglePlay(m),
                          onPaint: () {
                            if (_playId == m.id) _painted = true;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                SizedBox(
                  height: number,
                  child: Row(
                    children: [
                      const SizedBox(width: 26),
                      Icon(Icons.favorite_rounded, size: 10, color: Ui.rose),
                      const SizedBox(width: 4),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'صفحه ${_fa(i + 1)} از ${_fa(_pages.length)}',
                            style: Ui.note.copyWith(fontSize: 12, height: 1.3),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    });
  }

  Widget _caption(_Memory m) {
    final empty = m.title.isEmpty;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Flexible(
          child: CustomPaint(
            painter: _UnderlinePainter(),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                empty ? 'خاطره تازه' : _fa(m.title),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Ui.heading.copyWith(fontSize: 20, height: 1.3, color: empty ? Ui.muted : Ui.ink),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Icon(Icons.favorite_border_rounded, size: 12, color: Ui.ruby),
        const SizedBox(width: 4),
        Text(_fa(m.date), maxLines: 1, style: Ui.note.copyWith(height: 1.3)),
      ],
    );
  }

  Widget _placeChip(String place) {
    return Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Ui.light,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: Ui.stroke),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              _fa(place),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Ui.label.copyWith(height: 1.3),
            ),
          ),
          const SizedBox(width: 4),
          Icon(Icons.location_on_outlined, size: 16, color: Ui.primary),
        ],
      ),
    );
  }

  Widget _sticker(int kind, int slot) {
    return Transform.rotate(
      angle: slot.isEven ? 0.18 : -0.18,
      child: Container(
        width: 24,
        height: 24,
        decoration: BoxDecoration(
          color: Ui.light,
          shape: BoxShape.circle,
          border: Border.all(color: Ui.white, width: 1.5),
          boxShadow: [BoxShadow(color: Ui.primary.withAlpha(30), blurRadius: 5)],
        ),
        child: Center(child: _StickerGlyph(kind: kind, size: 15)),
      ),
    );
  }

  // Real uploaded photos replace these code-drawn scenes once the gallery and
  // backend are connected.
  Widget _photoArea(_Memory m, double height) {
    return LayoutBuilder(builder: (context, box) {
      final double width = box.maxWidth;
      final double ph = math.max(0.0, height - 10);
      final double pw = math.max(0.0, math.min(ph * 0.94, width - 100));
      final double side = (width - pw) / 2;
      final double inset = math.max(0.0, math.min(side - 42, 30.0));
      final double run = math.max(0.0, height - 24);
      const right = [true, false, true, false, true, false];
      const vertical = [0.06, 0.28, 0.42, 0.57, 0.80, 0.90];
      final horizontal = [0.0, inset, inset, 0.0, 2.0, inset];
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: 0,
            top: height * 0.3,
            width: math.max(0.0, side - 16),
            height: height * 0.5,
            child: IgnorePointer(child: CustomPaint(painter: _DoodlePainter())),
          ),
          Positioned(
            left: side,
            top: 5,
            width: pw,
            height: ph,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _openViewer(m),
              child: Transform.rotate(
                angle: -3 * math.pi / 180,
                child: Stack(
                  clipBehavior: Clip.none,
                  fit: StackFit.expand,
                  children: [
                    Container(
                      padding: const EdgeInsets.fromLTRB(6, 6, 6, 15),
                      decoration: BoxDecoration(
                        color: Ui.white,
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: [
                          BoxShadow(color: Ui.ink.withAlpha(30), blurRadius: 10, offset: const Offset(0, 5)),
                        ],
                      ),
                      child: _SceneArt(kind: m.scene ?? 0),
                    ),
                    Positioned(left: -14, top: 2, child: _tape(-0.65)),
                    Positioned(right: -14, top: 2, child: _tape(0.65)),
                  ],
                ),
              ),
            ),
          ),
          for (int s = 0; s < math.min(6, m.stickers.length); s++)
            Positioned(
              right: right[s] ? horizontal[s] : null,
              left: right[s] ? null : horizontal[s],
              top: run * vertical[s],
              child: IgnorePointer(child: _sticker(m.stickers[s], s)),
            ),
        ],
      );
    });
  }

  Widget _tape(double angle) {
    return IgnorePointer(
      child: Transform.rotate(
        angle: angle,
        child: Container(width: 44, height: 13, color: Ui.rose.withAlpha(165)),
      ),
    );
  }

  Widget _textArea(_Memory m, double height, double ts) {
    final double line = 15 * 1.8 * ts;
    final int lines = math.max(1, (height / line).floor());
    final double run = math.max(0.0, height - 24);
    const right = [true, false, true, false, true, false];
    const vertical = [0.02, 0.22, 0.42, 0.62, 0.82, 0.96];
    return Stack(
      children: [
        Positioned.fill(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28),
            child: CustomPaint(
              painter: _RuledPainter(line),
              child: m.body.isEmpty
                  ? Center(child: Icon(Icons.favorite_border_rounded, color: Ui.blush, size: 30))
                  : Align(
                      alignment: Alignment.topCenter,
                      child: Text(
                        _fa(m.body),
                        maxLines: lines,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: Ui.body.copyWith(fontSize: 15, height: 1.8),
                      ),
                    ),
            ),
          ),
        ),
        for (int s = 0; s < math.min(6, m.stickers.length); s++)
          Positioned(
            right: right[s] ? 1 : null,
            left: right[s] ? null : 1,
            top: run * vertical[s],
            child: IgnorePointer(child: _sticker(m.stickers[s], s)),
          ),
      ],
    );
  }

  Widget _scrubber() {
    return SizedBox(
      height: 62,
      child: Column(
        children: [
          SizedBox(
            height: 18,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text('جابه‌جایی سریع', style: Ui.note.copyWith(height: 1.3)),
            ),
          ),
          SizedBox(
            height: 44,
            child: LayoutBuilder(builder: (context, box) {
              final double width = box.maxWidth;
              const double pad = 22;
              final double span = math.max(1.0, width - pad * 2);
              final int count = _pages.length;
              final double x = width - pad - (count <= 1 ? 0.0 : span * _index / (count - 1));
              void seek(double dx) {
                if (count <= 1) return;
                final double t = ((width - pad - dx) / span).clamp(0.0, 1.0).toDouble();
                _scrubTo((t * (count - 1)).round());
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) => seek(d.localPosition.dx),
                onHorizontalDragStart: (d) => seek(d.localPosition.dx),
                onHorizontalDragUpdate: (d) => seek(d.localPosition.dx),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(painter: _RailPainter(count: count, index: _index, pad: pad)),
                    ),
                    if (count > 0)
                      Positioned(
                        left: x - 18,
                        top: 4,
                        width: 36,
                        height: 36,
                        child: Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: Ui.accent,
                            border: Border.all(color: Ui.white, width: 4),
                            boxShadow: [BoxShadow(color: Ui.primary.withAlpha(70), blurRadius: 8)],
                          ),
                          child: Icon(Icons.favorite_rounded, color: Ui.white, size: 15),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _chips() {
    return SizedBox(
      height: 52,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < _typeNames.length; i++) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: _Tile(icon: _typeIcons[i], label: _typeNames[i], onTap: () => _chip(i)),
            ),
          ],
        ],
      ),
    );
  }

  Widget _addButton() {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [BoxShadow(color: Ui.primary.withAlpha(60), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: _addMemory,
          child: Center(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('افزودن خاطره', style: Ui.button.copyWith(fontSize: 16)),
                  const SizedBox(width: 8),
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(Icons.favorite_rounded, color: Ui.white, size: 23),
                      Icon(Icons.add_rounded, color: Ui.primary, size: 14),
                    ],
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

// ------------------------------------------------------------------ widgets

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Ui.light,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Ui.stroke),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 20, color: Ui.primary),
            const SizedBox(height: 2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(label, maxLines: 1, style: Ui.label.copyWith(height: 1.3)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Button extends StatelessWidget {
  const _Button({required this.label, required this.onTap, this.primary = false, this.danger = false});
  final String label;
  final VoidCallback? onTap;
  final bool primary;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final filled = primary || danger;
    return Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: Container(
        height: 46,
        decoration: BoxDecoration(
          color: danger ? _red : (primary ? null : Ui.white),
          gradient: primary ? Ui.accent : null,
          borderRadius: BorderRadius.circular(23),
          border: filled ? null : Border.all(color: Ui.stroke),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(23),
            onTap: onTap,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(label, style: filled ? Ui.button : Ui.action),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _VoiceBar extends StatelessWidget {
  const _VoiceBar({
    required this.width,
    required this.seconds,
    required this.elapsedMs,
    required this.started,
    required this.playing,
    required this.onToggle,
    this.onPaint,
  });

  final double width;
  final int seconds;
  final int elapsedMs;
  final bool started;
  final bool playing;
  final VoidCallback onToggle;
  final VoidCallback? onPaint;

  @override
  Widget build(BuildContext context) {
    final double progress = seconds <= 0 ? 0.0 : (elapsedMs / (seconds * 1000)).clamp(0.0, 1.0).toDouble();
    return Container(
      width: width,
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: Ui.stroke),
      ),
      child: Row(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onToggle,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: Ui.accent),
              child: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Ui.white, size: 20),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: SizedBox(
              height: 22,
              child: CustomPaint(painter: _WavePainter(progress, started, onPaint)),
            ),
          ),
          const SizedBox(width: 5),
          SizedBox(
            width: 32,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                _clock(started ? elapsedMs ~/ 1000 : seconds),
                textDirection: TextDirection.ltr,
                style: Ui.label,
              ),
            ),
          ),
          const SizedBox(width: 3),
        ],
      ),
    );
  }
}

class _StickerGlyph extends StatelessWidget {
  const _StickerGlyph({required this.kind, required this.size});
  final int kind;
  final double size;

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.favorite_rounded,
      Icons.star_rounded,
      Icons.local_florist_rounded,
      Icons.auto_awesome_rounded,
      Icons.music_note_rounded,
      Icons.photo_camera_rounded,
      Icons.local_cafe_rounded,
    ];
    final color = kind.isEven ? Ui.primary : Ui.ruby;
    if (kind >= icons.length) {
      return CustomPaint(size: Size(size * 0.75, size), painter: _BalloonPainter(color));
    }
    return Icon(icons[kind], size: size, color: color);
  }
}

class _SceneArt extends StatelessWidget {
  const _SceneArt({required this.kind});
  final int kind;

  @override
  Widget build(BuildContext context) {
    const colors = [
      [Color(0xFFFBEAE6), Color(0xFFE9BFC2)],
      [Color(0xFFF0F5E9), Color(0xFFC9DCCB)],
      [Color(0xFFFCEAF0), Color(0xFFC8DAEC)],
      [Color(0xFFF0E6F4), Color(0xFFCDB9DA)],
      [Color(0xFFFFEDF3), Color(0xFFF2C2D2)],
      [Color(0xFFFFF3EA), Color(0xFFF1CBBB)],
    ];
    const icons = [
      Icons.local_cafe_rounded,
      Icons.park_rounded,
      Icons.sailing_rounded,
      Icons.movie_rounded,
      Icons.card_giftcard_rounded,
      Icons.home_rounded,
    ];
    final scene = kind.clamp(0, icons.length - 1).toInt();
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: colors[scene]),
        ),
        child: CustomPaint(
          painter: _ScenePainter(scene),
          child: Center(
            child: FractionallySizedBox(
              widthFactor: 0.48,
              heightFactor: 0.48,
              child: FittedBox(child: Icon(icons[scene], color: Ui.wine.withAlpha(185))),
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ sheets

class _SheetFrame extends StatefulWidget {
  const _SheetFrame({
    required this.title,
    required this.child,
    this.scroll = true,
    this.nodes = const <FocusNode>[],
    this.submitKey,
  });

  final String title;
  final Widget child;
  final bool scroll;
  final List<FocusNode> nodes;
  final GlobalKey? submitKey;

  @override
  State<_SheetFrame> createState() => _SheetFrameState();
}

class _SheetFrameState extends State<_SheetFrame> {
  double _inset = 0;

  @override
  void initState() {
    super.initState();
    for (final node in widget.nodes) {
      node.addListener(_reveal);
    }
  }

  @override
  void dispose() {
    for (final node in widget.nodes) {
      node.removeListener(_reveal);
    }
    super.dispose();
  }

  // Scrolls only as far as needed to keep the field and submit above the keyboard.
  void _reveal() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      for (final node in widget.nodes) {
        if (!node.hasFocus) continue;
        final submit = widget.submitKey?.currentContext;
        if (submit != null) {
          Scrollable.ensureVisible(submit, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
        }
        final field = node.context;
        if (field != null) {
          Scrollable.ensureVisible(field, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart);
        }
        break;
      }
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final double inset = media.viewInsets.bottom;
    if (inset != _inset) {
      _inset = inset;
      if (inset > 0) _reveal();
    }
    return MediaQuery(
      data: media.copyWith(textScaler: media.textScaler.clamp(maxScaleFactor: 1.3)),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Ui.white, Ui.pearl],
          ),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, inset > 0 ? inset + 12 : 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(color: Ui.soft, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                  SizedBox(
                    height: 48,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 46),
                            child: Center(
                              child: Text(widget.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: Ui.heading),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 0,
                          top: 2,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => _pop(context),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Icon(Icons.close_rounded, color: Ui.muted),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Flexible(
                    child: widget.scroll
                        ? SingleChildScrollView(
                            physics: const ClampingScrollPhysics(),
                            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
                            child: widget.child,
                          )
                        : widget.child,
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

InputDecoration _fieldDecoration(String hint, IconData icon) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: Ui.note,
    counterText: '',
    filled: true,
    fillColor: Ui.white,
    isDense: true,
    prefixIcon: Icon(icon, size: 20, color: Ui.primary),
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    enabledBorder: border(Ui.stroke),
    focusedBorder: border(Ui.primary),
  );
}

class _TextSheet extends StatefulWidget {
  const _TextSheet({required this.title, required this.body});
  final String title;
  final String body;

  @override
  State<_TextSheet> createState() => _TextSheetState();
}

class _TextSheetState extends State<_TextSheet> {
  late final TextEditingController _title = TextEditingController(text: widget.title);
  late final TextEditingController _body = TextEditingController(text: widget.body);
  final FocusNode _titleNode = FocusNode();
  final FocusNode _bodyNode = FocusNode();
  final GlobalKey _submit = GlobalKey();
  bool _error = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    _titleNode.dispose();
    _bodyNode.dispose();
    super.dispose();
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = true);
      return;
    }
    _pop(context, <String>[title, _body.text.trim()]);
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'متن',
      nodes: [_titleNode, _bodyNode],
      submitKey: _submit,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _title,
            focusNode: _titleNode,
            maxLength: 40,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            textInputAction: TextInputAction.next,
            style: Ui.body,
            scrollPadding: const EdgeInsets.all(8),
            decoration: _fieldDecoration('خاطره تازه', Icons.edit_outlined),
            onChanged: (value) {
              if (_error && value.trim().isNotEmpty) setState(() => _error = false);
            },
          ),
          if (_error)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('اول عنوان خاطره را بنویس', style: Ui.note.copyWith(color: _red)),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _body,
            focusNode: _bodyNode,
            maxLength: 180,
            minLines: 2,
            maxLines: 4,
            keyboardType: TextInputType.multiline,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            style: Ui.body,
            scrollPadding: const EdgeInsets.all(8),
            decoration: _fieldDecoration('متن خاطره', Icons.notes_rounded),
          ),
          const SizedBox(height: 10),
          Row(
            key: _submit,
            children: [
              Expanded(child: _Button(label: 'ثبت', primary: true, onTap: _save)),
              const SizedBox(width: 8),
              Expanded(child: _Button(label: 'انصراف', onTap: () => _pop(context))),
            ],
          ),
        ],
      ),
    );
  }
}

class _PlaceSheet extends StatefulWidget {
  const _PlaceSheet({required this.place});
  final String place;

  @override
  State<_PlaceSheet> createState() => _PlaceSheetState();
}

class _PlaceSheetState extends State<_PlaceSheet> {
  late final TextEditingController _place = TextEditingController(text: widget.place);
  final FocusNode _node = FocusNode();
  final GlobalKey _submit = GlobalKey();

  @override
  void dispose() {
    _place.dispose();
    _node.dispose();
    super.dispose();
  }

  void _save() => _pop(context, _place.text.trim());

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'مکان',
      nodes: [_node],
      submitKey: _submit,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _place,
            focusNode: _node,
            maxLength: 30,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.right,
            textInputAction: TextInputAction.done,
            style: Ui.body,
            scrollPadding: const EdgeInsets.all(8),
            decoration: _fieldDecoration('نام مکان', Icons.location_on_outlined),
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: 10),
          Row(
            key: _submit,
            children: [
              Expanded(child: _Button(label: 'ثبت', primary: true, onTap: _save)),
              const SizedBox(width: 8),
              Expanded(child: _Button(label: 'انصراف', onTap: () => _pop(context))),
            ],
          ),
        ],
      ),
    );
  }
}

// Demo scene picker. Real gallery/camera picking replaces this sheet later.
class _PhotoSheet extends StatelessWidget {
  const _PhotoSheet({required this.current});
  final int? current;

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'عکس',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(builder: (context, box) {
            final double width = (box.maxWidth - 20) / 3;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (int i = 0; i < _sceneNames.length; i++)
                  GestureDetector(
                    onTap: () => _pop(context, i),
                    child: Container(
                      width: width,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: Ui.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: current == i ? Ui.primary : Ui.stroke, width: current == i ? 2 : 1),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AspectRatio(aspectRatio: 1.1, child: _SceneArt(kind: i)),
                          SizedBox(
                            height: 24,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(_sceneNames[i], style: Ui.label),
                                  if (current == i) ...[
                                    const SizedBox(width: 4),
                                    Icon(Icons.check_circle_rounded, size: 14, color: Ui.primary),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          }),
          if (current != null) ...[
            const SizedBox(height: 10),
            _Button(label: 'حذف عکس', onTap: () => _pop(context, -1)),
          ],
        ],
      ),
    );
  }
}

// Demo recording only. Real microphone recording and playback arrive with
// device permissions and the backend.
class _VoiceSheet extends StatefulWidget {
  const _VoiceSheet({required this.seconds});
  final int seconds;

  @override
  State<_VoiceSheet> createState() => _VoiceSheetState();
}

class _VoiceSheetState extends State<_VoiceSheet> {
  Timer? _record;
  Timer? _play;
  int _recordMs = 0;
  int _playMs = 0;
  bool _recording = false;
  bool _started = false;
  bool _paused = false;

  @override
  void dispose() {
    _record?.cancel();
    _play?.cancel();
    super.dispose();
  }

  void _stopPreview() {
    _play?.cancel();
    _play = null;
    _playMs = 0;
    _started = false;
    _paused = false;
  }

  void _toggle() {
    if (_started) {
      setState(() => _paused = !_paused);
      return;
    }
    setState(() => _started = true);
    _play = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted || _paused) return;
      setState(() {
        _playMs += 100;
        if (_playMs >= widget.seconds * 1000) _stopPreview();
      });
    });
  }

  void _startRecording() {
    if (_recording) return;
    setState(() {
      _stopPreview();
      _recording = true;
      _recordMs = 0;
    });
    _record = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      setState(() => _recordMs += 100);
      if (_recordMs >= 60000) _finish();
    });
  }

  void _finish() {
    // Ignores the second tap of a double tap on the start button.
    if (_recordMs < 400) return;
    _record?.cancel();
    _pop(context, math.max(1, math.min(60, _recordMs ~/ 1000)));
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'صدا',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_recording) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(width: 12, height: 12, decoration: const BoxDecoration(color: _red, shape: BoxShape.circle)),
                const SizedBox(width: 10),
                Text(_clock(_recordMs ~/ 1000), textDirection: TextDirection.ltr, style: Ui.hero),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _Button(label: 'پایان و افزودن', primary: true, onTap: _finish)),
                const SizedBox(width: 8),
                Expanded(
                  child: _Button(
                    label: 'انصراف',
                    onTap: () {
                      _record?.cancel();
                      _pop(context);
                    },
                  ),
                ),
              ],
            ),
          ] else ...[
            if (widget.seconds > 0) ...[
              Center(
                child: _VoiceBar(
                  width: 220,
                  seconds: widget.seconds,
                  elapsedMs: _playMs,
                  started: _started,
                  playing: _started && !_paused,
                  onToggle: _toggle,
                ),
              ),
              const SizedBox(height: 12),
              _Button(label: 'حذف صدا', onTap: () => _pop(context, 0)),
              const SizedBox(height: 8),
            ],
            _Button(label: 'شروع ضبط', primary: true, onTap: _startRecording),
          ],
        ],
      ),
    );
  }
}

class _StickerSheet extends StatefulWidget {
  const _StickerSheet({required this.memory, required this.onChanged});
  final _Memory memory;
  final VoidCallback onChanged;

  @override
  State<_StickerSheet> createState() => _StickerSheetState();
}

class _StickerSheetState extends State<_StickerSheet> {
  bool _full = false;

  void _toggle(int kind) {
    final list = widget.memory.stickers;
    if (list.contains(kind)) {
      list.remove(kind);
      _full = false;
    } else if (list.length >= 6) {
      _full = true;
    } else {
      list.add(kind);
      _full = false;
    }
    setState(() {});
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'برچسب',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LayoutBuilder(builder: (context, box) {
            final double width = (box.maxWidth - 30) / 4;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (int i = 0; i < _stickerCount; i++)
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _toggle(i),
                    child: SizedBox(
                      width: width,
                      height: 60,
                      child: Center(
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: widget.memory.stickers.contains(i) ? Ui.blush : Ui.light,
                            border: Border.all(
                              color: widget.memory.stickers.contains(i) ? Ui.primary : Ui.stroke,
                              width: widget.memory.stickers.contains(i) ? 2 : 1,
                            ),
                          ),
                          child: Center(child: _StickerGlyph(kind: i, size: 27)),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          }),
          if (_full)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                'حداکثر ۶ برچسب روی هر صفحه جا می‌شود',
                textAlign: TextAlign.center,
                style: Ui.note.copyWith(color: _red),
              ),
            ),
        ],
      ),
    );
  }
}

class _DrawSheet extends StatefulWidget {
  const _DrawSheet({required this.strokes});
  final List<_Stroke> strokes;

  @override
  State<_DrawSheet> createState() => _DrawSheetState();
}

class _DrawSheetState extends State<_DrawSheet> {
  late final List<_Stroke> _strokes = widget.strokes.map((s) => s.copy()).toList();
  _Stroke? _active;
  int _color = 0;
  double _aspect = 1.2;

  Offset _normal(Offset p, Size size) => Offset(
        (p.dx / size.width).clamp(0.0, 1.0).toDouble(),
        (p.dy / size.height).clamp(0.0, 1.0).toDouble(),
      );

  @override
  Widget build(BuildContext context) {
    final colors = [Ui.primary, Ui.ruby, Ui.ink, Ui.rose];
    return _SheetFrame(
      title: 'نقاشی',
      scroll: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Flexible(
            child: SizedBox(
              height: 300,
              width: double.infinity,
              child: LayoutBuilder(builder: (context, box) {
                final size = Size(box.maxWidth, math.max(1.0, box.maxHeight));
                _aspect = size.width / size.height;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: (d) => setState(() {
                    _active = _Stroke(colors[_color], 4 / size.width, [_normal(d.localPosition, size)]);
                    _strokes.add(_active!);
                  }),
                  onPanUpdate: (d) => setState(() => _active?.points.add(_normal(d.localPosition, size))),
                  onPanEnd: (_) => _active = null,
                  onPanCancel: () => _active = null,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Ui.pearl,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: Ui.stroke),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: CustomPaint(size: size, painter: _StrokePainter(_strokes, null)),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < colors.length; i++)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => _color = i),
                  child: SizedBox(
                    width: 48,
                    height: 40,
                    child: Center(
                      child: Container(
                        width: 32,
                        height: 32,
                        padding: const EdgeInsets.all(3),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: _color == i ? colors[i] : Colors.transparent, width: 2),
                        ),
                        child: DecoratedBox(decoration: BoxDecoration(shape: BoxShape.circle, color: colors[i])),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Button(
                  label: 'برگردان',
                  onTap: _strokes.isEmpty
                      ? null
                      : () => setState(() {
                            _strokes.removeLast();
                            _active = null;
                          }),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _Button(
                  label: 'پاک کردن',
                  onTap: _strokes.isEmpty
                      ? null
                      : () => setState(() {
                            _strokes.clear();
                            _active = null;
                          }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _Button(
                  label: 'ثبت نقاشی',
                  primary: true,
                  onTap: () => _pop(context, _Drawing(_strokes, _aspect)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(child: _Button(label: 'انصراف', onTap: () => _pop(context))),
            ],
          ),
        ],
      ),
    );
  }
}

class _AddSheet extends StatelessWidget {
  const _AddSheet();

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: 'افزودن خاطره',
      child: LayoutBuilder(builder: (context, box) {
        final double width = (box.maxWidth - 20) / 3;
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (int i = 0; i < _typeNames.length; i++)
              SizedBox(
                width: width,
                height: 74,
                child: _Tile(icon: _typeIcons[i], label: _typeNames[i], onTap: () => _pop(context, i)),
              ),
          ],
        );
      }),
    );
  }
}

class _MenuSheet extends StatelessWidget {
  const _MenuSheet({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return _SheetFrame(
      title: title,
      child: _Button(label: 'حذف این صفحه', onTap: () => _pop(context, true)),
    );
  }
}

class _DeleteDialog extends StatelessWidget {
  const _DeleteDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Ui.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('این صفحه حذف شود؟', textAlign: TextAlign.center, style: Ui.heading),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _Button(label: 'حذف', danger: true, onTap: () => _pop(context, true))),
                  const SizedBox(width: 8),
                  Expanded(child: _Button(label: 'انصراف', onTap: () => _pop(context, false))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoViewer extends StatelessWidget {
  const _PhotoViewer({required this.scene, required this.title});
  final int scene;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 14),
          decoration: Ui.panel(),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _pop(context),
                    child: SizedBox(width: 44, height: 44, child: Icon(Icons.close_rounded, color: Ui.muted)),
                  ),
                ),
                AspectRatio(aspectRatio: 1, child: _SceneArt(kind: scene)),
                const SizedBox(height: 12),
                Text(
                  _fa(title),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: Ui.heading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ painters

Path _heartPath(Rect r) {
  final w = r.width;
  final h = r.height;
  return Path()
    ..moveTo(r.left + w / 2, r.top + h * 0.9)
    ..cubicTo(r.left - w * 0.15, r.top + h * 0.45, r.left + w * 0.12, r.top - h * 0.1, r.left + w / 2, r.top + h * 0.28)
    ..cubicTo(r.left + w * 0.88, r.top - h * 0.1, r.left + w * 1.15, r.top + h * 0.45, r.left + w / 2, r.top + h * 0.9)
    ..close();
}

void _drawDashed(Canvas canvas, Path path, Paint paint) {
  for (final metric in path.computeMetrics()) {
    for (double at = 0; at < metric.length; at += 8) {
      canvas.drawPath(metric.extractPath(at, math.min(at + 4, metric.length)), paint);
    }
  }
}

class _BackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Ui.pink.withAlpha(150), Ui.background, Ui.light.withAlpha(130)],
        ).createShader(rect),
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Ui.rose.withAlpha(75);
    const spots = [Offset(0.08, 0.09), Offset(0.79, 0.12), Offset(0.02, 0.48), Offset(0.95, 0.72), Offset(0.05, 0.9)];
    for (final spot in spots) {
      final center = Offset(size.width * spot.dx, size.height * spot.dy);
      canvas.drawPath(_heartPath(Rect.fromCenter(center: center, width: 13, height: 12)), paint);
      canvas.drawCircle(center + const Offset(18, 22), 2.5, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DashedBorderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius((Offset.zero & size).deflate(6), const Radius.circular(18)));
    _drawDashed(
      canvas,
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = Ui.soft,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DoodlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    if (size.width < 24) return;
    final w = math.min(size.width, 60.0);
    final left = size.width - w;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Ui.muted.withAlpha(100);
    _drawDashed(canvas, _heartPath(Rect.fromLTWH(left + w * 0.38, size.height * 0.12, w * 0.5, w * 0.45)), paint);
    final trail = Path()
      ..moveTo(left + w * 0.9, size.height * 0.25)
      ..quadraticBezierTo(left + w * 0.8, size.height * 0.8, left, size.height * 0.88);
    _drawDashed(canvas, trail, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _UnderlinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.18, size.height - 1)
      ..quadraticBezierTo(size.width * 0.5, size.height - 5, size.width * 0.82, size.height - 3);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 1.6
        ..color = Ui.rose,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _RuledPainter extends CustomPainter {
  _RuledPainter(this.line);
  final double line;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 1
      ..color = Ui.soft.withAlpha(140);
    for (double y = line; y <= size.height; y += line) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RuledPainter oldDelegate) => oldDelegate.line != line;
}

class _CurlPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final flap = Path()
      ..moveTo(w, 0)
      ..quadraticBezierTo(w * 0.7, h * 0.15, w * 0.25, h * 0.25)
      ..quadraticBezierTo(w * 0.15, h * 0.7, 0, h)
      ..quadraticBezierTo(w * 0.85, h * 0.85, w, 0)
      ..close();
    canvas.drawShadow(flap, Ui.wine.withAlpha(90), 3, false);
    canvas.drawPath(
      flap,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Ui.white, Ui.light],
        ).createShader(Offset.zero & size),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.progress, this.started, this.onPaint);
  final double progress;
  final bool started;
  final VoidCallback? onPaint;

  @override
  void paint(Canvas canvas, Size size) {
    onPaint?.call();
    const heights = [0.3, 0.55, 0.9, 0.65, 1.0, 0.5, 0.75, 0.4, 0.85, 0.6, 0.35];
    final int count = math.max(1, (size.width / 5).floor());
    final paint = Paint()
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < count; i++) {
      // Bars fill from right to left, starting beside the play button.
      final x = size.width - 2 - i * 5;
      final h = size.height * heights[i % heights.length];
      paint.color = !started ? Ui.ruby : ((i + 0.5) / count <= progress ? Ui.primary : Ui.blush);
      canvas.drawLine(Offset(x, (size.height - h) / 2 + 1), Offset(x, (size.height + h) / 2 - 1), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

class _RailPainter extends CustomPainter {
  _RailPainter({required this.count, required this.index, required this.pad});
  final int count;
  final int index;
  final double pad;

  @override
  void paint(Canvas canvas, Size size) {
    final cy = size.height / 2;
    final pill = RRect.fromRectAndRadius(Rect.fromLTRB(0, 6, size.width, size.height - 6), const Radius.circular(16));
    canvas.drawRRect(pill, Paint()..color = Ui.white);
    canvas.drawRRect(
      pill,
      Paint()
        ..style = PaintingStyle.stroke
        ..color = Ui.stroke,
    );
    final span = math.max(1.0, size.width - pad * 2);
    double x(int i) => size.width - pad - (count <= 1 ? 0.0 : span * i / (count - 1));
    final track = Paint()
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..color = Ui.light;
    canvas.drawLine(Offset(pad, cy), Offset(size.width - pad, cy), track);
    if (count > 1) {
      track.color = Ui.primary;
      canvas.drawLine(Offset(x(index), cy), Offset(size.width - pad, cy), track);
    }
    if (count > 1 && count <= 16) {
      for (int i = 0; i < count; i++) {
        canvas.drawCircle(Offset(x(i), cy), 2.5, Paint()..color = i <= index ? Ui.white : Ui.rose);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _RailPainter oldDelegate) =>
      oldDelegate.count != count || oldDelegate.index != index || oldDelegate.pad != pad;
}

class _StrokePainter extends CustomPainter {
  _StrokePainter(this.strokes, this.aspect);
  final List<_Stroke> strokes;
  final double? aspect;

  @override
  void paint(Canvas canvas, Size size) {
    // A saved drawing keeps its canvas proportions at any diary size.
    Rect area = Offset.zero & size;
    final ratio = aspect;
    if (ratio != null && ratio > 0) {
      final double width = math.min(size.width, size.height * ratio);
      area = Rect.fromCenter(center: area.center, width: width, height: width / ratio);
    }
    Offset map(Offset p) => Offset(area.left + p.dx * area.width, area.top + p.dy * area.height);
    for (final stroke in strokes) {
      if (stroke.points.isEmpty) continue;
      final width = stroke.width * area.width;
      final first = map(stroke.points.first);
      if (stroke.points.length == 1) {
        canvas.drawCircle(first, width / 2, Paint()..color = stroke.color);
        continue;
      }
      final path = Path()..moveTo(first.dx, first.dy);
      for (final point in stroke.points.skip(1)) {
        final p = map(point);
        path.lineTo(p.dx, p.dy);
      }
      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = width
          ..color = stroke.color,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter oldDelegate) => true;
}

class _BalloonPainter extends CustomPainter {
  _BalloonPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final fill = Paint()..color = color;
    canvas.drawOval(Rect.fromLTWH(0, 0, w, h * 0.68), fill);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.64)
        ..lineTo(w * 0.34, h * 0.76)
        ..lineTo(w * 0.66, h * 0.76)
        ..close(),
      fill,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.76)
        ..quadraticBezierTo(w * 0.25, h * 0.87, w * 0.55, h),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _BalloonPainter oldDelegate) => oldDelegate.color != color;
}

class _ScenePainter extends CustomPainter {
  _ScenePainter(this.kind);
  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final light = Paint()..color = Colors.white.withAlpha(120);
    final shade = Paint()..color = Ui.wine.withAlpha(35);
    void dot(double x, double y, double r, Paint p) => canvas.drawCircle(Offset(w * x, h * y), w * r, p);

    if (kind == 0) {
      dot(0.18, 0.2, 0.08, light);
      dot(0.78, 0.15, 0.05, light);
      dot(0.88, 0.36, 0.09, light);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.74, w, h * 0.26), shade);
    } else if (kind == 1) {
      dot(0.8, 0.18, 0.09, light);
      dot(0.15, 1.02, 0.42, shade);
      dot(0.82, 1.08, 0.48, shade);
    } else if (kind == 2) {
      dot(0.76, 0.24, 0.12, light);
      for (int row = 0; row < 3; row++) {
        final y = h * (0.72 + row * 0.1);
        final wave = Path()..moveTo(0, y);
        for (int i = 0; i < 4; i++) {
          wave.quadraticBezierTo(w * (i + 0.5) / 4, y - h * 0.06, w * (i + 1) / 4, y);
        }
        wave
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close();
        canvas.drawPath(wave, shade);
      }
    } else if (kind == 3) {
      canvas.drawOval(Rect.fromLTWH(-w * 0.22, -h * 0.1, w * 0.4, h * 1.2), shade);
      canvas.drawOval(Rect.fromLTWH(w * 0.82, -h * 0.1, w * 0.4, h * 1.2), shade);
      for (int i = 0; i < 5; i++) {
        dot(0.2 + i * 0.15, 0.13, 0.025, light);
      }
    } else if (kind == 4) {
      const spots = [Offset(0.15, 0.18), Offset(0.4, 0.1), Offset(0.82, 0.22), Offset(0.12, 0.65), Offset(0.88, 0.7), Offset(0.65, 0.88)];
      for (int i = 0; i < spots.length; i++) {
        dot(spots[i].dx, spots[i].dy, 0.03, i.isEven ? light : shade);
      }
    } else {
      dot(0.2, 0.2, 0.09, light);
      canvas.drawRect(Rect.fromLTWH(0, h * 0.72, w, h * 0.28), shade);
      dot(0.86, 0.72, 0.1, shade);
    }
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => oldDelegate.kind != kind;
}