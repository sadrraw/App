import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../theme.dart';
import 'daily_question_bank.dart';

const String _partnerName = 'سارا';

// Demo only: the real partner answer and shared sync arrive with the backend.
// Until then this stand-in is used, and it is never built before the user submits.
const String _demoPartnerAnswer =
    'دوست دارم این را با هم تجربه کنیم و کنار هم ازش لذت ببریم.';

/// Converts every visible dynamic number to Persian digits.
String _fa(Object value) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  return value.toString().replaceAllMapped(
        RegExp('[0-9]'),
        (m) => digits[int.parse(m[0]!)],
      );
}

/// Calendar day number from the local date only (safe across time zones / DST).
int _dayFor(DateTime now) => DateTime.utc(now.year, now.month, now.day)
    .difference(DateTime.utc(1970))
    .inDays;

int _slotFor(DateTime now) => _dayFor(now) * 2 + (now.hour >= 12 ? 1 : 0);

Duration _untilNextSlot(DateTime now) {
  final next = now.hour < 12
      ? DateTime(now.year, now.month, now.day, 12)
      : DateTime(now.year, now.month, now.day + 1);
  final left = next.difference(now);
  return left.isNegative ? Duration.zero : left;
}

class DailyQuestionPage extends StatefulWidget {
  const DailyQuestionPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<DailyQuestionPage> createState() => _DailyQuestionPageState();
}

