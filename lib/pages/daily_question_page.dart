import 'dart:async';

import 'package:flutter/material.dart';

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

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _slot = _slotFor(now);
    _lastStreakDay = _dayFor(now) - 1;
    WidgetsBinding.instance.addObserver(this);
    _focus.addListener(_onFocusChange);
    _clock = Timer.periodic(const Duration(seconds: 15), (_) => _sync());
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
    final view = View.of(context);
    final ratio = view.devicePixelRatio;
    final keyboard = view.viewInsets.bottom / ratio;

    if (keyboard <= 0) {
      if (_followedKeyboard) {
        _followedKeyboard = false;
        _animateTo(0);
      }
      return;
    }
    if (!_focus.hasFocus) return;

    final viewport = _viewportKey.currentContext?.findRenderObject();
    final field = _fieldKey.currentContext?.findRenderObject();
    final button = _buttonKey.currentContext?.findRenderObject();
    if (viewport is! RenderBox || field is! RenderBox || button is! RenderBox) {
      return;
    }
    _followedKeyboard = true;

    final viewTop = viewport.localToGlobal(Offset.zero).dy;
    final viewBottom = viewTop + viewport.size.height;
    final keyboardTop = view.physicalSize.height / ratio - keyboard;
    final visibleBottom = keyboardTop < viewBottom ? keyboardTop : viewBottom;
    final buttonBottom =
        button.localToGlobal(Offset(0, button.size.height)).dy;

    var delta = buttonBottom - (visibleBottom - 12);
    // On very short screens keep the field itself on screen.
    final room = field.localToGlobal(Offset.zero).dy - viewTop - 8;
    if (delta > room) delta = room;
    _animateTo(_scroll.offset + delta);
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

  void _warnEmpty() {
    final messenger = ScaffoldMessenger.maybeOf(context);
    // showSnackBar asserts when no Scaffold is registered.
    if (messenger == null || Scaffold.maybeOf(context) == null) return;
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        content: const Text('اول جوابت را بنویس'),
        backgroundColor: Ui.ink,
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
    final keyboard = MediaQuery.of(context).viewInsets.bottom;
    final count = dailyQuestionBank.length;
    final question = dailyQuestionBank[(_slot % count + count) % count];

    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _dismiss,
          child: Stack(
            key: _viewportKey,
            fit: StackFit.expand,
            children: [
              // Painted behind the scroll view; adds no scroll height.
              const IgnorePointer(child: _Backdrop()),
              SingleChildScrollView(
                controller: _scroll,
                physics: const ClampingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  keyboard > 0 ? keyboard + 12 : 16,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _header(),
                    const SizedBox(height: 10),
                    _questionCard(question),
                    const SizedBox(height: 10),
                    _answerArea(),
                    const SizedBox(height: 10),
                    _countdownCard(),
                    const SizedBox(height: 10),
                    _streakCard(),
                    const SizedBox(height: 10),
                    KeyedSubtree(key: _buttonKey, child: _button()),
                  ],
                ),
              ),
            ],
          ),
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
                      style: Ui.hero.copyWith(fontSize: 24, height: 1.25),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.favorite_rounded, size: 17, color: Ui.rose),
                  ],
                ),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  'هر ۱۲ ساعت یک سؤال جدید',
                  style: Ui.note.copyWith(height: 1.3),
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
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: Ui.panel(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [Ui.light, Ui.pink, Ui.soft],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 40,
            child: Icon(
              Icons.favorite_border_rounded,
              size: 34,
              color: Ui.white.withAlpha(190),
            ),
          ),
          Positioned(
            right: 4,
            top: 64,
            child: Icon(
              Icons.favorite_rounded,
              size: 14,
              color: Ui.rose.withAlpha(150),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Start = right in RTL.
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: _newPill(),
              ),
              const SizedBox(height: 2),
              Center(child: _couple()),
              const SizedBox(height: 8),
              Text(
                question.category,
                textAlign: TextAlign.center,
                style: Ui.note.copyWith(fontSize: 11.5, height: 1.3),
              ),
              const SizedBox(height: 4),
              Text(
                question.text,
                textAlign: TextAlign.center,
                style: Ui.heading.copyWith(fontSize: 21, height: 1.35),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _newPill() {
    return Container(
      constraints: const BoxConstraints(minHeight: 28),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Ui.soft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'سؤال جدید',
            style: Ui.action.copyWith(fontSize: 12, height: 1.3),
          ),
          const SizedBox(width: 5),
          Icon(Icons.auto_awesome_rounded, size: 14, color: Ui.primary),
        ],
      ),
    );
  }

  Widget _couple() {
    // Real profile photos (or ready-made avatars) replace these initial
    // circles when accounts connect.
    return SizedBox(
      width: 108,
      height: 68,
      child: Stack(
        children: [
          const Positioned(
            right: 0,
            top: 0,
            child: _Avatar(letter: 'ش', size: 60),
          ),
          const Positioned(
            left: 0,
            top: 0,
            child: _Avatar(letter: 'س', size: 60),
          ),
          Positioned(
            left: 41,
            bottom: 0,
            child: Container(
              width: 26,
              height: 26,
              decoration: BoxDecoration(
                color: Ui.white,
                shape: BoxShape.circle,
                border: Border.all(color: Ui.soft),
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
          const SizedBox(height: 10),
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
        const SizedBox(height: 10),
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
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: Ui.panel(mini: true),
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
              style: Ui.body.copyWith(height: 1.5),
              onChanged: (_) => _scheduleKeyboardFollow(),
              onTap: _scheduleKeyboardFollow,
              decoration: InputDecoration(
                hintText: 'جوابت را اینجا بنویس...',
                hintMaxLines: 1,
                hintStyle: Ui.body.copyWith(color: Ui.muted, height: 1.5),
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
            child: const _IconBubble(icon: Icons.edit_rounded, size: 32),
          ),
        ],
      ),
    );
  }

  Widget _infoCard({required IconData icon, required Widget child}) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.all(12),
      decoration: Ui.panel(mini: false),
      child: Row(
        children: [
          _IconBubble(icon: icon, size: 40),
          const SizedBox(width: 12),
          Expanded(child: child),
        ],
      ),
    );
  }

  TextStyle get _cardText => Ui.body.copyWith(fontSize: 13.5, height: 1.4);

  TextStyle get _accentText =>
      TextStyle(color: Ui.primary, fontWeight: FontWeight.bold);

  Widget _lockedCard() {
    return _infoCard(
      icon: Icons.lock_rounded,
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
      padding: const EdgeInsets.all(12),
      decoration: Ui.panel(mini: false),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Avatar(letter: letter, size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Ui.label.copyWith(color: Ui.primary)),
                const SizedBox(height: 2),
                Text(text, style: _cardText),
              ],
            ),
          ),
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
      icon: Icons.schedule_rounded,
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
      icon: Icons.local_fire_department_rounded,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        runSpacing: 3,
        children: [
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: _fa(_streak), style: _accentText),
                const TextSpan(text: ' روز پشت سر هم جواب داده‌اید'),
              ],
            ),
            style: _cardText.copyWith(fontSize: 13),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(
              hearts,
              (_) => Icon(Icons.favorite_rounded, size: 14, color: Ui.ruby),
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

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          color: quiet ? Ui.white : null,
          gradient: quiet ? null : Ui.accent,
          borderRadius: radius,
          border: quiet ? Border.all(color: Ui.rose) : null,
        ),
        child: InkWell(
          borderRadius: radius,
          canRequestFocus: false,
          onTap: quiet ? _edit : _submit,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.favorite_rounded, size: 18, color: color),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    quiet ? 'ویرایش جواب' : 'ثبت جواب',
                    textAlign: TextAlign.center,
                    style: Ui.button.copyWith(fontSize: 15, color: color),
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
      padding: const EdgeInsets.all(2.5),
      decoration: BoxDecoration(color: Ui.white, shape: BoxShape.circle),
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

class _IconBubble extends StatelessWidget {
  const _IconBubble({required this.icon, required this.size});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: Ui.light, shape: BoxShape.circle),
      child: Icon(icon, size: size * 0.54, color: Ui.primary),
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

/// Faint hearts and sparkles, matching the app's soft background pattern.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    Widget mark(double x, double y, IconData icon, double size) => Align(
          alignment: Alignment(x, y),
          child: Icon(icon, size: size, color: Ui.blush.withAlpha(150)),
        );

    return Stack(
      children: [
        mark(-0.88, -0.94, Icons.favorite_border_rounded, 18),
        mark(0.62, -0.98, Icons.auto_awesome_rounded, 10),
        mark(0.99, -0.3, Icons.favorite_rounded, 10),
        mark(-0.99, 0.2, Icons.circle, 7),
        mark(0.98, 0.62, Icons.auto_awesome_rounded, 12),
        mark(-0.98, 0.9, Icons.favorite_border_rounded, 14),
      ],
    );
  }
}
