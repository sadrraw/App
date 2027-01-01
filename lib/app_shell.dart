import 'package:flutter/material.dart';

import 'pages/chatbot_page.dart';
import 'pages/daily_question_page.dart';
import 'pages/day_counter_page.dart';
import 'pages/dorhami_page.dart';
import 'pages/games_web_page.dart';
import 'pages/home_page.dart';
import 'pages/memories_page.dart';
import 'pages/occasions_page.dart';
import 'pages/partner_chat_page.dart';
import 'pages/pet_web_page.dart';
import 'pages/places_page.dart';
import 'pages/settings_page.dart';
import 'pages/shop_page.dart';
import 'theme.dart';
import 'widgets/bottom_nav_bar.dart';
import 'widgets/pattern_background.dart';
import 'widgets/section_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  Section? _mainSection;
  Section? _drawerSection;
  Section? _returnSection;
  bool _sheetOpen = false;
  bool _dorhamiOpen = false;
  bool _petOpen = false;
  bool _gamesOpen = false;
  bool _dailyOpen = false;
  bool _dayCounterOpen = false;
  bool _memoriesOpen = false;
  bool _showingDrawer = false;
  bool _petEverOpened = false;
  bool _gamesEverOpened = false;
  // Keyboard height reported by the games iframe (web): the browser
  // shrinks the viewport, which would lift the nav bar above the
  // keyboard; we push it back down so it stays at the screen bottom.
  final ValueNotifier<double> _gamesKeyboardInset = ValueNotifier(0);

  late final AnimationController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 270),
      reverseDuration: const Duration(milliseconds: 220),
    )..addStatusListener((status) {
        if (status == AnimationStatus.dismissed && mounted) {
          setState(() {});
        }
      });
  }

  @override
  void dispose() {
    _sheetController.dispose();
    _gamesKeyboardInset.dispose();
    super.dispose();
  }

  bool get _drawerOpen =>
      _drawerSection != null ||
      _dorhamiOpen ||
      _petOpen ||
      _gamesOpen ||
      _dailyOpen ||
      _dayCounterOpen ||
      _memoriesOpen;

  bool get _sheetVisible => _sheetOpen || !_sheetController.isDismissed;

  int get _pageIndex {
    if (!_showingDrawer) {
      switch (_mainSection) {
        case Section.shop:
          return 1;
        case Section.places:
          return 2;
        case Section.chat:
          return 3;
        case Section.occasions:
          return 4;
        case Section.settings:
        case null:
          return 0;
      }
    }
    if (_memoriesOpen) return 12;
    if (_dayCounterOpen) return 11;
    if (_dailyOpen) return 10;
    if (_gamesOpen) return 9;
    if (_petOpen) return 8;
    if (_dorhamiOpen) return 7;
    if (_drawerSection == Section.occasions) return 5;
    if (_drawerSection == Section.settings) return 6;

    switch (_mainSection) {
      case Section.shop:
        return 1;
      case Section.places:
        return 2;
      case Section.chat:
        return 3;
      case Section.occasions:
        return 4;
      case Section.settings:
      case null:
        return 0;
    }
  }

  Section? get _bottomNavigationSection {
    if (_sheetVisible || (_drawerOpen && _showingDrawer))
      return Section.settings;
    return _mainSection;
  }

  void _clearTransientUi() {
    FocusManager.instance.primaryFocus?.unfocus();
    ScaffoldMessenger.of(context).clearSnackBars();
  }

  void _open(Section section) {
    _clearTransientUi();

    if (section == Section.settings) {
      _toggleSheet();
      return;
    }

    _dismissSheetImmediately();
    setState(() {
      _showingDrawer = false;
      _mainSection = section;
      // Back from a kept امکانات section returns to the latest main
      // section the user visited, not a stale earlier one.
      if (_drawerOpen) _returnSection = section;
    });
  }

  void _home() {
    _clearTransientUi();
    _dismissSheetImmediately();
    setState(() {
      _showingDrawer = false;
      _mainSection = null;
      if (_drawerOpen) _returnSection = null;
    });
  }

  void _toggleSheet() {
    // امکانات always opens the list to choose a section; a kept
    // section's state survives and its row returns to it.
    if (_sheetOpen) {
      _closeSheet();
      return;
    }
    _clearTransientUi();
    setState(() => _sheetOpen = true);
    _sheetController.forward();
  }

  void _closeSheet() {
    if (!_sheetOpen && _sheetController.isDismissed) return;
    if (_sheetOpen) {
      setState(() => _sheetOpen = false);
    }
    _sheetController.reverse();
  }

  void _dismissSheetImmediately() {
    _sheetOpen = false;
    if (!_sheetController.isDismissed) {
      _sheetController.reset();
    }
  }

  void _openDrawerPage(Section section) {
    _clearTransientUi();

    if (section != Section.occasions && section != Section.settings) {
      return;
    }

    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = section;
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = false;
      _memoriesOpen = false;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openDorhami() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = true;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = false;
      _memoriesOpen = false;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openPet() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = false;
      _petOpen = true;
      _petEverOpened = true;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = false;
      _memoriesOpen = false;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openGames() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = true;
      _gamesEverOpened = true;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openDaily() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = true;
      _dayCounterOpen = false;
      _memoriesOpen = false;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openDayCounter() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = true;
      _memoriesOpen = false;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _openMemories() {
    _clearTransientUi();
    setState(() {
      if (!_showingDrawer) _returnSection = _mainSection;
      _drawerSection = null;
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = false;
      _memoriesOpen = true;
      _showingDrawer = true;
      _sheetOpen = false;
    });
    _sheetController.reverse();
  }

  void _leaveDrawer() {
    _clearTransientUi();
    setState(() {
      _dorhamiOpen = false;
      _petOpen = false;
      _gamesOpen = false;
      _dailyOpen = false;
      _dayCounterOpen = false;
      _memoriesOpen = false;
      _drawerSection = null;
      _showingDrawer = false;
      _mainSection = _returnSection;
      _returnSection = null;
    });
  }

  void _demoEntry() {
    _clearTransientUi();
    final wasSheet = _sheetVisible;
    _closeSheet();

    Future<void>.delayed(Duration(milliseconds: wasSheet ? 260 : 0), () {
      if (!mounted) return;
      notice(
        context,
        'این بخش در نسخه نمایشی هنوز فعال نیست',
      );
    });
  }

  void _handleBack() {
    if (_sheetVisible) {
      _closeSheet();
      return;
    }

    if (_drawerOpen && _showingDrawer) {
      _leaveDrawer();
      return;
    }

    if (_mainSection != null) {
      _home();
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<void>(
      canPop: !_sheetVisible &&
          !(_drawerOpen && _showingDrawer) &&
          _mainSection == null,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _handleBack();
      },
      child: ValueListenableBuilder<double>(
        valueListenable: _gamesKeyboardInset,
        builder: (context, gamesKb, _) {
          final kb = (_pageIndex == 8 || _pageIndex == 9) ? gamesKb : 0.0;
          return Scaffold(
            resizeToAvoidBottomInset: false,
            // Body ends above the nav bar: on web the pet/games iframe
            // would otherwise cover the bar and swallow its taps. While
            // the games keyboard is open the bar is behind the keyboard,
            // so the body may extend to the keyboard's top edge.
            extendBody: kb > 0,
            body: Stack(
              children: [
                const Positioned.fill(child: PatternBackground()),
                IndexedStack(
                  index: _pageIndex,
                  children: [
                    // Flutter pages lift above the keyboard; the bottom
                    // navigation itself stays fixed at the screen bottom.
                    // The pet/games iframes handle the keyboard internally.
                    for (final child in <Widget>[
                      HomePage(
                        onOpen: _open,
                        onDorhami: _openDorhami,
                        onOccasions: () => _openDrawerPage(Section.occasions),
                        onPet: _openPet,
                        onGames: _openGames,
                        onDaily: _openDaily,
                        onDayCounter: _openDayCounter,
                        onMemories: _openMemories,
                        onDemoEntry: _demoEntry,
                      ),
                      ShopPage(onHome: _home, onAsk: () => _open(Section.chat)),
                      PlacesPage(onHome: _home),
                      ChatbotPage(onHome: _home, onOpen: _open),
                      PartnerChatPage(
                        onHome: _home,
                        onPet: _openPet,
                        onGames: _openGames,
                        onDaily: _openDaily,
                        onDayCounter: _openDayCounter,
                        onMemories: _openMemories,
                        onOccasions: () => _openDrawerPage(Section.occasions),
                      ),
                      OccasionsPage(onHome: _leaveDrawer),
                      SettingsPage(onHome: _leaveDrawer),
                      DorhamiPage(onBack: _leaveDrawer),
                    ])
                      Padding(
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.viewInsetsOf(context).bottom,
                        ),
                        child: child,
                      ),
                    _petEverOpened
                        ? PetWebPage(
                            onBack: _leaveDrawer,
                            hidden: _pageIndex != 8,
                            covered: _sheetVisible,
                            onKeyboardInset: (v) =>
                                _gamesKeyboardInset.value = v,
                          )
                        : const SizedBox.shrink(),
                    _gamesEverOpened
                        ? GamesWebPage(
                            onBack: _leaveDrawer,
                            hidden: _pageIndex != 9,
                            covered: _sheetVisible,
                            onKeyboardInset: (v) =>
                                _gamesKeyboardInset.value = v,
                          )
                        : const SizedBox.shrink(),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: DailyQuestionPage(onHome: _leaveDrawer),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: DayCounterPage(onHome: _leaveDrawer),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.viewInsetsOf(context).bottom,
                      ),
                      child: MemoriesPage(onHome: _leaveDrawer),
                    ),
                  ],
                ),
                if (_sheetVisible)
                  Positioned.fill(
                    child: AnimatedBuilder(
                      animation: _sheetController,
                      builder: (context, child) {
                        final progress = Curves.easeOut.transform(
                          _sheetController.value,
                        );

                        return Stack(
                          children: [
                            Positioned.fill(
                              child: Opacity(
                                opacity: .32 * progress,
                                // Listener, not a tap recognizer: a scrim
                                // tap recognizer can steal sheet row taps
                                // in the gesture arena. Only taps above
                                // the sheet (top ~22%) close it.
                                child: Listener(
                                  behavior: HitTestBehavior.opaque,
                                  onPointerDown: (d) {
                                    if (d.position.dy <
                                        MediaQuery.sizeOf(context).height *
                                            0.22) {
                                      _closeSheet();
                                    }
                                  },
                                  child: const ColoredBox(color: Ui.ink),
                                ),
                              ),
                            ),
                            Align(
                              alignment: Alignment.bottomCenter,
                              child: FractionalTranslation(
                                translation: Offset(0, 1 - progress),
                                child: child,
                              ),
                            ),
                          ],
                        );
                      },
                      child: _FeaturesSheet(
                        onClose: _closeSheet,
                        onDrawerPage: _openDrawerPage,
                        onDorhami: _openDorhami,
                        onPet: _openPet,
                        onGames: _openGames,
                        onDaily: _openDaily,
                        onDayCounter: _openDayCounter,
                        onMemories: _openMemories,
                        onDemoEntry: _demoEntry,
                      ),
                    ),
                  ),
              ],
            ),
            bottomNavigationBar: Transform.translate(
              // Fixed at the physical bottom: when the games keyboard
              // shrinks the viewport, push the bar back down behind it.
              offset: Offset(0, kb),
              child: BottomNavBar(
                active: _bottomNavigationSection,
                onOpen: _open,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FeaturesSheet extends StatelessWidget {
  const _FeaturesSheet({
    required this.onClose,
    required this.onDrawerPage,
    required this.onDorhami,
    required this.onPet,
    required this.onGames,
    required this.onDaily,
    required this.onDayCounter,
    required this.onMemories,
    required this.onDemoEntry,
  });

  final VoidCallback onClose;
  final ValueChanged<Section> onDrawerPage;
  final VoidCallback onDorhami;
  final VoidCallback onPet;
  final VoidCallback onGames;
  final VoidCallback onDaily;
  final VoidCallback onDayCounter;
  final VoidCallback onMemories;
  final VoidCallback onDemoEntry;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxHeight = constraints.maxHeight * .78;

        return Padding(
          padding: const EdgeInsets.fromLTRB(Ui.sm, 0, Ui.sm, Ui.sm),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxHeight: maxHeight),
            child: Material(
              color: Ui.white,
              elevation: 0,
              borderRadius: const BorderRadius.all(
                Radius.circular(20),
              ),
              clipBehavior: Clip.antiAlias,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Ui.white,
                  border: Border.all(color: Ui.stroke),
                  borderRadius: const BorderRadius.all(
                    Radius.circular(20),
                  ),
                  boxShadow: Ui.raised,
                ),
                child: _SheetContent(
                  onClose: onClose,
                  onDrawerPage: onDrawerPage,
                  onDorhami: onDorhami,
                  onPet: onPet,
                  onGames: onGames,
                  onDaily: onDaily,
                  onDayCounter: onDayCounter,
                  onMemories: onMemories,
                  onDemoEntry: onDemoEntry,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SheetContent extends StatefulWidget {
  const _SheetContent({
    required this.onClose,
    required this.onDrawerPage,
    required this.onDorhami,
    required this.onPet,
    required this.onGames,
    required this.onDaily,
    required this.onDayCounter,
    required this.onMemories,
    required this.onDemoEntry,
  });

  final VoidCallback onClose;
  final ValueChanged<Section> onDrawerPage;
  final VoidCallback onDorhami;
  final VoidCallback onPet;
  final VoidCallback onGames;
  final VoidCallback onDaily;
  final VoidCallback onDayCounter;
  final VoidCallback onMemories;
  final VoidCallback onDemoEntry;

  @override
  State<_SheetContent> createState() => _SheetContentState();
}

class _SheetContentState extends State<_SheetContent> {
  double _dragDistance = 0;

  void _dragStart(DragStartDetails details) {
    _dragDistance = 0;
  }

  void _dragUpdate(DragUpdateDetails details) {
    if (details.primaryDelta != null && details.primaryDelta! > 0) {
      _dragDistance += details.primaryDelta!;
    }
  }

  void _dragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_dragDistance > 90 || velocity > 700) {
      widget.onClose();
    }
    _dragDistance = 0;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragStart: _dragStart,
            onVerticalDragUpdate: _dragUpdate,
            onVerticalDragEnd: _dragEnd,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Ui.sm,
                Ui.sm,
                Ui.sm,
                Ui.xs,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 42,
                          height: 4,
                          decoration: const ShapeDecoration(
                            color: Ui.soft,
                            shape: StadiumBorder(),
                          ),
                        ),
                        Ui.gap,
                        const Text(
                          'امکانات',
                          style: Ui.heading,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                    Positioned(
                      right: 0,
                      child: IconButton(
                        tooltip: 'بستن',
                        onPressed: widget.onClose,
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Ui.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                Ui.md,
                Ui.xs,
                Ui.md,
                Ui.lg,
              ),
              child: Column(
                children: [
                  _FeatureRow(
                    icon: Icons.groups_outlined,
                    title: 'دورهمی',
                    onTap: widget.onDorhami,
                  ),
                  _FeatureRow(
                    icon: Icons.event_outlined,
                    title: 'مناسبت‌ها',
                    onTap: () => widget.onDrawerPage(Section.occasions),
                  ),
                  _FeatureRow(
                    icon: Icons.pets_rounded,
                    title: 'پت مشترک',
                    onTap: widget.onPet,
                  ),
                  _FeatureRow(
                    icon: Icons.sports_esports_outlined,
                    title: 'بازی دونفره',
                    onTap: widget.onGames,
                  ),
                  _FeatureRow(
                    icon: Icons.question_answer_outlined,
                    title: 'سؤال روزانه',
                    onTap: widget.onDaily,
                  ),
                  _FeatureRow(
                    icon: Icons.auto_stories_outlined,
                    title: 'خاطره‌ها',
                    onTap: widget.onMemories,
                  ),
                  _FeatureRow(
                    icon: Icons.calendar_month_outlined,
                    title: 'شمارش روزهای رابطه',
                    onTap: widget.onDayCounter,
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: Ui.xs),
                    child: Divider(color: Ui.stroke, height: 1),
                  ),
                  _FeatureRow(
                    icon: Icons.storefront_outlined,
                    title: 'افزودن کسب‌وکار',
                    onTap: widget.onDemoEntry,
                  ),
                  _FeatureRow(
                    icon: Icons.settings_outlined,
                    title: 'تنظیمات',
                    onTap: () => widget.onDrawerPage(Section.settings),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: Ui.xs),
                    child: Text('نسخه تست kbpet',
                        textAlign: TextAlign.center, style: Ui.note),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  const _FeatureRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: title,
      child: InkWell(
        borderRadius: Ui.small,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Ui.sm,
            vertical: Ui.xs,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: Ui.panel(
                  gradient: Ui.botTile,
                  mini: true,
                ),
                child: Icon(icon, color: Ui.wine, size: 24),
              ),
              Ui.across,
              Expanded(
                child: Text(
                  title,
                  style: Ui.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const Icon(
                Icons.chevron_left_rounded,
                color: Ui.muted,
                textDirection: TextDirection.ltr,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