class _DailyQuestionPageState extends State<DailyQuestionPage>
    with WidgetsBindingObserver {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();
  final ScrollController _scroll = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  final GlobalKey _fieldKey = GlobalKey();
  final GlobalKey _buttonKey = GlobalKey();

  late int _slot;
  String? _answer; // null until both answers are revealed
  bool _editing = false;
  int _streak = 7; // demo seed
  late int _lastStreakDay; // last calendar day counted in the streak
  DateTime? _lastSubmit;
  bool _followedKeyboard = false;
  Timer? _clock;
  Offset? _pointerDownAt;
  DateTime? _pointerDownTime;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _slot = _slotFor(now);
    _lastStreakDay = _dayFor(now) - 1;
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_onFocusChange);
    _clock = Timer.periodic(const Duration(seconds: 15), (_) => _sync());
    WidgetsBinding.instance.addPostFrameCallback((_) => _followKeyboard());
  }

  @override
  void dispose() {
    _clock?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _focus.removeListener(_onFocusChange);
    _controller.dispose();
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Rolls over to a new slot, expires the streak, refreshes the countdown.
  void _sync() {
    if (!mounted) return;
    final now = DateTime.now();
    final slot = _slotFor(now);
    setState(() {
      if (slot != _slot) {
        // Text typed for the old question must never reach the new one.
        _focus.unfocus();
        _controller.clear();
        _slot = slot;
        _answer = null;
        _editing = false;
      }
      // A whole calendar day passed without a completed answer.
      if (_dayFor(now) - _lastStreakDay > 1) _streak = 0;
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  @override
  void didChangeMetrics() => _scheduleKeyboardFollow();

  void _onFocusChange() {
    if (_focus.hasFocus) _scheduleKeyboardFollow();
  }

  void _scheduleKeyboardFollow() {
    if (!mounted) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _followKeyboard());
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  // The viewport may extend behind the keyboard (there is no Scaffold here), so
  // a plain ensureVisible could leave the button hidden. The offset is measured
  // against the keyboard's top edge instead.
  void _followKeyboard() {
    if (!mounted || !_scroll.hasClients) return;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;

    if (keyboard <= 0) {
      if (_followedKeyboard) {
        _followedKeyboard = false;
        _animateTo(0);
      }
      return;
    }

    final viewport = _viewportKey.currentContext?.findRenderObject();
    final button = _buttonKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || button is! RenderBox) {
      return;
    }
    _followedKeyboard = true;

    final viewTop = viewport.localToGlobal(Offset.zero).dy;
    final viewBottom = viewTop + viewport.size.height;
    final keyboardTop = media.size.height - keyboard;
    final visibleBottom = keyboardTop < viewBottom ? keyboardTop : viewBottom;
    final buttonBottom = button.localToGlobal(Offset(0, button.size.height)).dy;

    // Scroll the full distance: capping this to keep the field near the top
    // left an empty background band between the button and the keyboard.
    final delta = buttonBottom - (visibleBottom - 12);
    final target = (_scroll.offset + delta)
        .clamp(0.0, _scroll.position.maxScrollExtent)
        .toDouble();
    if ((target - _scroll.offset).abs() >= 0.5) _scroll.jumpTo(target);
  }

  void _animateTo(double offset) {
    final target =
        offset.clamp(0.0, _scroll.position.maxScrollExtent).toDouble();
    if ((target - _scroll.offset).abs() < 0.5) return;
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
    );
  }

  bool get _justSubmitted =>
      _lastSubmit != null &&
      DateTime.now().difference(_lastSubmit!) <
          const Duration(milliseconds: 600);

  void _submit() {
    if (_justSubmitted || (_answer != null && !_editing)) return;
    final slotAtSubmit = _slot;
    final now = DateTime.now();
    if (_slotFor(now) != slotAtSubmit) {
      _sync();
      _notify('سؤال جدیدی باز شده است');
      return;
    }
    final text = _controller.text.trim();
    _focus.unfocus();
    if (text.isEmpty) {
      _warnEmpty();
      return;
    }
    ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    _lastSubmit = now;
    setState(() {
      _answer = text;
      _editing = false;
      final today = _dayFor(now);
      if (today > _lastStreakDay) {
        _streak = today - _lastStreakDay > 1 ? 1 : _streak + 1;
        _lastStreakDay = today;
      }
    });
  }

  void _warnEmpty() => _notify('اول جوابت را بنویس');

  void _notify(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
    // showSnackBar asserts when no Scaffold is registered.
    if (messenger == null || Scaffold.maybeOf(context) == null) return;
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          textAlign: TextAlign.center,
          style: Ui.button,
        ),
        backgroundColor: Ui.ink,
        behavior: SnackBarBehavior.floating,
        // Floats clear of the shell's bottom navigation bar.
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _edit() {
    final saved = _answer;
    if (saved == null || _justSubmitted) return;
    _controller.value = TextEditingValue(
      text: saved,
      selection: TextSelection.collapsed(offset: saved.length),
    );
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _editing) _focus.requestFocus();
    });
  }

  bool _insideKey(GlobalKey key, Offset global) {
    final box = key.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return false;
    final topLeft = box.localToGlobal(Offset.zero);
    return (topLeft & box.size).contains(global);
  }

  void _dismiss() {
    _focus.unfocus();
    // An untouched edit closes. A changed draft stays in the field.
    final draft = _controller.text.trim();
    if (_editing && (draft.isEmpty || draft == _answer)) {
      setState(() => _editing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final keyboardOpen = keyboard > 0;
    final keyboardTop = media.size.height - keyboard;
    final count = dailyQuestionBank.length;
    final question = dailyQuestionBank[(_slot % count + count) % count];

    return _KeyboardViewport(
      keyboardOpen: keyboardOpen,
      keyboardTop: keyboardTop,
      child: Material(
        color: Ui.background,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final viewportHeight = constraints.maxHeight;
            final hiddenByKeyboard = keyboardOpen
                ? (viewportHeight - keyboardTop)
                    .clamp(0.0, double.infinity)
                    .toDouble()
                : 0.0;
            final bottomPadding =
                keyboardOpen ? hiddenByKeyboard + 12.0 : 16.0;
            final safeTop = media.padding.top;
            // Keyboard open: natural height only, so the scroll view really
            // can scroll field+button above the keyboard (no blank band).
            final minContentHeight = keyboardOpen
                ? 0.0
                : (viewportHeight - safeTop - 8 - bottomPadding)
                    .clamp(0.0, double.infinity)
                    .toDouble();

            return SafeArea(
              bottom: false,
              // A Listener, not a tap GestureDetector: only a real tap
              // (almost no movement) dismisses the keyboard. Dragging to
              // scroll while the keyboard is open must never close it.
              child: Listener(
                behavior: HitTestBehavior.translucent,
                onPointerDown: (event) {
                  _pointerDownAt = event.position;
                  _pointerDownTime = DateTime.now();
                },
                onPointerUp: (event) {
                  final downAt = _pointerDownAt;
                  final downTime = _pointerDownTime;
                  _pointerDownAt = null;
                  _pointerDownTime = null;
                  if (downAt == null || downTime == null) return;
                  final moved = (event.position - downAt).distance;
                  final held = DateTime.now().difference(downTime);
                  if (moved > 10 || held > const Duration(milliseconds: 400)) {
                    return;
                  }
                  if (_insideKey(_fieldKey, event.position) ||
                      _insideKey(_buttonKey, event.position)) {
                    return;
                  }
                  _dismiss();
                },
                onPointerCancel: (_) {
                  _pointerDownAt = null;
                  _pointerDownTime = null;
                },
                child: Stack(
                  key: _viewportKey,
                  fit: StackFit.expand,
                  children: [
                    // Painted behind the scroll view; adds no scroll height.
                    const IgnorePointer(
                      child: CustomPaint(painter: _BackdropPainter()),
                    ),
                    SingleChildScrollView(
                      controller: _scroll,
                      physics: const ClampingScrollPhysics(),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.manual,
                      padding: EdgeInsets.fromLTRB(
                        16,
                        8,
                        16,
                        bottomPadding,
                      ),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: LayoutBuilder(
                            builder: (context, box) {
                              final width = box.maxWidth;
                              final content = ConstrainedBox(
                                constraints:
                                    BoxConstraints(minHeight: minContentHeight),
                                child: IntrinsicHeight(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      _header(),
                                      const SizedBox(height: 7),
                                      const Spacer(),
                                      _questionCard(question),
                                      const SizedBox(height: 8),
                                      const Spacer(),
                                      AnimatedSize(
                                        duration:
                                            const Duration(milliseconds: 320),
                                        curve: Curves.easeOutCubic,
                                        alignment: Alignment.topCenter,
                                        child: _answerArea(),
                                      ),
                                      const SizedBox(height: 7),
                                      const Spacer(),
                                      _countdownCard(),
                                      const SizedBox(height: 8),
                                      const Spacer(),
                                      _streakCard(),
                                      const SizedBox(height: 10),
                                      const Spacer(),
                                      KeyedSubtree(
                                        key: _buttonKey,
                                        child: _button(),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                              // Never shrink the whole page to fit: on short
                              // screens it scrolls as real content instead.
                              return SizedBox(width: width, child: content);
                            },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _header() {
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'بازگشت',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              _focus.unfocus();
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
                    border: Border.all(color: Ui.soft),
                    boxShadow: [
                      BoxShadow(
                        color: Ui.primary.withAlpha(28),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    color: Ui.ink,
                    size: 26,
                  ),
                ),
              ),
            ),
          ),
        ),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'سؤال روزانه',
                      style: Ui.hero.copyWith(fontSize: 25, height: 1.25),
                    ),
                    const SizedBox(width: 6),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 13),
                      child: Icon(
                        Icons.favorite_rounded,
                        size: 18,
                        color: Ui.rose,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'هر ۱۲ ساعت یک سؤال جدید',
                  style: Ui.note.copyWith(fontSize: 13, height: 1.3),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 44), // balances the back button
      ],
    );
  }

  Widget _questionCard(DailyQuestionItem question) {
    final radius = BorderRadius.circular(24);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Ui.light, Ui.soft, Ui.blush],
        ),
        borderRadius: radius,
        border: Border.all(color: Ui.white.withAlpha(200)),
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(30),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned(
              left: -18,
              top: 54,
              child: Icon(
                Icons.favorite_rounded,
                size: 84,
                color: Ui.white.withAlpha(80),
              ),
            ),
            Positioned(
              left: 22,
              top: 18,
              child: Icon(
                Icons.favorite_border_rounded,
                size: 20,
                color: Ui.white.withAlpha(220),
              ),
            ),
            Positioned(
              right: 14,
              top: 132,
              child: Icon(
                Icons.favorite_rounded,
                size: 15,
                color: Ui.ruby.withAlpha(90),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Start = right in RTL.
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _statusPill(),
                  ),
                  const SizedBox(height: 3),
                  Center(child: _couple()),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      question.text,
                      textAlign: TextAlign.center,
                      style: Ui.heading.copyWith(fontSize: 21.5, height: 1.4),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    question.category,
                    textAlign: TextAlign.center,
                    style: Ui.note.copyWith(fontSize: 12.5, height: 1.3),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusPill() {
    final answered = _answer != null;
    return Container(
      constraints: const BoxConstraints(minHeight: 30),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: Ui.white.withAlpha(235),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ui.soft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              answered ? 'جواب دادید' : 'سؤال جدید',
              style: Ui.action.copyWith(fontSize: 12.5, height: 1.3),
            ),
          ),
          const SizedBox(width: 5),
          Icon(
            answered ? Icons.check_circle_rounded : Icons.auto_awesome_rounded,
            size: 14,
            color: Ui.ruby,
          ),
        ],
      ),
    );
  }

  Widget _couple() {
    // Real profile photos (or ready-made avatars) replace these initial
    // circles when accounts connect.
    return SizedBox(
      width: 100,
      height: 58,
      child: Stack(
        children: [
          const Positioned(
            right: 0,
            top: 0,
            child: _Avatar(letter: 'ش', size: 52),
          ),
          const Positioned(
            left: 0,
            top: 0,
            child: _Avatar(letter: 'س', size: 52),
          ),
          Positioned(
            left: 35,
            bottom: 0,
            child: Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Ui.pink,
                shape: BoxShape.circle,
                border: Border.all(color: Ui.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: Ui.primary.withAlpha(45),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Icon(Icons.favorite_rounded, size: 16, color: Ui.ruby),
            ),
          ),
        ],
      ),
    );
  }

  Widget _answerArea() {
    final answer = _answer;
    if (answer == null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _field(),
          const SizedBox(height: 8),
          _lockedCard(),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_editing)
          KeyedSubtree(key: const ValueKey('edit'), child: _field())
        else
          _FadeIn(
            key: ValueKey('mine-$_slot'),
            child: _answerCard('شما', 'ش', answer),
          ),
        const SizedBox(height: 8),
        _FadeIn(
          key: ValueKey('partner-$_slot'),
          child: _answerCard(_partnerName, 'س', _demoPartnerAnswer),
        ),
      ],
    );
  }

  Widget _field() {
    OutlineInputBorder none() =>
        const OutlineInputBorder(borderSide: BorderSide.none);

    return Container(
      key: _fieldKey,
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsetsDirectional.fromSTEB(14, 7, 8, 7),
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ui.soft),
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(24),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              minLines: 1,
              maxLines: 4,
              maxLength: 500,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              scrollPadding: EdgeInsets.zero,
              cursorColor: Ui.primary,
              style: Ui.body.copyWith(fontSize: 14.5, height: 1.5),
              onChanged: (_) => _scheduleKeyboardFollow(),
              onTap: _scheduleKeyboardFollow,
              decoration: InputDecoration(
                hintText: 'جوابت را اینجا بنویس...',
                hintMaxLines: 1,
                hintStyle: Ui.body.copyWith(
                  fontSize: 14.5,
                  color: Ui.muted,
                  height: 1.5,
                ),
                counterText: '',
                filled: false,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
                border: none(),
                enabledBorder: none(),
                focusedBorder: none(),
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _focus.requestFocus,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Ui.pink,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(Icons.edit_outlined, size: 21, color: Ui.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({required Widget icon, required Widget child}) {
    return Container(
      constraints: const BoxConstraints(minHeight: 62),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: Ui.panel(mini: false),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Ui.pink, shape: BoxShape.circle),
            child: icon,
          ),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }

  TextStyle get _cardText => Ui.body.copyWith(fontSize: 13.5, height: 1.35);

  TextStyle get _accentText =>
      TextStyle(color: Ui.primary, fontWeight: FontWeight.bold);

  Widget _lockedCard() {
    return _infoCard(
      icon: Icon(Icons.lock_rounded, size: 24, color: Ui.ruby),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'جواب '),
            TextSpan(text: _partnerName, style: _accentText),
            const TextSpan(
              text: ' بعد از جواب دادن هر دوی شما نشان داده می‌شود',
            ),
          ],
        ),
        style: _cardText,
      ),
    );
  }

  Widget _answerCard(String name, String letter, String text) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(11),
      decoration: Ui.panel(mini: false),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(letter: letter, size: 36),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: Ui.title)),
              Icon(Icons.favorite_rounded, size: 16, color: Ui.rose),
            ],
          ),
          const SizedBox(height: 5),
          Text(text, style: Ui.body.copyWith(height: 1.55)),
        ],
      ),
    );
  }

  Widget _countdownCard() {
    final left = _untilNextSlot(DateTime.now());
    final hours = left.inHours;
    final minutes = left.inMinutes % 60;

    final String time;
    if (left.inMinutes < 1) {
      time = 'کمتر از یک دقیقه';
    } else if (hours < 1) {
      time = '${_fa(minutes)} دقیقه';
    } else if (minutes == 0) {
      time = '${_fa(hours)} ساعت';
    } else {
      time = '${_fa(hours)} ساعت و ${_fa(minutes)} دقیقه';
    }

    return _infoCard(
      icon: Icon(Icons.access_time_rounded, size: 26, color: Ui.ruby),
      child: Text.rich(
        TextSpan(
          children: [
            const TextSpan(text: 'سؤال بعدی '),
            TextSpan(text: time, style: _accentText),
            const TextSpan(text: ' دیگر باز می‌شود'),
          ],
        ),
        style: _cardText,
      ),
    );
  }

  Widget _streakCard() {
    final hearts = _streak.clamp(0, 7).toInt();
    return _infoCard(
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 36, color: Ui.blush),
          Padding(
            padding: const EdgeInsets.only(top: 9),
            child: Icon(Icons.favorite_rounded, size: 18, color: Ui.ruby),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 6,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: _fa(_streak),
                  style: _accentText.copyWith(fontSize: 17),
                ),
                const TextSpan(text: ' روز پشت سر هم جواب داده‌اید'),
              ],
            ),
            style: _cardText,
          ),
          if (hearts > 0)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(
                  hearts,
                  (_) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Icon(
                      Icons.favorite_rounded,
                      size: 15,
                      color: Ui.ruby,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _button() {
    final quiet = _answer != null && !_editing;
    final radius = BorderRadius.circular(20);
    final color = quiet ? Ui.primary : Ui.white;

    return Container(
      decoration: BoxDecoration(
        gradient: quiet ? null : Ui.accent,
        color: quiet ? Ui.white : null,
        borderRadius: radius,
        border: quiet ? Border.all(color: Ui.soft, width: 1.4) : null,
        boxShadow: quiet
            ? null
            : [
                BoxShadow(
                  color: Ui.primary.withAlpha(60),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          canRequestFocus: false,
          onTap: quiet ? _edit : _submit,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  quiet ? Icons.edit_outlined : Icons.favorite_rounded,
                  size: 20,
                  color: color,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    quiet ? 'ویرایش جواب' : 'ثبت جواب',
                    textAlign: TextAlign.center,
                    style: Ui.button.copyWith(fontSize: 17, color: color),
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

class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter, required this.size});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size > 50 ? 3.5 : 2.5),
      decoration: BoxDecoration(
        color: Ui.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(35),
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
            colors: [Ui.rose, Ui.ruby],
          ),
        ),
        child: Center(
          child: Text(
            letter,
            textScaler: TextScaler.noScaling,
            style: Ui.heading.copyWith(
              color: Ui.white,
              fontSize: size * 0.38,
              height: 1.2,
            ),
          ),
        ),
      ),
    );
  }
}

