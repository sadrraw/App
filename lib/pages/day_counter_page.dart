import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';

class DayCounterPage extends StatefulWidget {
  const DayCounterPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<DayCounterPage> createState() => _DayCounterPageState();
}

class _DayCounterPageState extends State<DayCounterPage>
    with WidgetsBindingObserver {
  // Demo build: the start date lives only in this State object.
  // The real shared start date arrives with the backend/accounts.
  late DateTime _today;
  late DateTime _start;
  Timer? _timer;
  bool _sheetOpen = false;

  @override
  void initState() {
    super.initState();
    _today = _civilToday();
    _start = _today.subtract(const Duration(days: 248));
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => _refreshToday());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshToday();
  }

  void _refreshToday() {
    if (!mounted) return;
    final now = _civilToday();
    if (now != _today) setState(() => _today = now);
  }

  Future<void> _openPicker() async {
    if (_sheetOpen) return;
    _sheetOpen = true;
    _refreshToday();
    final picked = await showModalBottomSheet<_Jalali>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DateSheet(initial: _Jalali.fromDate(_start)),
    );
    _sheetOpen = false;
    if (!mounted || picked == null) return;
    setState(() {
      _today = _civilToday();
      final date = picked.toDate();
      _start = date.isAfter(_today) ? _today : date;
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = _Stats.from(_start, _today);

    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = _Sizes.forHeight(constraints.maxHeight);
            final minHeight = constraints.maxHeight - 24;
            return Stack(
              children: [
                const Positioned.fill(
                  child: IgnorePointer(child: _BackgroundHearts()),
                ),
                Positioned.fill(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: minHeight > 0 ? minHeight : 0,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _Header(
                                height: size.header,
                                onBack: () => widget.onHome(),
                              ),
                              SizedBox(height: size.gap),
                              _HeroCard(stats: stats, size: size),
                              SizedBox(height: size.gap),
                              _StatRow(stats: stats),
                              SizedBox(height: size.gap),
                              _AnniversaryCard(stats: stats),
                            ],
                          ),
                          Padding(
                            padding: EdgeInsets.only(top: size.gap),
                            child: _GradientButton(
                              label: 'تغییر تاریخ شروع',
                              icon: Icons.calendar_month_rounded,
                              onPressed: _openPicker,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Sizes {
  const _Sizes(
    this.header,
    this.gap,
    this.heroPadding,
    this.heart,
    this.photo,
    this.number,
  );

  final double header;
  final double gap;
  final double heroPadding;
  final double heart;
  final double photo;
  final double number;

  static _Sizes forHeight(double height) {
    if (height >= 750) return const _Sizes(52, 12, 16, 34, 72, 76);
    if (height >= 710) return const _Sizes(52, 10, 14, 30, 68, 68);
    if (height >= 680) return const _Sizes(52, 10, 12, 28, 64, 60);
    return const _Sizes(46, 10, 10, 24, 64, 54);
  }
}

class _BackgroundHearts extends StatelessWidget {
  const _BackgroundHearts();

  @override
  Widget build(BuildContext context) {
    Widget heart(double x, double y, double size, IconData icon) {
      return Align(
        alignment: Alignment(x, y),
        child: Icon(icon, size: size, color: Ui.rose.withAlpha(55)),
      );
    }

    return Stack(
      children: [
        heart(-0.96, -0.82, 20, Icons.favorite_border_rounded),
        heart(0.98, -0.52, 14, Icons.favorite_rounded),
        heart(-0.99, 0.18, 16, Icons.favorite_rounded),
        heart(0.97, 0.55, 20, Icons.favorite_border_rounded),
        heart(-0.94, 0.97, 24, Icons.favorite_rounded),
        heart(0.92, 0.98, 12, Icons.auto_awesome_rounded),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.height, required this.onBack});

  final double height;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        children: [
          Semantics(
            button: true,
            label: 'بازگشت',
            child: SizedBox(
              width: 44,
              height: 44,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onBack,
                  child: Center(
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Ui.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Ui.soft),
                        boxShadow: [
                          BoxShadow(
                            color: Ui.rose.withAlpha(45),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.arrow_forward_rounded,
                        textDirection: TextDirection.ltr,
                        size: 21,
                        color: Ui.ink,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.favorite_rounded, size: 17, color: Ui.rose),
                  const SizedBox(width: 4),
                  Text(
                    'شمارش روزهای رابطه',
                    maxLines: 1,
                    style: Ui.hero.copyWith(fontSize: 24, height: 1.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 50),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.stats, required this.size});

  final _Stats stats;
  final _Sizes size;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Ui.panel(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Ui.white, Ui.pearl, Ui.background],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 14,
            left: 18,
            child: Icon(
              Icons.favorite_border_rounded,
              size: 18,
              color: Ui.blush,
            ),
          ),
          Positioned(
            top: 22,
            right: 28,
            child: Icon(Icons.auto_awesome_rounded, size: 15, color: Ui.blush),
          ),
          Positioned(
            top: 68,
            left: 30,
            child: Icon(Icons.auto_awesome_rounded, size: 11, color: Ui.blush),
          ),
          Positioned(
            top: 72,
            right: 16,
            child: Icon(Icons.favorite_rounded, size: 13, color: Ui.blush),
          ),
          Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 12,
              vertical: size.heroPadding,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Icon(
                    Icons.favorite_rounded,
                    size: size.heart,
                    color: Ui.ruby,
                    shadows: [
                      Shadow(
                        color: Ui.rose.withAlpha(130),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 3),
                Center(child: _Partners(diameter: size.photo)),
                const SizedBox(height: 6),
                SizedBox(
                  height: size.number * 1.05,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ShaderMask(
                      blendMode: BlendMode.srcIn,
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Ui.ink, Ui.wine, Ui.primary],
                      ).createShader(bounds),
                      child: Text(
                        _faGrouped(stats.elapsedDays),
                        maxLines: 1,
                        textScaler: TextScaler.noScaling,
                        style: Ui.hero.copyWith(
                          fontSize: size.number,
                          height: 1.05,
                          fontWeight: FontWeight.w900,
                          color: Ui.white,
                        ),
                      ),
                    ),
                  ),
                ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    'روز با هم',
                    maxLines: 1,
                    style: Ui.hero.copyWith(fontSize: 22, height: 1.3),
                  ),
                ),
                const SizedBox(height: 6),
                Center(child: _Pill(text: stats.durationText)),
                const SizedBox(height: 6),
                Center(
                  child: _Pill(
                    text: stats.startText,
                    icon: Icons.calendar_month_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Partners extends StatelessWidget {
  const _Partners({required this.diameter});

  final double diameter;

  @override
  Widget build(BuildContext context) {
    // When the two partners are connected, their real profile photos
    // (or ready-made avatars) are shown here, side by side. Until
    // accounts/backend connect, these demo initial circles stand in:
    // «ش» for you and «س» for the demo partner سارا.
    Widget photo(String name, String initial, List<Color> colors) {
      return Semantics(
        container: true,
        label: 'پروفایل $name',
        child: Container(
          width: diameter,
          height: diameter,
          padding: const EdgeInsets.all(3.5),
          decoration: BoxDecoration(
            color: Ui.white,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Ui.rose.withAlpha(75),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: colors,
              ),
            ),
            child: Center(
              child: Text(
                initial,
                textScaler: TextScaler.noScaling,
                style: Ui.hero.copyWith(color: Ui.white, height: 1.2),
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: diameter * 2 - 12,
      height: diameter + 8,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: photo('شما', 'ش', [Ui.rose, Ui.ruby]),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: photo('سارا', 'س', [Ui.blush, Ui.center]),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 25,
                height: 25,
                decoration: BoxDecoration(
                  color: Ui.pink,
                  shape: BoxShape.circle,
                  border: Border.all(color: Ui.white, width: 2.5),
                ),
                child: Icon(Icons.favorite_rounded, size: 13, color: Ui.ruby),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: Ui.pink,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 16, color: Ui.primary),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: Ui.action.copyWith(height: 1.5),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({required this.stats});

  final _Stats stats;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icon(
              Icons.calendar_month_rounded,
              size: 20,
              color: Ui.primary,
            ),
            value: _faGrouped(stats.months),
            label: 'ماه',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.favorite_rounded, size: 23, color: Ui.primary),
                CustomPaint(
                  size: const Size(20, 14),
                  painter: _PulsePainter(Ui.white),
                ),
              ],
            ),
            value: _faGrouped(stats.weeks),
            label: 'هفته',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            icon: Icon(
              Icons.access_time_filled_rounded,
              size: 21,
              color: Ui.primary,
            ),
            value: _faGrouped(stats.hours),
            label: 'ساعت',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final Widget icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return Container(
      constraints: const BoxConstraints(minHeight: 90),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: Ui.panel(mini: true),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: Ui.pink, shape: BoxShape.circle),
              child: icon,
            ),
          ),
          const SizedBox(height: 2),
          SizedBox(
            height: scaler.scale(27),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                value,
                maxLines: 1,
                style: Ui.heading.copyWith(fontSize: 21, height: 1.25),
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            textAlign: TextAlign.center,
            style: Ui.note.copyWith(height: 1.35),
          ),
        ],
      ),
    );
  }
}

class _PulsePainter extends CustomPainter {
  const _PulsePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.12, size.height * 0.5)
      ..lineTo(size.width * 0.34, size.height * 0.5)
      ..lineTo(size.width * 0.44, size.height * 0.24)
      ..lineTo(size.width * 0.56, size.height * 0.76)
      ..lineTo(size.width * 0.66, size.height * 0.5)
      ..lineTo(size.width * 0.88, size.height * 0.5);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_PulsePainter oldDelegate) => oldDelegate.color != color;
}

class _AnniversaryCard extends StatelessWidget {
  const _AnniversaryCard({required this.stats});

  final _Stats stats;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: Ui.panel(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Ui.pink,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  Icons.card_giftcard_rounded,
                  size: 22,
                  color: Ui.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 5,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    'سالگرد بعدی',
                    maxLines: 1,
                    style: Ui.heading.copyWith(fontSize: 16.5),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 6,
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: _Pill(text: stats.remainingText),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _HeartProgress(value: stats.progress),
          const SizedBox(height: 2),
          Text(
            '${_fa(stats.cycleElapsed)} روز از ${_fa(stats.cycleDays)} روز',
            textAlign: TextAlign.left,
            style: Ui.note.copyWith(fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _HeartProgress extends StatelessWidget {
  const _HeartProgress({required this.value});

  final double value;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: SizedBox(
        height: 22,
        child: Stack(
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 11,
                  width: double.infinity,
                  color: Ui.pink,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: value,
                    heightFactor: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(gradient: Ui.accent),
                    ),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment(value * 2 - 1, 0),
              child: Icon(
                Icons.favorite_rounded,
                size: 21,
                color: Ui.ruby,
                shadows: [Shadow(color: Ui.white, blurRadius: 4)],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(28);
    return Opacity(
      opacity: onPressed == null ? 0.45 : 1,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: Ui.accent,
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Ui.ruby.withAlpha(65),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onPressed,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        style: Ui.button.copyWith(fontSize: 15),
                      ),
                    ),
                    if (icon != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: Ui.pink,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, size: 19, color: Ui.primary),
                      ),
                    ],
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

class _DateSheet extends StatefulWidget {
  const _DateSheet({required this.initial});

  final _Jalali initial;

  @override
  State<_DateSheet> createState() => _DateSheetState();
}

class _DateSheetState extends State<_DateSheet> {
  late int _year;
  late int _month;
  late int _day;
  late int _firstYear;
  late int _lastYear;

  @override
  void initState() {
    super.initState();
    final currentYear = _Jalali.fromDate(_civilToday()).year;
    _firstYear = currentYear - 60;
    // Include the next two Jalali years (۱۴۰۶ and ۱۴۰۷ today) so the
    // picker stays exact as time passes; the Borkowski conversion and
    // month lengths below handle their leap/Esfand lengths precisely.
    // A future start date is still blocked by the message under the
    // selectors until that day actually arrives.
    _lastYear = currentYear + 2;
    _year = widget.initial.year.clamp(_firstYear, _lastYear).toInt();
    _month = widget.initial.month;
    _day = widget.initial.day;
    _clampDay();
  }

  void _clampDay() {
    final length = _Jalali.monthLength(_year, _month);
    if (_day > length) _day = length;
  }

  void _confirm() {
    final chosen = _Jalali(_year, _month, _day);
    if (chosen.toDate().isAfter(_civilToday())) {
      setState(() {});
      return;
    }
    Navigator.of(context).pop(chosen);
  }

  Widget _selector({
    required String label,
    required int value,
    required List<int> values,
    required String Function(int) text,
    required ValueChanged<int> onChanged,
  }) {
    final style = (Theme.of(context).textTheme.bodyMedium ?? const TextStyle())
        .merge(Ui.body);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: Ui.label),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Ui.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Ui.soft),
          ),
          child: DropdownButton<int>(
            value: value,
            isExpanded: true,
            menuMaxHeight: 280,
            iconSize: 18,
            icon: Icon(
              Icons.keyboard_arrow_down_rounded,
              textDirection: TextDirection.ltr,
              color: Ui.primary,
            ),
            underline: const SizedBox.shrink(),
            dropdownColor: Ui.white,
            borderRadius: BorderRadius.circular(16),
            style: style,
            items: [
              for (final item in values)
                DropdownMenuItem<int>(
                  value: item,
                  alignment: AlignmentDirectional.center,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(text(item), maxLines: 1),
                  ),
                ),
            ],
            onChanged: (next) {
              if (next == null || !mounted) return;
              onChanged(next);
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final future = _Jalali(_year, _month, _day).toDate().isAfter(_civilToday());

    return Container(
      decoration: BoxDecoration(
        color: Ui.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: Ui.soft),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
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
              const SizedBox(height: 6),
              Row(
                children: [
                  IconButton(
                    tooltip: 'بستن',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: Ui.primary),
                  ),
                  Expanded(
                    child: Text(
                      'تاریخ شروع رابطه',
                      textAlign: TextAlign.center,
                      style: Ui.heading,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 3,
                    child: _selector(
                      label: 'روز',
                      value: _day,
                      values: List<int>.generate(
                        _Jalali.monthLength(_year, _month),
                        (i) => i + 1,
                      ),
                      text: _fa,
                      onChanged: (v) => setState(() => _day = v),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 4,
                    child: _selector(
                      label: 'ماه',
                      value: _month,
                      values: List<int>.generate(12, (i) => i + 1),
                      text: (m) => _monthNames[m - 1],
                      onChanged: (v) => setState(() {
                        _month = v;
                        _clampDay();
                      }),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 3,
                    child: _selector(
                      label: 'سال',
                      value: _year,
                      values: List<int>.generate(
                        _lastYear - _firstYear + 1,
                        (i) => _lastYear - i,
                      ),
                      text: _fa,
                      onChanged: (v) => setState(() {
                        _year = v;
                        _clampDay();
                      }),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Visibility(
                visible: future,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Text(
                  'تاریخ شروع نمی‌تواند در آینده باشد',
                  textAlign: TextAlign.center,
                  style: Ui.note.copyWith(color: Ui.wine),
                ),
              ),
              const SizedBox(height: 8),
              _GradientButton(
                label: 'ثبت تاریخ',
                onPressed: future ? null : _confirm,
              ),
              const SizedBox(height: 4),
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text('انصراف', style: Ui.action),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stats {
  const _Stats({
    required this.elapsedDays,
    required this.months,
    required this.durationText,
    required this.startText,
    required this.remainingDays,
    required this.cycleElapsed,
    required this.cycleDays,
  });

  final int elapsedDays;
  final int months;
  final String durationText;
  final String startText;
  final int remainingDays;
  final int cycleElapsed;
  final int cycleDays;

  int get weeks => elapsedDays ~/ 7;
  int get hours => elapsedDays * 24;

  double get progress => cycleDays <= 0
      ? 0
      : (cycleElapsed / cycleDays).clamp(0.0, 1.0).toDouble();

  String get remainingText => remainingDays == 0
      ? 'امروز سالگردتان است'
      : '${_fa(remainingDays)} روز مانده';

  static _Stats from(DateTime selected, DateTime today) {
    final start = selected.isAfter(today) ? today : selected;
    final from = _Jalali.fromDate(start);
    final now = _Jalali.fromDate(today);
    final elapsed = today.difference(start).inDays;

    // Whole Jalali months, clamping the day at the end of shorter months.
    var months = (now.year - from.year) * 12 + now.month - from.month;
    DateTime monthMark(int count) {
      final index = from.year * 12 + from.month - 1 + count;
      return _Jalali.clamped(index ~/ 12, index % 12 + 1, from.day).toDate();
    }

    if (months > 0 && monthMark(months).isAfter(today)) months--;
    if (months < 0) months = 0;
    final days = today.difference(monthMark(months)).inDays;

    final String duration;
    if (elapsed == 0) {
      duration = 'یعنی امروز شروع شده';
    } else {
      final parts = <String>[
        if (months ~/ 12 > 0) '${_fa(months ~/ 12)} سال',
        if (months % 12 > 0) '${_fa(months % 12)} ماه',
        if (days > 0) '${_fa(days)} روز',
      ];
      duration = 'یعنی ${parts.join(' و ')} با هم';
    }

    DateTime anniversary(int year) =>
        _Jalali.clamped(year, from.month, from.day).toDate();

    var year = now.year > from.year ? now.year : from.year + 1;
    if (anniversary(year).isBefore(today)) year++;
    final next = anniversary(year);
    final cycleStart = year - 1 <= from.year ? start : anniversary(year - 1);
    final cycleDays = next.difference(cycleStart).inDays;
    final cycleElapsed = today
        .difference(cycleStart)
        .inDays
        .clamp(0, cycleDays)
        .toInt();

    final yearSuffix = from.year == now.year ? '' : ' ${_fa(from.year)}';

    return _Stats(
      elapsedDays: elapsed,
      months: months,
      durationText: duration,
      startText:
          'از ${_fa(from.day)} ${_monthNames[from.month - 1]}$yearSuffix',
      remainingDays: next.difference(today).inDays,
      cycleElapsed: cycleElapsed,
      cycleDays: cycleDays,
    );
  }
}

const List<String> _monthNames = [
  'فروردین',
  'اردیبهشت',
  'خرداد',
  'تیر',
  'مرداد',
  'شهریور',
  'مهر',
  'آبان',
  'آذر',
  'دی',
  'بهمن',
  'اسفند',
];

/// Civil date of today, held in UTC so day differences are always exact.
DateTime _civilToday() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

String _fa(int number) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  return number
      .abs()
      .toString()
      .split('')
      .map((c) => digits[int.parse(c)])
      .join();
}

String _faGrouped(int number) {
  final text = _fa(number);
  final buffer = StringBuffer();
  for (var i = 0; i < text.length; i++) {
    if (i > 0 && (text.length - i) % 3 == 0) buffer.write('٬');
    buffer.write(text[i]);
  }
  return buffer.toString();
}

/// Jalali calendar date, converted with the Borkowski leap-cycle algorithm.
class _Jalali {
  const _Jalali(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const List<int> _breaks = [
    -61, 9, 38, 199, 426, 686, 756, 818, 1111, 1181, //
    1210, 1635, 2060, 2097, 2192, 2262, 2324, 2394, 2456, 3178,
  ];

  /// `leap` is the number of years since the last leap year (0 = leap).
  /// `march` is the day of March on which 1 Farvardin falls.
  static ({int leap, int march}) _calendar(int year) {
    final gregorian = year + 621;
    var leapJalali = -14;
    var previous = _breaks.first;
    var jump = 0;
    for (var i = 1; i < _breaks.length; i++) {
      final current = _breaks[i];
      jump = current - previous;
      if (year < current) break;
      leapJalali += jump ~/ 33 * 8 + jump.remainder(33) ~/ 4;
      previous = current;
    }
    var n = year - previous;
    leapJalali += n ~/ 33 * 8 + (n.remainder(33) + 3) ~/ 4;
    if (jump.remainder(33) == 4 && jump - n == 4) leapJalali++;
    final leapGregorian =
        gregorian ~/ 4 - (gregorian ~/ 100 + 1) * 3 ~/ 4 - 150;
    final march = 20 + leapJalali - leapGregorian;
    if (jump - n < 6) n = n - jump + (jump + 4) ~/ 33 * 33;
    var leap = ((n + 1).remainder(33) - 1).remainder(4);
    if (leap == -1) leap = 4;
    return (leap: leap, march: march);
  }

  static bool isLeap(int year) => _calendar(year).leap == 0;

  static int monthLength(int year, int month) {
    if (month <= 6) return 31;
    if (month <= 11) return 30;
    return isLeap(year) ? 30 : 29;
  }

  static _Jalali clamped(int year, int month, int day) {
    final length = monthLength(year, month);
    return _Jalali(year, month, day > length ? length : day);
  }

  DateTime toDate() {
    final dayOfYear = (month - 1) * 31 - (month ~/ 7) * (month - 7) + day - 1;
    return DateTime.utc(year + 621, 3, _calendar(year).march + dayOfYear);
  }

  static _Jalali fromDate(DateTime date) {
    final civil = DateTime.utc(date.year, date.month, date.day);
    var year = civil.year - 621;
    final info = _calendar(year);
    var offset = civil
        .difference(DateTime.utc(civil.year, 3, info.march))
        .inDays;
    if (offset >= 0) {
      if (offset <= 185) {
        return _Jalali(year, 1 + offset ~/ 31, offset % 31 + 1);
      }
      offset -= 186;
    } else {
      year--;
      offset += 179;
      if (info.leap == 1) offset++;
    }
    return _Jalali(year, 7 + offset ~/ 30, offset % 30 + 1);
  }
}
