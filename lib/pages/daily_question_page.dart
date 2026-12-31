import 'package:flutter/material.dart';

import '../theme.dart';
import 'daily_question_bank.dart';

class DailyQuestionPage extends StatefulWidget {
  const DailyQuestionPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<DailyQuestionPage> createState() => _DailyQuestionPageState();
}

class _DailyQuestionPageState extends State<DailyQuestionPage>
    with WidgetsBindingObserver {
  static const String _partnerName = 'سارا';

  // Demo only: the real partner answer and shared sync arrive with the backend.
  // Until then this answer stands in, and it is never built before the user
  // has submitted their own.
  static const String _partnerAnswer =
      'دوست دارم این را با هم تجربه کنیم و کنار هم ازش لذت ببریم.';

  final TextEditingController _controller = TextEditingController();
  final FocusNode _focus = FocusNode();

  // A periodic timer exposed through dart:core's Stream, cancelled in dispose.
  late final _clock = Stream<void>.periodic(const Duration(seconds: 20))
      .listen((_) => _syncClock());

  late DateTime _now;
  late int _slot;

  String? _answer;
  bool _editing = false;

  // Demo seed: seven completed days, the last one being yesterday.
  int _streak = 7;
  late int _lastStreakDay;

  @override
  void initState() {
    super.initState();
    _now = DateTime.now();
    _slot = _slotOf(_now);
    _lastStreakDay = _slot ~/ 2 - 1;
    _clock.resume(); // Starts the lazily created clock.
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _syncClock();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock.cancel();
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Both partners get the same slot purely from their local clock.
  static int _slotOf(DateTime time) {
    final days = DateTime.utc(time.year, time.month, time.day)
        .difference(DateTime.utc(1970))
        .inDays;
    return days * 2 + (time.hour >= 12 ? 1 : 0);
  }

  static String _fa(int number) {
    const digits = '۰۱۲۳۴۵۶۷۸۹';
    return number.toString().split('').map((c) {
      final value = int.tryParse(c);
      return value == null ? c : digits[value];
    }).join();
  }

  /// Refreshes the countdown and rolls over to a new slot when needed.
  bool _syncClock() {
    if (!mounted) return false;
    final now = DateTime.now();
    final slot = _slotOf(now);
    final rolled = slot != _slot;
    setState(() {
      _now = now;
      if (rolled) {
        _slot = slot;
        _answer = null;
        _editing = false;
        _controller.clear();
      }
    });
    return rolled;
  }

  String get _timeLeft {
    final next = _now.hour < 12
        ? DateTime(_now.year, _now.month, _now.day, 12)
        : DateTime(_now.year, _now.month, _now.day + 1);
    final minutes = next.difference(_now).inMinutes;
    if (minutes < 1) return 'کمتر از یک دقیقه';
    final hours = minutes ~/ 60;
    final rest = minutes % 60;
    if (hours == 0) return '${_fa(rest)} دقیقه';
    if (rest == 0) return '${_fa(hours)} ساعت';
    return '${_fa(hours)} ساعت و ${_fa(rest)} دقیقه';
  }

  /// Zero once a full calendar day has passed without a completed answer.
  int get _visibleStreak => _slot ~/ 2 - _lastStreakDay > 1 ? 0 : _streak;

  void _countDay(int day) {
    if (day <= _lastStreakDay) return;
    _streak = day - _lastStreakDay == 1 ? _streak + 1 : 1;
    _lastStreakDay = day;
  }

  void _notify(String message) {
    final messenger = ScaffoldMessenger.maybeOf(context);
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
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _submit() {
    if (_syncClock()) {
      _notify('سؤال جدیدی باز شده است');
      return;
    }
    final text = _controller.text.trim();
    if (text.isEmpty) {
      _notify('اول جوابت را بنویس');
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() {
      _answer = text;
      _editing = false;
      _countDay(_slot ~/ 2);
    });
  }

  void _startEditing() {
    if (_syncClock()) return;
    final current = _answer ?? '';
    _controller.value = TextEditingValue(
      text: current,
      selection: TextSelection.collapsed(offset: current.length),
    );
    setState(() => _editing = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  void _goHome() {
    FocusManager.instance.primaryFocus?.unfocus();
    widget.onHome();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final showField = _answer == null || _editing;

    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomPaint(painter: _BackdropPainter()),
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  16,
                  10,
                  16,
                  110 + media.padding.bottom + keyboard,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _header(),
                        const SizedBox(height: 20),
                        _questionCard(showField, keyboard),
                        const SizedBox(height: 14),
                        _answersSection(),
                        const SizedBox(height: 14),
                        _countdownCard(),
                        const SizedBox(height: 14),
                        _streakCard(),
                        const SizedBox(height: 18),
                        showField ? _submitButton() : _editButton(),
                      ],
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

  Widget _header() {
    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 50),
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('سؤال روزانه', style: Ui.hero),
                      const SizedBox(width: 6),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Icon(
                          Icons.favorite_rounded,
                          size: 18,
                          color: Ui.rose,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'هر ۱۲ ساعت یک سؤال جدید',
                  textAlign: TextAlign.center,
                  style: Ui.note,
                ),
              ],
            ),
          ),
        ),
        Positioned(
          top: 0,
          right: 0,
          child: Semantics(
            button: true,
            label: 'بازگشت',
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Ui.white,
                shape: BoxShape.circle,
                border: Border.all(color: Ui.soft),
                boxShadow: [
                  BoxShadow(
                    color: Ui.primary.withAlpha(24),
                    blurRadius: 14,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _goHome,
                  child: Icon(
                    Icons.chevron_right_rounded,
                    textDirection: TextDirection.ltr,
                    size: 28,
                    color: Ui.ink,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _questionCard(bool showField, double keyboard) {
    final item = dailyQuestionBank[_slot % dailyQuestionBank.length];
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
              left: -22,
              top: 76,
              child: Icon(
                Icons.favorite_rounded,
                size: 104,
                color: Ui.white.withAlpha(80),
              ),
            ),
            Positioned(
              left: 28,
              top: 26,
              child: Icon(
                Icons.favorite_border_rounded,
                size: 22,
                color: Ui.white.withAlpha(220),
              ),
            ),
            Positioned(
              right: 16,
              top: 176,
              child: Icon(
                Icons.favorite_rounded,
                size: 16,
                color: Ui.ruby.withAlpha(90),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: _statusPill(),
                  ),
                  const SizedBox(height: 4),
                  Center(child: _couplePhotos()),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Text(
                      item.text,
                      textAlign: TextAlign.center,
                      style: Ui.hero.copyWith(fontSize: 23, height: 1.7),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.category,
                    textAlign: TextAlign.center,
                    style: Ui.note,
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 320),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: showField
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _answerField(keyboard),
                          )
                        : const SizedBox(width: double.infinity),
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
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Ui.white.withAlpha(235),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Ui.soft),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Text(
              answered ? 'جواب دادید' : 'سؤال جدید',
              style: Ui.action,
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            answered ? Icons.check_circle_rounded : Icons.auto_awesome_rounded,
            size: 16,
            color: Ui.ruby,
          ),
        ],
      ),
    );
  }

  Widget _couplePhotos() {
    return SizedBox(
      width: 184,
      height: 110,
      child: Stack(
        children: [
          const Positioned(
            right: 0,
            top: 0,
            child: _Avatar(letter: 'ش', size: 98),
          ),
          const Positioned(
            left: 0,
            top: 0,
            child: _Avatar(letter: 'س', size: 98),
          ),
          Positioned(
            left: 70,
            bottom: 0,
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Ui.pink,
                shape: BoxShape.circle,
                border: Border.all(color: Ui.white, width: 3),
                boxShadow: [
                  BoxShadow(
                    color: Ui.primary.withAlpha(45),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(Icons.favorite_rounded, size: 24, color: Ui.ruby),
            ),
          ),
        ],
      ),
    );
  }

  Widget _answerField(double keyboard) {
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Container(
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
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
                cursorColor: Ui.primary,
                style: Ui.body.copyWith(height: 1.7),
                // Keeps the caret, and the area below it, above the keyboard.
                scrollPadding: EdgeInsets.fromLTRB(20, 20, 20, keyboard + 96),
                decoration: InputDecoration(
                  hintText: 'جوابت را اینجا بنویس...',
                  hintMaxLines: 2,
                  hintStyle: Ui.body.copyWith(color: Ui.muted),
                  counterText: '',
                  filled: false,
                  isDense: true,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _focus.requestFocus,
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Ui.pink,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(Icons.edit_outlined, size: 22, color: Ui.primary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Locked until both have answered, then both answers appear together.
  Widget _answersSection() {
    final mine = _answer;
    return AnimatedSize(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: mine == null
            ? KeyedSubtree(
                key: const ValueKey('locked'),
                child: _lockedCard(),
              )
            : Column(
                key: const ValueKey('revealed'),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (!_editing) ...[
                    _answerCard('ش', 'شما', mine),
                    const SizedBox(height: 12),
                  ],
                  _answerCard('س', _partnerName, _partnerAnswer),
                ],
              ),
      ),
    );
  }

  Widget _answerCard(String letter, String name, String answer) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: Ui.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _Avatar(letter: letter, size: 44),
              const SizedBox(width: 10),
              Expanded(child: Text(name, style: Ui.title)),
              Icon(Icons.favorite_rounded, size: 16, color: Ui.rose),
            ],
          ),
          const SizedBox(height: 10),
          Text(answer, style: Ui.body.copyWith(height: 1.9)),
        ],
      ),
    );
  }

  Widget _lockedCard() {
    return _infoCard(
      icon: Icon(Icons.lock_rounded, size: 24, color: Ui.ruby),
      child: Text.rich(
        TextSpan(
          style: Ui.body.copyWith(height: 1.8),
          children: [
            const TextSpan(text: 'جواب '),
            TextSpan(
              text: _partnerName,
              style: TextStyle(color: Ui.primary, fontWeight: FontWeight.bold),
            ),
            const TextSpan(
              text: ' بعد از جواب دادن هر دوی شما نشان داده می‌شود',
            ),
          ],
        ),
      ),
    );
  }

  Widget _countdownCard() {
    return _infoCard(
      icon: Icon(Icons.access_time_rounded, size: 26, color: Ui.ruby),
      child: Text.rich(
        TextSpan(
          style: Ui.body.copyWith(height: 1.8),
          children: [
            const TextSpan(text: 'سؤال بعدی '),
            TextSpan(
              text: _timeLeft,
              style: TextStyle(color: Ui.primary, fontWeight: FontWeight.bold),
            ),
            const TextSpan(text: ' دیگر باز می‌شود'),
          ],
        ),
      ),
    );
  }

  Widget _streakCard() {
    final streak = _visibleStreak;
    final hearts = streak > 7 ? 7 : streak;

    return _infoCard(
      icon: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.local_fire_department_rounded, size: 34, color: Ui.blush),
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Icon(Icons.favorite_rounded, size: 17, color: Ui.ruby),
          ),
        ],
      ),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 8,
        runSpacing: 8,
        children: [
          Text.rich(
            TextSpan(
              style: Ui.body,
              children: [
                TextSpan(
                  text: _fa(streak),
                  style: TextStyle(
                    color: Ui.primary,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const TextSpan(text: ' روز پشت سر هم جواب داده‌اید'),
              ],
            ),
          ),
          if (hearts > 0)
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(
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

  Widget _infoCard({required Widget icon, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: Ui.panel(),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: Ui.pink, shape: BoxShape.circle),
            child: icon,
          ),
          const SizedBox(width: 14),
          Expanded(child: child),
        ],
      ),
    );
  }

  Widget _submitButton() {
    final radius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: radius,
        boxShadow: [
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
          onTap: _submit,
          child: Container(
            constraints: const BoxConstraints(minHeight: 58),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.favorite_rounded, size: 20, color: Ui.white),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ثبت جواب',
                    style: Ui.button.copyWith(fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _editButton() {
    final radius = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: radius,
        border: Border.all(color: Ui.soft, width: 1.4),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: radius,
          onTap: _startEditing,
          child: Container(
            constraints: const BoxConstraints(minHeight: 54),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_outlined, size: 19, color: Ui.primary),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    'ویرایش جواب',
                    style: Ui.action.copyWith(fontSize: 15),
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

/// Initial-letter stand-in for a profile photo.
/// Real profile photos (or ready-made avatars) replace these circles when
/// accounts connect.
class _Avatar extends StatelessWidget {
  const _Avatar({required this.letter, required this.size});

  final String letter;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size > 60 ? 4 : 2),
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
      child: Container(
        alignment: Alignment.center,
        padding: EdgeInsets.all(size * 0.14),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [Ui.rose, Ui.ruby],
          ),
        ),
        child: FittedBox(
          child: Text(
            letter,
            style: Ui.hero.copyWith(color: Ui.white, height: 1.3),
          ),
        ),
      ),
    );
  }
}

/// Soft hearts, sparkles and dots behind the page content.
class _BackdropPainter extends CustomPainter {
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