/// One-shot fade and gentle rise; no controller to manage.
class _FadeIn extends StatelessWidget {
  const _FadeIn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 10 * (1 - value)),
          child: child,
        ),
      ),
    );
  }
}

class _KeyboardViewport extends SingleChildRenderObjectWidget {
  const _KeyboardViewport({
    required this.keyboardOpen,
    required this.keyboardTop,
    required super.child,
  });

  final bool keyboardOpen;
  final double keyboardTop;

  @override
  _RenderKeyboardViewport createRenderObject(BuildContext context) {
    return _RenderKeyboardViewport(
      keyboardOpen: keyboardOpen,
      keyboardTop: keyboardTop,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderKeyboardViewport renderObject,
  ) {
    renderObject
      ..keyboardOpen = keyboardOpen
      ..keyboardTop = keyboardTop;
  }
}

class _RenderKeyboardViewport extends RenderProxyBox {
  _RenderKeyboardViewport({
    required bool keyboardOpen,
    required double keyboardTop,
  })  : _keyboardOpen = keyboardOpen,
        _keyboardTop = keyboardTop;

  bool _keyboardOpen;
  double _keyboardTop;

  set keyboardOpen(bool value) {
    if (_keyboardOpen == value) return;
    _keyboardOpen = value;
    markNeedsLayout();
  }

