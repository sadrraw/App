import 'package:flutter/material.dart';

import '../theme.dart';

const List<String> _monthNames = <String>[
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

const List<String> _weekdays = <String>[
  'ش',
  'ی',
  'د',
  'س',
  'چ',
  'پ',
  'ج',
];

const String _lunarNote =
    'تاریخ مناسبت‌های قمری ممکن است با رؤیت ماه یک روز جابه‌جا شود';

String _fa(Object value) {
  const String digits = '۰۱۲۳۴۵۶۷۸۹';

  return value.toString().replaceAllMapped(
    RegExp(r'[0-9٠-٩]'),
    (Match match) {
      final int code = match.group(0)!.codeUnitAt(0);
      final int index = code >= 1632 ? code - 1632 : code - 48;
      return digits[index];
    },
  );
}

DateTime _todayUtc() {
  final DateTime now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

class _JalaliDate implements Comparable<_JalaliDate> {
  const _JalaliDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static final DateTime _anchor = DateTime.utc(2026, 3, 21);

  static bool isLeapYear(int year) {
    // In the supported range, 1405, 1406 and 1407 are regular years.
    // The adjacent leap years are included for date-boundary arithmetic.
    return const <int>{
      1391,
      1395,
      1399,
      1403,
      1408,
      1412,
      1416,
      1420,
    }.contains(year);
  }

  static int daysInYear(int year) {
    return isLeapYear(year) ? 366 : 365;
  }

  static int daysInMonth(int year, int month) {
    if (month < 1 || month > 12) {
      throw RangeError.range(month, 1, 12, 'month');
    }

    if (month <= 6) {
      return 31;
    }

    if (month <= 11) {
      return 30;
    }

    return isLeapYear(year) ? 30 : 29;
  }

  bool get isValid {
    return month >= 1 &&
        month <= 12 &&
        day >= 1 &&
        day <= daysInMonth(year, month);
  }

  String get formatted {
    return '${_fa(day)} ${_monthNames[month - 1]} ${_fa(year)}';
  }

  DateTime toGregorianUtc() {
    if (!isValid) {
      throw ArgumentError('Invalid Jalali date');
    }

    int offset = 0;

    if (year >= 1405) {
      for (int y = 1405; y < year; y++) {
        offset += daysInYear(y);
      }
    } else {
      for (int y = 1404; y >= year; y--) {
        offset -= daysInYear(y);
      }
    }

    for (int m = 1; m < month; m++) {
      offset += daysInMonth(year, m);
    }

    offset += day - 1;

    return _anchor.add(Duration(days: offset));
  }

  factory _JalaliDate.fromGregorian(DateTime date) {
    final DateTime utcDate = DateTime.utc(
      date.year,
      date.month,
      date.day,
    );

    int remaining = utcDate.difference(_anchor).inDays;
    int year = 1405;

    while (remaining < 0) {
      year--;
      remaining += daysInYear(year);
    }

    while (remaining >= daysInYear(year)) {
      remaining -= daysInYear(year);
      year++;
    }

    int month = 1;

    while (remaining >= daysInMonth(year, month)) {
      remaining -= daysInMonth(year, month);
      month++;
    }

    return _JalaliDate(year, month, remaining + 1);
  }

  int daysFrom(_JalaliDate other) {
    return toGregorianUtc().difference(other.toGregorianUtc()).inDays;
  }

  int get saturdayBasedWeekday {
    return (toGregorianUtc().weekday + 1) % 7;
  }

  @override
  int compareTo(_JalaliDate other) {
    final int yearComparison = year.compareTo(other.year);

    if (yearComparison != 0) {
      return yearComparison;
    }

    final int monthComparison = month.compareTo(other.month);

    if (monthComparison != 0) {
      return monthComparison;
    }

    return day.compareTo(other.day);
  }

  @override
  bool operator ==(Object other) {
    return other is _JalaliDate &&
        year == other.year &&
        month == other.month &&
        day == other.day;
  }

  @override
  int get hashCode => Object.hash(year, month, day);
}

class _Occasion {
  const _Occasion({
    required this.name,
    required this.date,
    required this.icon,
    this.personal = false,
    this.id = 0,
  });

  final String name;
  final _JalaliDate date;
  final IconData icon;
  final bool personal;
  final int id;
}

const List<_Occasion> _builtInOccasions = <_Occasion>[
  _Occasion(
    name: 'شب یلدا',
    date: _JalaliDate(1405, 9, 30),
    icon: Icons.nightlight_round,
  ),
  _Occasion(
    name: 'روز پدر و روز مرد',
    date: _JalaliDate(1405, 10, 2),
    icon: Icons.card_giftcard_rounded,
  ),
  _Occasion(
    name: 'ولنتاین',
    date: _JalaliDate(1405, 11, 25),
    icon: Icons.favorite_border_rounded,
  ),
  _Occasion(
    name: 'روز جهانی زن',
    date: _JalaliDate(1405, 12, 17),
    icon: Icons.local_florist_outlined,
  ),
  _Occasion(
    name: 'نوروز',
    date: _JalaliDate(1406, 1, 1),
    icon: Icons.spa_outlined,
  ),
  _Occasion(
    name: 'روز دختر',
    date: _JalaliDate(1406, 1, 20),
    icon: Icons.favorite_border_rounded,
  ),
  _Occasion(
    name: 'روز مادر و روز زن',
    date: _JalaliDate(1406, 8, 29),
    icon: Icons.local_florist_outlined,
  ),
  _Occasion(
    name: 'روز پدر و روز مرد',
    date: _JalaliDate(1406, 9, 21),
    icon: Icons.card_giftcard_rounded,
  ),
  _Occasion(
    name: 'شب یلدا',
    date: _JalaliDate(1406, 9, 30),
    icon: Icons.nightlight_round,
  ),
  _Occasion(
    name: 'ولنتاین',
    date: _JalaliDate(1406, 11, 25),
    icon: Icons.favorite_border_rounded,
  ),
  _Occasion(
    name: 'روز جهانی زن',
    date: _JalaliDate(1406, 12, 18),
    icon: Icons.local_florist_outlined,
  ),
];

String _countdownText(int days, {bool highlighted = false}) {
  if (days == 0) {
    return highlighted ? 'امروز!' : 'امروز';
  }

  if (days == 1) {
    return highlighted ? 'فردا!' : 'فردا';
  }

  return '${_fa(days)} روز مانده';
}

class OccasionsPage extends StatefulWidget {
  const OccasionsPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<OccasionsPage> createState() => _OccasionsPageState();
}

class _OccasionsPageState extends State<OccasionsPage>
    with WidgetsBindingObserver {
  final List<_Occasion> _personalOccasions = <_Occasion>[];

  final ScrollController _listController = ScrollController();
  final ScrollController _calendarController = ScrollController();

  late _JalaliDate _today;
  late int _selectedYear;
  late final Stream<DateTime> _dateChanges;

  bool _calendarSelected = false;
  int _nextPersonalId = 1;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _today = _JalaliDate.fromGregorian(_todayUtc());

    _selectedYear = _today.year == 1405 || _today.year == 1406
        ? _today.year
        : 1406;

    _dateChanges = Stream<DateTime>.periodic(
      const Duration(seconds: 30),
      (_) => _todayUtc(),
    ).distinct();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshToday();
    }
  }

  void _refreshToday() {
    final _JalaliDate current = _JalaliDate.fromGregorian(_todayUtc());

    if (mounted && current != _today) {
      setState(() {
        _today = current;
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _listController.dispose();
    _calendarController.dispose();
    super.dispose();
  }

  List<_Occasion> get _allOccasions {
    return <_Occasion>[
      ..._builtInOccasions,
      ..._personalOccasions,
    ];
  }

  bool get _hasPersonal1407 {
    return _personalOccasions.any(
      (_Occasion occasion) => occasion.date.year == 1407,
    );
  }

  List<_Occasion> _upcomingOccasions(_JalaliDate today) {
    final List<_Occasion> upcoming = _allOccasions
        .where(
          (_Occasion occasion) => occasion.date.compareTo(today) >= 0,
        )
        .toList();

    upcoming.sort((_Occasion a, _Occasion b) {
      final int dateComparison = a.date.compareTo(b.date);

      if (dateComparison != 0) {
        return dateComparison;
      }

      if (a.personal != b.personal) {
        return a.personal ? 1 : -1;
      }

      return a.id.compareTo(b.id);
    });

    return upcoming;
  }

  Map<_JalaliDate, List<_Occasion>> _occasionsByDate(int year) {
    final Map<_JalaliDate, List<_Occasion>> result =
        <_JalaliDate, List<_Occasion>>{};

    for (final _Occasion occasion in _allOccasions) {
      if (occasion.date.year != year) {
        continue;
      }

      result.putIfAbsent(occasion.date, () => <_Occasion>[]).add(occasion);
    }

    return result;
  }

  void _showMessage(String message) {
    final ScaffoldMessengerState? messenger =
        ScaffoldMessenger.maybeOf(context);

    if (messenger == null || Scaffold.maybeOf(context) == null) {
      return;
    }

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textDirection: TextDirection.rtl,
            style: Ui.body.copyWith(
              color: Ui.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor: Ui.ink,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
      );
  }

  void _selectTab(bool calendar) {
    if (_calendarSelected == calendar) {
      return;
    }

    setState(() {
      _calendarSelected = calendar;
      _today = _JalaliDate.fromGregorian(_todayUtc());
    });
  }

  void _selectYear(int year) {
    if (_selectedYear == year) {
      return;
    }

    setState(() {
      _selectedYear = year;
    });

    if (_calendarController.hasClients) {
      _calendarController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Future<void> _openAddSheet() async {
    final _JalaliDate current = _JalaliDate.fromGregorian(_todayUtc());

    final _NewOccasion? result = await showModalBottomSheet<_NewOccasion>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Ui.white,
      barrierColor: Ui.ink.withAlpha(75),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (BuildContext context) {
        return _AddOccasionSheet(today: current);
      },
    );

    if (!mounted || result == null) {
      return;
    }

    final _Occasion occasion = _Occasion(
      id: _nextPersonalId++,
      name: result.name,
      date: result.date,
      icon: Icons.favorite_border_rounded,
      personal: true,
    );

    setState(() {
      _personalOccasions.add(occasion);
      _today = _JalaliDate.fromGregorian(_todayUtc());
      _selectedYear = occasion.date.year;
    });

    if (_calendarSelected && _calendarController.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_calendarController.hasClients) {
          return;
        }

        final int monthRow = (occasion.date.month - 1) ~/ 2;
        final double target = monthRow * 226.0;

        _calendarController.animateTo(
          target
              .clamp(
                0.0,
                _calendarController.position.maxScrollExtent,
              )
              .toDouble(),
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeOutCubic,
        );
      });
    } else if (!_calendarSelected &&
        _listController.hasClients &&
        occasion.date.compareTo(_today) >= 0) {
      _listController.animateTo(
        0,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    }

    _showMessage('مناسبت ثبت شد');
  }

  Future<bool> _confirmDelete(_Occasion occasion) async {
    if (!occasion.personal) {
      return false;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      barrierColor: Ui.ink.withAlpha(75),
      builder: (BuildContext dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Ui.white,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: const BorderSide(color: Ui.soft),
            ),
            title: Text(
              'این مناسبت حذف شود؟',
              style: Ui.heading,
            ),
            content: Text(
              _fa(occasion.name),
              style: Ui.body.copyWith(color: Ui.muted),
            ),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(false);
                },
                style: TextButton.styleFrom(
                  foregroundColor: Ui.muted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),
                ),
                child: Text(
                  'انصراف',
                  style: Ui.action.copyWith(color: Ui.muted),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop(true);
                },
                style: TextButton.styleFrom(
                  backgroundColor: Ui.light,
                  foregroundColor: Ui.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                child: Text(
                  'حذف',
                  style: Ui.action.copyWith(color: Ui.wine),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || confirmed != true) {
      return false;
    }

    setState(() {
      _personalOccasions.removeWhere(
        (_Occasion item) => item.id == occasion.id,
      );

      if (_selectedYear == 1407 && !_hasPersonal1407) {
        _selectedYear = 1406;
      }
    });

    return true;
  }

  Future<void> _openDaySheet(
    _JalaliDate date,
    List<_Occasion> occasions,
  ) async {
    if (occasions.isEmpty) {
      return;
    }

    final List<_Occasion> visibleOccasions = List<_Occasion>.of(
      occasions,
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Ui.white,
      barrierColor: Ui.ink.withAlpha(75),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(30),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (
            BuildContext context,
            StateSetter setSheetState,
          ) {
            return Directionality(
              textDirection: TextDirection.rtl,
              child: SafeArea(
                top: false,
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(context).size.height * .72,
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const _SheetHandle(),
                        const SizedBox(height: 22),
                        Row(
                          children: <Widget>[
                            const _OccasionIcon(
                              icon: Icons.calendar_month_outlined,
                              size: 46,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                date.formatted,
                                style: Ui.heading,
                              ),
                            ),
                            IconButton(
                              tooltip: 'بستن',
                              onPressed: () {
                                Navigator.of(sheetContext).pop();
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                color: Ui.muted,
                                size: 22,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        for (final _Occasion occasion
                            in visibleOccasions)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Container(
                              decoration: Ui.panel(mini: true),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 13,
                              ),
                              child: Row(
                                children: <Widget>[
                                  _OccasionIcon(
                                    icon: occasion.icon,
                                    size: 42,
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          _fa(occasion.name),
                                          style: Ui.title,
                                        ),
                                        if (occasion.personal) ...<Widget>[
                                          const SizedBox(height: 5),
                                          const _PersonalLabel(),
                                        ],
                                      ],
                                    ),
                                  ),
                                  if (occasion.personal)
                                    _DeleteButton(
                                      onPressed: () async {
                                        final bool deleted =
                                            await _confirmDelete(occasion);

                                        if (!deleted ||
                                            !sheetContext.mounted) {
                                          return;
                                        }

                                        visibleOccasions.removeWhere(
                                          (_Occasion item) =>
                                              item.id == occasion.id,
                                        );

                                        if (visibleOccasions.isEmpty) {
                                          Navigator.of(sheetContext).pop();
                                        } else {
                                          setSheetState(() {});
                                        }
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: StreamBuilder<DateTime>(
            stream: _dateChanges,
            initialData: _todayUtc(),
            builder: (
              BuildContext context,
              AsyncSnapshot<DateTime> snapshot,
            ) {
              final _JalaliDate today = _JalaliDate.fromGregorian(
                _todayUtc(),
              );

              return Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _OccasionsBackgroundPainter(),
                      ),
                    ),
                  ),
                  Column(
                    children: <Widget>[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          16,
                          15,
                          16,
                          0,
                        ),
                        child: _buildHeader(),
                      ),
                      const SizedBox(height: 20),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                        ),
                        child: _buildTabs(),
                      ),
                      const SizedBox(height: 4),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 300),
                          reverseDuration: const Duration(
                            milliseconds: 220,
                          ),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (
                            Widget child,
                            Animation<double> animation,
                          ) {
                            final bool isCalendar = child.key ==
                                const ValueKey<String>('calendar');

                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: Offset(
                                    isCalendar ? -.055 : .055,
                                    0,
                                  ),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            );
                          },
                          child: _calendarSelected
                              ? _buildCalendar(today)
                              : _buildList(today),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Ui.white,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Ui.soft.withAlpha(180),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Ui.primary.withAlpha(16),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: widget.onHome,
                  child: const Center(
                    child: Icon(
                      Icons.arrow_forward_rounded,
                      textDirection: TextDirection.ltr,
                      size: 23,
                      color: Ui.ink,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  const _CalendarHeartIcon(),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'مناسبت‌ها',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Ui.hero,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 44),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'هیچ مناسبت مهمی را از دست نده',
          textAlign: TextAlign.center,
          style: Ui.note.copyWith(
            fontSize: 13,
            height: 1.7,
          ),
        ),
      ],
    );
  }

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Ui.light.withAlpha(205),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: Ui.soft.withAlpha(185),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _ChoicePill(
              selected: !_calendarSelected,
              text: 'فهرست',
              icon: Icons.format_list_bulleted_rounded,
              onTap: () => _selectTab(false),
            ),
          ),
          const SizedBox(width: 5),
          Expanded(
            child: _ChoicePill(
              selected: _calendarSelected,
              text: 'تقویم سال',
              icon: Icons.calendar_month_outlined,
              onTap: () => _selectTab(true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList(_JalaliDate today) {
    final List<_Occasion> upcoming = _upcomingOccasions(today);

    return ListView(
      key: const ValueKey<String>('list'),
      controller: _listController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 110),
      children: <Widget>[
        if (upcoming.isNotEmpty) ...<Widget>[
          _NearestOccasionCard(
            occasion: upcoming.first,
            days: upcoming.first.date.daysFrom(today),
            onDelete: upcoming.first.personal
                ? () => _confirmDelete(upcoming.first)
                : null,
          ),
          const SizedBox(height: 18),
          for (final _Occasion occasion in upcoming.skip(1))
            Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: _OccasionRow(
                key: ValueKey<_Occasion>(occasion),
                occasion: occasion,
                days: occasion.date.daysFrom(today),
                onDelete: occasion.personal
                    ? () => _confirmDelete(occasion)
                    : null,
              ),
            ),
        ] else ...<Widget>[
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 36,
            ),
            decoration: Ui.panel(),
            child: Column(
              children: <Widget>[
                const _OccasionIcon(
                  icon: Icons.calendar_month_outlined,
                  size: 68,
                ),
                const SizedBox(height: 18),
                Text(
                  'مناسبتی در پیش نیست',
                  textAlign: TextAlign.center,
                  style: Ui.heading,
                ),
                const SizedBox(height: 8),
                Text(
                  'مناسبت‌های مهم خودت را اینجا ثبت کن.',
                  textAlign: TextAlign.center,
                  style: Ui.note,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        const SizedBox(height: 8),
        _GradientButton(
          label: 'افزودن مناسبت',
          icon: Icons.add_circle_outline_rounded,
          onPressed: _openAddSheet,
        ),
        const SizedBox(height: 19),
        const _LunarDateNote(),
      ],
    );
  }

  Widget _buildCalendar(_JalaliDate today) {
    final Map<_JalaliDate, List<_Occasion>> markedDays =
        _occasionsByDate(_selectedYear);

    final List<int> years = <int>[
      1405,
      1406,
      if (_hasPersonal1407) 1407,
    ];

    return CustomScrollView(
      key: const ValueKey<String>('calendar'),
      controller: _calendarController,
      physics: const BouncingScrollPhysics(
        parent: AlwaysScrollableScrollPhysics(),
      ),
      slivers: <Widget>[
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 17, 16, 18),
            child: Center(
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: years.length == 2 ? 226 : 310,
                ),
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Ui.light.withAlpha(205),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: Ui.soft.withAlpha(175),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    for (int i = 0; i < years.length; i++) ...<Widget>[
                      if (i > 0) const SizedBox(width: 4),
                      Expanded(
                        child: _ChoicePill(
                          selected: _selectedYear == years[i],
                          text: _fa(years[i]),
                          compact: true,
                          onTap: () => _selectYear(years[i]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          sliver: SliverLayoutBuilder(
            builder: (
              BuildContext context,
              constraints,
            ) {
              final double cardWidth =
                  (constraints.crossAxisExtent - 10) / 2;

              final double dayHeight = ((cardWidth - 16) / 7)
                  .clamp(21.0, 29.0)
                  .toDouble();

              final double monthHeight = 72 + dayHeight * 6;

              return SliverGrid(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                  mainAxisExtent: monthHeight,
                ),
                delegate: SliverChildBuilderDelegate(
                  (BuildContext context, int index) {
                    final int month = index + 1;

                    return _MonthCard(
                      key: ValueKey<String>('$_selectedYear-$month'),
                      year: _selectedYear,
                      month: month,
                      today: today,
                      dayHeight: dayHeight,
                      markedDays: markedDays,
                      onDayTap: _openDaySheet,
                    );
                  },
                  childCount: 12,
                ),
              );
            },
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 22, 16, 110),
            child: Column(
              children: <Widget>[
                _GradientButton(
                  label: 'افزودن مناسبت',
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: _openAddSheet,
                ),
                const SizedBox(height: 19),
                const _LunarDateNote(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CalendarHeartIcon extends StatelessWidget {
  const _CalendarHeartIcon();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 35,
      height: 37,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: <Widget>[
          const Icon(
            Icons.calendar_today_outlined,
            size: 30,
            color: Ui.ruby,
          ),
          const Positioned(
            top: 15,
            child: Icon(
              Icons.favorite_rounded,
              color: Ui.ruby,
              size: 13,
            ),
          ),
          Positioned(
            top: -2,
            right: -3,
            child: Container(
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Ui.background,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Ui.rose,
                size: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({
    required this.selected,
    required this.text,
    required this.onTap,
    this.icon,
    this.compact = false,
  });

  final bool selected;
  final String text;
  final VoidCallback onTap;
  final IconData? icon;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final Color foreground = selected ? Ui.white : Ui.ink;

    return Semantics(
      selected: selected,
      button: true,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 230),
        curve: Curves.easeOutCubic,
        height: compact ? 37 : 46,
        decoration: BoxDecoration(
          gradient: selected
              ? Ui.accent
              : const LinearGradient(
                  colors: <Color>[
                    Colors.transparent,
                    Colors.transparent,
                    Colors.transparent,
                  ],
                ),
          borderRadius: BorderRadius.circular(23),
          boxShadow: selected
              ? <BoxShadow>[
                  BoxShadow(
                    color: Ui.primary.withAlpha(38),
                    blurRadius: 11,
                    offset: const Offset(0, 4),
                  ),
                ]
              : const <BoxShadow>[],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(23),
          child: InkWell(
            borderRadius: BorderRadius.circular(23),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 7),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  if (icon != null) ...<Widget>[
                    Icon(
                      icon,
                      size: 18,
                      color: selected ? Ui.white : Ui.ruby,
                    ),
                    const SizedBox(width: 7),
                  ],
                  Flexible(
                    child: AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 180),
                      style: Ui.title.copyWith(
                        fontSize: compact ? 15 : 14,
                        color: foreground,
                      ),
                      child: Text(
                        text,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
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

class _NearestOccasionCard extends StatelessWidget {
  const _NearestOccasionCard({
    required this.occasion,
    required this.days,
    this.onDelete,
  });

  final _Occasion occasion;
  final int days;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Ui.rose.withAlpha(175),
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Ui.primary.withAlpha(48),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Stack(
          children: <Widget>[
            Positioned(
              left: -30,
              bottom: -60,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Ui.white.withAlpha(13),
                ),
              ),
            ),
            Positioned(
              left: 55,
              top: -75,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Ui.white.withAlpha(10),
                ),
              ),
            ),
            Positioned(
              right: -13,
              bottom: -35,
              child: Transform.rotate(
                angle: -.22,
                child: Icon(
                  Icons.favorite_border_rounded,
                  size: 115,
                  color: Ui.white.withAlpha(15),
                ),
              ),
            ),
            Positioned(
              left: 20,
              top: 19,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 17,
                color: Ui.white.withAlpha(145),
              ),
            ),
            Positioned(
              left: 105,
              bottom: 15,
              child: Icon(
                Icons.favorite_rounded,
                size: 11,
                color: Ui.white.withAlpha(100),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 18, 19),
              child: LayoutBuilder(
                builder: (
                  BuildContext context,
                  BoxConstraints constraints,
                ) {
                  final double illustrationSize =
                      (constraints.maxWidth * .29)
                          .clamp(72.0, 112.0)
                          .toDouble();

                  return Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: Ui.white.withAlpha(40),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Ui.white.withAlpha(50),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.auto_awesome_rounded,
                                    color: Ui.white,
                                    size: 14,
                                  ),
                                  const SizedBox(width: 5),
                                  Flexible(
                                    child: Text(
                                      'نزدیک‌ترین مناسبت',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Ui.label.copyWith(
                                        color: Ui.white,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _fa(occasion.name),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: Ui.heading.copyWith(
                                color: Ui.white,
                                fontSize: 21,
                                height: 1.55,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: <Widget>[
                                Icon(
                                  Icons.calendar_today_outlined,
                                  size: 15,
                                  color: Ui.white.withAlpha(235),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    occasion.date.formatted,
                                    style: Ui.note.copyWith(
                                      fontSize: 13,
                                      color: Ui.white.withAlpha(240),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerRight,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  const Icon(
                                    Icons.access_time_rounded,
                                    size: 23,
                                    color: Ui.white,
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    _countdownText(
                                      days,
                                      highlighted: true,
                                    ),
                                    style: Ui.hero.copyWith(
                                      color: Ui.white,
                                      fontSize: 24,
                                      height: 1.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (occasion.personal) ...<Widget>[
                              const SizedBox(height: 10),
                              const _PersonalLabel(highlighted: true),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          _HeroIllustration(
                            icon: occasion.icon,
                            size: illustrationSize,
                          ),
                          if (onDelete != null) ...<Widget>[
                            const SizedBox(height: 8),
                            _DeleteButton(
                              onPressed: onDelete!,
                              highlighted: true,
                            ),
                          ],
                        ],
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroIllustration extends StatelessWidget {
  const _HeroIllustration({
    required this.icon,
    required this.size,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size + 12,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: <Widget>[
          Transform.rotate(
            angle: -.15,
            child: Container(
              width: size * .88,
              height: size,
              decoration: BoxDecoration(
                color: Ui.white.withAlpha(30),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: Ui.white.withAlpha(50),
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: .09,
            child: Container(
              width: size * .88,
              height: size * .96,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[
                    Ui.white.withAlpha(235),
                    Ui.light.withAlpha(235),
                  ],
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Ui.white.withAlpha(180),
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Ui.wine.withAlpha(45),
                    blurRadius: 14,
                    offset: const Offset(0, 7),
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  icon,
                  size: size * .49,
                  color: Ui.primary,
                ),
              ),
            ),
          ),
          Positioned(
            top: 1,
            right: 0,
            child: Container(
              padding: const EdgeInsets.all(5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Ui.white,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: Ui.wine.withAlpha(22),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(
                Icons.favorite_rounded,
                size: size * .19,
                color: Ui.ruby,
              ),
            ),
          ),
          Positioned(
            left: 0,
            bottom: 3,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Ui.white,
              size: size * .24,
            ),
          ),
        ],
      ),
    );
  }
}

class _OccasionRow extends StatelessWidget {
  const _OccasionRow({
    super.key,
    required this.occasion,
    required this.days,
    this.onDelete,
  });

  final _Occasion occasion;
  final int days;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: Ui.panel(),
      padding: const EdgeInsets.fromLTRB(13, 14, 14, 14),
      child: LayoutBuilder(
        builder: (
          BuildContext context,
          BoxConstraints constraints,
        ) {
          final bool narrow = constraints.maxWidth < 300;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              _OccasionIcon(
                icon: occasion.icon,
                size: narrow ? 43 : 51,
              ),
              SizedBox(width: narrow ? 9 : 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _fa(occasion.name),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Ui.title.copyWith(
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: <Widget>[
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: Ui.muted,
                        ),
                        const SizedBox(width: 5),
                        Expanded(
                          child: Text(
                            occasion.date.formatted,
                            style: Ui.note.copyWith(
                              fontSize: narrow ? 11 : 12,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (occasion.personal) ...<Widget>[
                      const SizedBox(height: 6),
                      const _PersonalLabel(),
                    ],
                  ],
                ),
              ),
              SizedBox(width: narrow ? 6 : 9),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: narrow ? 91 : 116,
                    ),
                    padding: EdgeInsets.symmetric(
                      horizontal: narrow ? 9 : 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: Ui.light,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Ui.soft.withAlpha(90),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _countdownText(days),
                        maxLines: 1,
                        style: Ui.action.copyWith(
                          fontSize: 13,
                          color: Ui.primary,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ),
                  if (onDelete != null) ...<Widget>[
                    const SizedBox(height: 3),
                    _DeleteButton(onPressed: onDelete!),
                  ],
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _OccasionIcon extends StatelessWidget {
  const _OccasionIcon({
    required this.icon,
    this.size = 50,
  });

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: <Color>[
            Ui.background,
            Ui.light,
          ],
        ),
        border: Border.all(
          color: Ui.soft.withAlpha(130),
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Icon(
            icon,
            color: Ui.ruby,
            size: size * .51,
          ),
          Positioned(
            top: size * .13,
            right: size * .12,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: Ui.rose,
              size: size * .19,
            ),
          ),
        ],
      ),
    );
  }
}

class _PersonalLabel extends StatelessWidget {
  const _PersonalLabel({this.highlighted = false});

  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: highlighted ? Ui.white.withAlpha(40) : Ui.light,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: highlighted
              ? Ui.white.withAlpha(75)
              : Ui.soft.withAlpha(145),
        ),
      ),
      child: Text(
        'شخصی',
        style: Ui.label.copyWith(
          fontSize: 10.5,
          height: 1.35,
          color: highlighted ? Ui.white : Ui.wine,
        ),
      ),
    );
  }
}

class _DeleteButton extends StatelessWidget {
  const _DeleteButton({
    required this.onPressed,
    this.highlighted = false,
  });

  final VoidCallback onPressed;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'حذف مناسبت',
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(
        minWidth: 38,
        minHeight: 38,
      ),
      padding: const EdgeInsets.all(7),
      splashRadius: 20,
      icon: Icon(
        Icons.delete_outline_rounded,
        size: 21,
        color: highlighted ? Ui.white : Ui.ruby,
      ),
    );
  }
}

class _MonthCard extends StatelessWidget {
  const _MonthCard({
    super.key,
    required this.year,
    required this.month,
    required this.today,
    required this.dayHeight,
    required this.markedDays,
    required this.onDayTap,
  });

  final int year;
  final int month;
  final _JalaliDate today;
  final double dayHeight;
  final Map<_JalaliDate, List<_Occasion>> markedDays;
  final void Function(
    _JalaliDate date,
    List<_Occasion> occasions,
  ) onDayTap;

  @override
  Widget build(BuildContext context) {
    final int firstOffset =
        _JalaliDate(year, month, 1).saturdayBasedWeekday;

    final int totalDays = _JalaliDate.daysInMonth(year, month);

    final bool currentMonth =
        today.year == year && today.month == month;

    return Container(
      decoration: Ui.panel(mini: true),
      padding: const EdgeInsets.fromLTRB(7, 10, 7, 8),
      child: Column(
        children: <Widget>[
          SizedBox(
            height: 26,
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  _monthNames[month - 1],
                  style: Ui.title.copyWith(
                    color: currentMonth ? Ui.primary : Ui.ink,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 19,
            child: Row(
              children: <Widget>[
                for (int index = 0; index < 7; index++)
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _weekdays[index],
                          style: Ui.label.copyWith(
                            color: index == 6 ? Ui.ruby : Ui.muted,
                            fontSize: 11,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 2),
          for (int week = 0; week < 6; week++)
            SizedBox(
              height: dayHeight,
              child: Row(
                children: <Widget>[
                  for (int weekday = 0; weekday < 7; weekday++)
                    Expanded(
                      child: _buildDay(
                        week * 7 + weekday - firstOffset + 1,
                        weekday,
                        totalDays,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDay(int day, int weekday, int totalDays) {
    if (day < 1 || day > totalDays) {
      return const SizedBox.shrink();
    }

    final _JalaliDate date = _JalaliDate(year, month, day);

    final List<_Occasion> occasions =
        markedDays[date] ?? const <_Occasion>[];

    final bool marked = occasions.isNotEmpty;
    final bool isToday = date == today;
    final bool friday = weekday == 6;

    return _CalendarDay(
      date: date,
      dayHeight: dayHeight,
      isToday: isToday,
      isFriday: friday,
      marked: marked,
      occasionNames: occasions
          .map((_Occasion item) => _fa(item.name))
          .join('، '),
      onTap: marked ? () => onDayTap(date, occasions) : null,
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.dayHeight,
    required this.isToday,
    required this.isFriday,
    required this.marked,
    required this.occasionNames,
    required this.onTap,
  });

  final _JalaliDate date;
  final double dayHeight;
  final bool isToday;
  final bool isFriday;
  final bool marked;
  final String occasionNames;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final double circleSize = (dayHeight - 3)
        .clamp(17.0, 24.0)
        .toDouble();

    final Color numberColor = isToday
        ? Ui.wine
        : isFriday
            ? Ui.ruby
            : marked
                ? Ui.wine
                : Ui.ink;

    final String semanticsLabel = <String>[
      date.formatted,
      if (isToday) 'امروز',
      if (marked) occasionNames,
    ].join('، ');

    return Semantics(
      label: semanticsLabel,
      button: marked,
      selected: isToday,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          splashColor: Ui.soft,
          highlightColor: Ui.light,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: <Widget>[
              if (isToday)
                Align(
                  alignment: const Alignment(0, -.15),
                  child: Container(
                    width: circleSize,
                    height: circleSize,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Ui.blush,
                      border: Border.all(
                        color: Ui.rose,
                        width: .8,
                      ),
                    ),
                  ),
                ),
              Positioned.fill(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(1, 0, 1, 3),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _fa(date.day),
                        style: Ui.body.copyWith(
                          fontSize: 11.5,
                          height: 1.3,
                          color: numberColor,
                          fontWeight: isToday || marked
                              ? FontWeight.w800
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (marked)
                const Positioned(
                  bottom: 0,
                  child: Icon(
                    Icons.favorite_rounded,
                    color: Ui.primary,
                    size: 6.5,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 55),
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Ui.primary.withAlpha(43),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(28),
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: onPressed,
          splashColor: Ui.white.withAlpha(55),
          highlightColor: Ui.white.withAlpha(25),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              vertical: 14,
              horizontal: 20,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  icon,
                  color: Ui.white,
                  size: 24,
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Ui.button.copyWith(
                      fontSize: 16,
                      height: 1.5,
                    ),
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

class _LunarDateNote extends StatelessWidget {
  const _LunarDateNote();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Padding(
            padding: EdgeInsets.only(top: 3),
            child: Icon(
              Icons.info_outline_rounded,
              size: 15,
              color: Ui.muted,
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              _lunarNote,
              textAlign: TextAlign.center,
              style: Ui.note.copyWith(
                color: Ui.muted,
                fontSize: 11,
                height: 1.85,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetHandle extends StatelessWidget {
  const _SheetHandle();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 42,
        height: 5,
        decoration: BoxDecoration(
          color: Ui.soft,
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }
}

class _NewOccasion {
  const _NewOccasion({
    required this.name,
    required this.date,
  });

  final String name;
  final _JalaliDate date;
}

class _AddOccasionSheet extends StatefulWidget {
  const _AddOccasionSheet({required this.today});

  final _JalaliDate today;

  @override
  State<_AddOccasionSheet> createState() => _AddOccasionSheetState();
}

class _AddOccasionSheetState extends State<_AddOccasionSheet> {
  final TextEditingController _nameController = TextEditingController();
  final FocusNode _nameFocus = FocusNode();

  late int _year;
  late int _month;
  late int _day;

  String? _error;

  @override
  void initState() {
    super.initState();

    if (widget.today.year < 1405) {
      _year = 1405;
      _month = 1;
      _day = 1;
    } else if (widget.today.year > 1407) {
      _year = 1407;
      _month = 12;
      _day = _JalaliDate.daysInMonth(_year, _month);
    } else {
      _year = widget.today.year;
      _month = widget.today.month;
      _day = widget.today.day;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _updateDate({
    int? year,
    int? month,
    int? day,
  }) {
    setState(() {
      _year = year ?? _year;
      _month = month ?? _month;
      _day = day ?? _day;

      final int maxDay = _JalaliDate.daysInMonth(_year, _month);

      if (_day > maxDay) {
        _day = maxDay;
      }

      _error = null;
    });
  }

  void _showError(String message) {
    setState(() {
      _error = message;
    });

    final ScaffoldMessengerState? messenger =
        ScaffoldMessenger.maybeOf(context);

    if (messenger != null && Scaffold.maybeOf(context) != null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              message,
              textDirection: TextDirection.rtl,
              style: Ui.body.copyWith(color: Ui.white),
            ),
            backgroundColor: Ui.wine,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 2),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
    }
  }

  void _submit() {
    final String name = _nameController.text.trim();

    if (name.isEmpty) {
      _showError('لطفاً نام مناسبت را وارد کن.');
      _nameFocus.requestFocus();
      return;
    }

    final _JalaliDate date = _JalaliDate(_year, _month, _day);

    if (_year < 1405 || _year > 1407 || !date.isValid) {
      _showError('لطفاً یک تاریخ معتبر انتخاب کن.');
      return;
    }

    FocusScope.of(context).unfocus();

    Navigator.of(context).pop(
      _NewOccasion(
        name: _fa(name),
        date: date,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int maxDay = _JalaliDate.daysInMonth(_year, _month);
    final double keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: AnimatedPadding(
        padding: EdgeInsets.only(bottom: keyboardHeight),
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            keyboardDismissBehavior:
                ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const _SheetHandle(),
                const SizedBox(height: 21),
                Row(
                  children: <Widget>[
                    const _OccasionIcon(
                      icon: Icons.add_circle_outline_rounded,
                      size: 45,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'افزودن مناسبت',
                        style: Ui.heading,
                      ),
                    ),
                    IconButton(
                      tooltip: 'بستن',
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Ui.muted,
                        size: 23,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Text(
                  'نام مناسبت',
                  style: Ui.title.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 9),
                TextField(
                  controller: _nameController,
                  focusNode: _nameFocus,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.right,
                  textInputAction: TextInputAction.done,
                  keyboardType: TextInputType.text,
                  cursorColor: Ui.primary,
                  style: Ui.body,
                  maxLines: 1,
                  onChanged: (String value) {
                    if (_error != null && value.trim().isNotEmpty) {
                      setState(() {
                        _error = null;
                      });
                    }
                  },
                  onSubmitted: (_) {
                    _nameFocus.unfocus();
                  },
                  decoration: InputDecoration(
                    hintText: 'مثلاً سالگرد آشنایی',
                    hintStyle: Ui.note.copyWith(
                      fontSize: 13,
                      color: Ui.muted,
                    ),
                    prefixIcon: const Icon(
                      Icons.favorite_border_rounded,
                      color: Ui.ruby,
                      size: 22,
                    ),
                    filled: true,
                    fillColor: Ui.background,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 17,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(color: Ui.soft),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide(
                        color: Ui.soft.withAlpha(200),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: Ui.ruby,
                        width: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'تاریخ مناسبت',
                  style: Ui.title.copyWith(fontSize: 14),
                ),
                const SizedBox(height: 13),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(
                      flex: 8,
                      child: _DateDropdown(
                        label: 'روز',
                        value: _day,
                        values: List<int>.generate(
                          maxDay,
                          (int index) => index + 1,
                        ),
                        display: (int day) => _fa(day),
                        onChanged: (int day) {
                          _updateDate(day: day);
                        },
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 13,
                      child: _DateDropdown(
                        label: 'ماه',
                        value: _month,
                        values: List<int>.generate(
                          12,
                          (int index) => index + 1,
                        ),
                        display: (int month) => _monthNames[month - 1],
                        onChanged: (int month) {
                          _updateDate(month: month);
                        },
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      flex: 10,
                      child: _DateDropdown(
                        label: 'سال',
                        value: _year,
                        values: const <int>[1405, 1406, 1407],
                        display: (int year) => _fa(year),
                        onChanged: (int year) {
                          _updateDate(year: year);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 17),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: Ui.light.withAlpha(170),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Ui.soft.withAlpha(125),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      const Icon(
                        Icons.calendar_month_outlined,
                        size: 20,
                        color: Ui.ruby,
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          _JalaliDate(_year, _month, _day).formatted,
                          style: Ui.action.copyWith(
                            color: Ui.wine,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  child: _error == null
                      ? const SizedBox.shrink()
                      : Padding(
                          padding: const EdgeInsets.only(top: 13),
                          child: Semantics(
                            liveRegion: true,
                            child: Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: Ui.wine,
                                  size: 17,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _error!,
                                    style: Ui.note.copyWith(
                                      color: Ui.wine,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                ),
                const SizedBox(height: 26),
                _GradientButton(
                  label: 'ثبت مناسبت',
                  icon: Icons.check_circle_outline_rounded,
                  onPressed: _submit,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DateDropdown extends StatelessWidget {
  const _DateDropdown({
    required this.label,
    required this.value,
    required this.values,
    required this.display,
    required this.onChanged,
  });

  final String label;
  final int value;
  final List<int> values;
  final String Function(int value) display;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(right: 4, bottom: 7),
          child: Text(
            label,
            style: Ui.note.copyWith(
              color: Ui.muted,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Container(
          height: 54,
          padding: const EdgeInsets.symmetric(horizontal: 9),
          decoration: BoxDecoration(
            color: Ui.background,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: Ui.soft.withAlpha(200),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: value,
              isExpanded: true,
              alignment: AlignmentDirectional.centerStart,
              borderRadius: BorderRadius.circular(18),
              dropdownColor: Ui.white,
              menuMaxHeight: 300,
              focusColor: Colors.transparent,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                textDirection: TextDirection.ltr,
                size: 20,
                color: Ui.ruby,
              ),
              style: Ui.title.copyWith(
                fontSize: 13,
                color: Ui.ink,
              ),
              items: values.map((int item) {
                return DropdownMenuItem<int>(
                  value: item,
                  alignment: AlignmentDirectional.centerStart,
                  child: Directionality(
                    textDirection: TextDirection.rtl,
                    child: Text(
                      display(item),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Ui.body.copyWith(
                        fontSize: 13,
                        color: item == value ? Ui.primary : Ui.ink,
                        fontWeight: item == value
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
              selectedItemBuilder: (BuildContext context) {
                return values.map((int item) {
                  return Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        display(item),
                        maxLines: 1,
                        style: Ui.title.copyWith(fontSize: 13),
                      ),
                    ),
                  );
                }).toList();
              },
              onChanged: (int? selected) {
                if (selected != null) {
                  onChanged(selected);
                }
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _OccasionsBackgroundPainter extends CustomPainter {
  const _OccasionsBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final Paint dotPaint = Paint()
      ..color = Ui.rose.withAlpha(58)
      ..style = PaintingStyle.fill;

    final Paint outlinePaint = Paint()
      ..color = Ui.rose.withAlpha(50)
      ..strokeWidth = 1.15
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    final Paint sparklePaint = Paint()
      ..color = Ui.blush.withAlpha(95)
      ..style = PaintingStyle.fill;

    final double width = size.width;
    final double height = size.height;

    _drawHeart(
      canvas,
      Offset(width * .18, 56),
      11,
      outlinePaint,
    );

    _drawHeart(
      canvas,
      Offset(width * .88, height * .32),
      13,
      outlinePaint,
    );

    _drawHeart(
      canvas,
      Offset(width * .07, height * .67),
      9,
      outlinePaint,
    );

    _drawHeart(
      canvas,
      Offset(width * .83, height * .87),
      10,
      outlinePaint,
    );

    _drawCalendar(
      canvas,
      Offset(width * .055, height * .25),
      13,
      -.2,
      outlinePaint,
    );

    _drawCalendar(
      canvas,
      Offset(width * .955, height * .61),
      14,
      .16,
      outlinePaint,
    );

    _drawCalendar(
      canvas,
      Offset(width * .105, height * .93),
      12,
      -.14,
      outlinePaint,
    );

    _drawSparkle(
      canvas,
      Offset(width * .76, 23),
      4,
      sparklePaint,
    );

    _drawSparkle(
      canvas,
      Offset(width * .09, height * .42),
      4.5,
      sparklePaint,
    );

    _drawSparkle(
      canvas,
      Offset(width * .92, height * .76),
      4,
      sparklePaint,
    );

    _drawSparkle(
      canvas,
      Offset(width * .31, height * .89),
      3.5,
      sparklePaint,
    );

    final List<Offset> dots = <Offset>[
      Offset(width * .11, 13),
      Offset(width * .29, 40),
      Offset(width * .69, 67),
      Offset(width * .94, 35),
      Offset(width * .04, height * .12),
      Offset(width * .54, height * .19),
      Offset(width * .97, height * .24),
      Offset(width * .03, height * .36),
      Offset(width * .96, height * .45),
      Offset(width * .08, height * .53),
      Offset(width * .91, height * .55),
      Offset(width * .035, height * .74),
      Offset(width * .97, height * .84),
      Offset(width * .21, height * .95),
      Offset(width * .72, height * .96),
    ];

    for (int i = 0; i < dots.length; i++) {
      canvas.drawCircle(
        dots[i],
        i % 3 == 0 ? 1.7 : 1.15,
        dotPaint,
      );
    }
  }

  void _drawHeart(
    Canvas canvas,
    Offset center,
    double size,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-.16);

    final Path path = Path()
      ..moveTo(0, size * .43)
      ..cubicTo(
        -size * .1,
        size * .32,
        -size * .55,
        size * .04,
        -size * .48,
        -size * .22,
      )
      ..cubicTo(
        -size * .42,
        -size * .48,
        -size * .13,
        -size * .48,
        0,
        -size * .3,
      )
      ..cubicTo(
        size * .13,
        -size * .48,
        size * .42,
        -size * .48,
        size * .48,
        -size * .22,
      )
      ..cubicTo(
        size * .55,
        size * .04,
        size * .1,
        size * .32,
        0,
        size * .43,
      )
      ..close();

    canvas.drawPath(path, paint);
    canvas.restore();
  }

  void _drawSparkle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final Path path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * .15,
        center.dy - radius * .15,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * .15,
        center.dy + radius * .15,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * .15,
        center.dy + radius * .15,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * .15,
        center.dy - radius * .15,
        center.dx,
        center.dy - radius,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  void _drawCalendar(
    Canvas canvas,
    Offset center,
    double size,
    double rotation,
    Paint paint,
  ) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    final Rect rect = Rect.fromCenter(
      center: Offset.zero,
      width: size,
      height: size * .9,
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        rect,
        Radius.circular(size * .17),
      ),
      paint,
    );

    canvas.drawLine(
      Offset(-size * .47, -size * .13),
      Offset(size * .47, -size * .13),
      paint,
    );

    canvas.drawLine(
      Offset(-size * .23, -size * .56),
      Offset(-size * .23, -size * .32),
      paint,
    );

    canvas.drawLine(
      Offset(size * .23, -size * .56),
      Offset(size * .23, -size * .32),
      paint,
    );

    canvas.drawCircle(
      Offset(-size * .19, size * .13),
      .5,
      paint,
    );

    canvas.drawCircle(
      Offset(size * .15, size * .13),
      .5,
      paint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _OccasionsBackgroundPainter oldDelegate,
  ) {
    return false;
  }
}