  set keyboardTop(double value) {
    if (_keyboardTop == value) return;
    _keyboardTop = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final hasWidth = constraints.hasBoundedWidth;
    final hasHeight = constraints.hasBoundedHeight;
    size = constraints.constrain(
      Size(
        hasWidth ? constraints.maxWidth : 0,
        hasHeight ? constraints.maxHeight : 0,
      ),
    );
    final child = this.child;
    if (child == null) return;
    var childHeight = size.height;
    if (_keyboardOpen && hasHeight) {
      final target = _keyboardTop;
      if (target.isFinite && target > childHeight) childHeight = target;
    }
    child.layout(
      BoxConstraints.tightFor(width: size.width, height: childHeight),
      parentUsesSize: true,
    );
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    if (position.dx < 0 || position.dx > size.width) return false;
    if (position.dy < 0 || position.dy > child.size.height) return false;
    return child.hitTest(result, position: position);
  }
}

/// Soft hearts, sparkles and dots behind the page content.
class _BackdropPainter extends CustomPainter {
  const _BackdropPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    for (final center in [Offset(w, 0), Offset(0, h * 0.62)]) {
      final bounds = Rect.fromCircle(center: center, radius: w * 0.55);
      canvas.drawCircle(
        center,
        w * 0.55,
        Paint()
          ..shader = RadialGradient(
            colors: [Ui.light.withAlpha(190), Ui.light.withAlpha(0)],
          ).createShader(bounds),
      );
    }

    final dot = Paint()..color = Ui.rose.withAlpha(70);
    for (final d in const [
      [0.11, 0.13, 3.0],
      [0.25, 0.11, 4.5],
      [0.74, 0.12, 2.5],
      [0.02, 0.55, 3.5],
      [0.96, 0.43, 2.5],
      [0.07, 0.83, 2.0],
      [0.93, 0.91, 3.0],
    ]) {
      canvas.drawCircle(Offset(w * d[0], h * d[1]), d[2], dot);
    }

    final line = Paint()
      ..color = Ui.rose.withAlpha(105)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3;
    _heart(canvas, Offset(w * 0.17, h * 0.045), 14, line);
    _heart(canvas, Offset(w * 0.96, h * 0.71), 11, line);
    _heart(canvas, Offset(w * 0.05, h * 0.36), 9, line);

    final fill = Paint()..color = Ui.rose.withAlpha(75);
    _sparkle(canvas, Offset(w * 0.83, h * 0.16), 7, fill);
    _sparkle(canvas, Offset(w * 0.03, h * 0.72), 6, fill);
    _sparkle(canvas, Offset(w * 0.97, h * 0.57), 8, fill);
  }

  void _heart(Canvas canvas, Offset c, double s, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.45)
      ..cubicTo(c.dx - s * 0.9, c.dy - s * 0.05, c.dx - s * 0.45,
          c.dy - s * 0.7, c.dx, c.dy - s * 0.2)
      ..cubicTo(c.dx + s * 0.45, c.dy - s * 0.7, c.dx + s * 0.9,
          c.dy - s * 0.05, c.dx, c.dy + s * 0.45)
      ..close();
    canvas.drawPath(path, paint);
  }

  void _sparkle(Canvas canvas, Offset c, double r, Paint paint) {
    final path = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
