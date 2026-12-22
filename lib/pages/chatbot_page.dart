import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key, required this.onHome, required this.onOpen});

  final VoidCallback onHome;
  final ValueChanged<Section> onOpen;

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [];

  Timer? _replyTimer;
  int _pendingReplies = 0;

  bool get _typing => _pendingReplies > 0;

  @override
  void dispose() {
    _replyTimer?.cancel();
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    _messageController.clear();

    setState(() {
      _messages.add(
        _ChatMessage(
          text: text,
          fromUser: true,
        ),
      );
      _pendingReplies++;
    });

    _scrollToLatest();
    _scheduleDemoReply();
  }

  void _scheduleDemoReply() {
    if (_replyTimer != null || _pendingReplies == 0) return;

    _replyTimer = Timer(const Duration(milliseconds: 850), () {
      _replyTimer = null;

      if (!mounted) return;

      setState(() {
        _pendingReplies--;
        _messages.add(
          const _ChatMessage(
            text:
                'این پاسخ نمایشی است؛ هوش مصنوعی واقعی چی بگم در مرحله بعد وصل می‌شود.',
            fromUser: false,
          ),
        );
      });

      _scrollToLatest();
      _scheduleDemoReply();
    });
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;

      _scrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final compact = MediaQuery.sizeOf(context).height < 720;
    final showIntro = _messages.isEmpty;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: Ui.white,
        child: Stack(
          children: [
            const Positioned.fill(
              child: IgnorePointer(
                child: _PageBackground(),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Column(
                children: [
                  if (!keyboardOpen)
                    _AssistantHeader(compact: compact),
                  _AudienceSelector(
                    compact: compact || keyboardOpen,
                  ),
                  Expanded(
                    child: showIntro
                        ? _IntroArea(
                            onOpen: widget.onOpen,
                            compact: compact || keyboardOpen,
                          )
                        : _Conversation(
                            messages: _messages,
                            typing: _typing,
                            controller: _scrollController,
                          ),
                  ),
                  _MessageComposer(
                    controller: _messageController,
                    onSend: _sendMessage,
                    keyboardOpen: keyboardOpen,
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

class _PageBackground extends StatelessWidget {
  const _PageBackground();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFFFF9FB),
            Ui.white,
            Color(0xFFFFFBFC),
            Ui.white,
          ],
          stops: [0, .32, .78, 1],
        ),
      ),
      child: CustomPaint(
        painter: _BackgroundPainter(),
      ),
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  const _BackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final topLeft = Rect.fromCircle(
      center: const Offset(0, 0),
      radius: size.width * .48,
    );

    final topRight = Rect.fromCircle(
      center: Offset(size.width, 0),
      radius: size.width * .38,
    );

    canvas.drawRect(
      topLeft,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x65FFE2EA),
            Color(0x00FFE2EA),
          ],
        ).createShader(topLeft),
    );

    canvas.drawRect(
      topRight,
      Paint()
        ..shader = const RadialGradient(
          colors: [
            Color(0x45FFDCE6),
            Color(0x00FFDCE6),
          ],
        ).createShader(topRight),
    );

    final dot = Paint()..color = const Color(0x45F0A3B8);

    final ring = Paint()
      ..color = const Color(0x45F0A3B8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    final points = <Offset>[
      Offset(size.width * .08, size.height * .12),
      Offset(size.width * .82, size.height * .06),
      Offset(size.width * .95, size.height * .24),
      Offset(size.width * .045, size.height * .37),
      Offset(size.width * .94, size.height * .63),
      Offset(size.width * .12, size.height * .84),
      Offset(size.width * .87, size.height * .89),
      Offset(size.width * .22, size.height * .92),
    ];

    for (var i = 0; i < points.length; i++) {
      canvas.drawCircle(
        points[i],
        i.isEven ? 2.5 : 1.5,
        i.isEven ? ring : dot,
      );
    }

    _drawHeart(
      canvas,
      Offset(size.width * .79, size.height * .1),
      6,
      ring,
    );

    _drawHeart(
      canvas,
      Offset(size.width * .13, size.height * .82),
      6,
      ring,
    );
  }

  void _drawHeart(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    final x = center.dx;
    final y = center.dy;
    final r = radius;

    final path = Path()
      ..moveTo(x, y + r)
      ..cubicTo(
        x - r * 1.8,
        y - r * .15,
        x - r * .65,
        y - r * 1.45,
        x,
        y - r * .45,
      )
      ..cubicTo(
        x + r * .65,
        y - r * 1.45,
        x + r * 1.8,
        y - r * .15,
        x,
        y + r,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter oldDelegate) {
    return false;
  }
}

class _AssistantHeader extends StatelessWidget {
  const _AssistantHeader({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Ui.lg,
        compact ? Ui.xs : Ui.sm,
        Ui.lg,
        compact ? Ui.sm : Ui.md,
      ),
      child: SizedBox(
        height: compact ? 48 : 58,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _HeartChatIcon(
                  size: compact ? 32 : 37,
                  color: const Color(0xFFE66B91),
                  filled: true,
                ),
                const SizedBox(width: 7),
                Text(
                  'چی بگم',
                  style: Ui.hero.copyWith(
                    fontFamily: 'Vazirmatn',
                    fontSize: compact ? 27 : 31,
                    fontWeight: FontWeight.w900,
                    color: const Color(0xFF48263D),
                    height: 1.45,
                  ),
                ),
              ],
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: ExcludeSemantics(
                child: Container(
                  width: compact ? 32 : 36,
                  height: compact ? 32 : 36,
                  decoration: const BoxDecoration(
                    color: Ui.white,
                    shape: BoxShape.circle,
                    boxShadow: Ui.shadow,
                  ),
                  child: const Stack(
                    alignment: Alignment.center,
                    children: [
                      Icon(
                        Icons.favorite_rounded,
                        color: Ui.rose,
                        size: 19,
                      ),
                      Positioned(
                        right: 5,
                        top: 5,
                        child: Icon(
                          Icons.auto_awesome_rounded,
                          color: Ui.ruby,
                          size: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudienceSelector extends StatelessWidget {
  const _AudienceSelector({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Ui.lg,
        compact ? Ui.xs : 2,
        Ui.lg,
        compact ? Ui.xs : Ui.sm,
      ),
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEFF3),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFFF7D9E2),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0FBE4F72),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Semantics(
                  button: true,
                  selected: true,
                  label: 'جذب دخترها',
                  child: ExcludeSemantics(
                    child: Container(
                      constraints: BoxConstraints(
                        minHeight: compact ? 44 : 50,
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: Ui.sm,
                        vertical: Ui.sm,
                      ),
                      decoration: BoxDecoration(
                        color: Ui.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: const Color(0xFFFFE3EB),
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x24BE4F72),
                            blurRadius: 12,
                            offset: Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Color(0x0FBE4F72),
                            blurRadius: 3,
                            offset: Offset(0, 1),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.favorite_rounded,
                            size: 19,
                            color: Color(0xFFE75782),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              'جذب دخترها',
                              textAlign: TextAlign.center,
                              style: Ui.title.copyWith(
                                fontFamily: 'Vazirmatn',
                                color: const Color(0xFFB93760),
                                fontWeight: FontWeight.w800,
                                fontSize: 15.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Semantics(
                  button: true,
                  selected: false,
                  label: 'جذب پسرها، به‌زودی',
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => notice(
                        context,
                        'این بخش به‌زودی اضافه می‌شود',
                      ),
                      child: ExcludeSemantics(
                        child: Container(
                          constraints: BoxConstraints(
                            minHeight: compact ? 44 : 50,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 6,
                          ),
                          alignment: Alignment.center,
                          child: Wrap(
                            alignment: WrapAlignment.center,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 5,
                            runSpacing: 2,
                            children: [
                              Text(
                                'جذب پسرها',
                                style: Ui.title.copyWith(
                                  fontFamily: 'Vazirmatn',
                                  fontSize: 14,
                                  color: const Color(0xFF997C89),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: Ui.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFF7DCE5),
                                  ),
                                ),
                                child: Text(
                                  'به‌زودی',
                                  style: Ui.label.copyWith(
                                    fontFamily: 'Vazirmatn',
                                    fontSize: 10,
                                    height: 1.5,
                                    color: Ui.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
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

class _IntroArea extends StatelessWidget {
  const _IntroArea({
    required this.onOpen,
    required this.compact,
  });

  final ValueChanged<Section> onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final verticalPadding = compact ? 8.0 : 14.0;
        final availableHeight =
            constraints.maxHeight - verticalPadding * 2;

        return SingleChildScrollView(
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.symmetric(
            horizontal: Ui.lg,
            vertical: verticalPadding,
          ),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: availableHeight > 0 ? availableHeight : 0,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: _IntroCard(
                  onOpen: onOpen,
                  compact: compact,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({
    required this.onOpen,
    required this.compact,
  });

  final ValueChanged<Section> onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 380;

    final bodyStyle = Ui.body.copyWith(
      fontFamily: 'Vazirmatn',
      fontSize: compact ? 14 : (narrow ? 14.5 : 15),
      height: compact ? 1.85 : 1.95,
      color: const Color(0xFF4B3542),
      fontWeight: FontWeight.w400,
    );

    final accentStyle = bodyStyle.copyWith(
      color: const Color(0xFFCD456E),
      fontWeight: FontWeight.w800,
    );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: const Color(0xFFF3DCE3),
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x19D47191),
            blurRadius: 25,
            spreadRadius: 1,
            offset: Offset(0, 9),
          ),
          BoxShadow(
            color: Color(0x0EE894AD),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(
                    Radius.circular(27),
                  ),
                  gradient: RadialGradient(
                    center: Alignment(.96, -.95),
                    radius: .85,
                    colors: [
                      Color(0x45FFE2EB),
                      Color(0x00FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const Positioned(
            top: 25,
            left: 25,
            child: ExcludeSemantics(
              child: Icon(
                Icons.favorite_border_rounded,
                size: 15,
                color: Color(0x80E7A3B8),
              ),
            ),
          ),
          const Positioned(
            top: 19,
            right: 24,
            child: ExcludeSemantics(
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 13,
                color: Color(0x75F0A3B8),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(
              narrow ? 13 : 17,
              compact ? 15 : 21,
              narrow ? 13 : 17,
              compact ? 16 : 22,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: _IntroEmblem(compact: compact),
                ),
                SizedBox(height: compact ? 10 : 15),
                Text(
                  'من دستیار رابطه‌ات هستم؛',
                  textAlign: TextAlign.center,
                  style: Ui.heading.copyWith(
                    fontFamily: 'Vazirmatn',
                    fontSize: compact ? 18 : 20,
                    fontWeight: FontWeight.w900,
                    height: 1.65,
                    color: const Color(0xFF48263D),
                  ),
                ),
                SizedBox(height: compact ? 6 : 9),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Ui.xs,
                  ),
                  child: Text.rich(
                    TextSpan(
                      style: bodyStyle,
                      children: [
                        const TextSpan(text: 'با '),
                        TextSpan(
                          text: 'روان‌شناسی عملی و حرفه‌ای جذب دخترها',
                          style: accentStyle,
                        ),
                        const TextSpan(text: ' کمکت می‌کنم '),
                        TextSpan(
                          text: 'چی بگی و چطور بگی.',
                          style: accentStyle,
                        ),
                        const TextSpan(
                          text: ' از شروع گفت‌وگو و ',
                        ),
                        TextSpan(
                          text: 'حاضرجوابی',
                          style: accentStyle,
                        ),
                        const TextSpan(
                          text: ' تا ادامه‌دادن چت، قرار اول، آشتی و ',
                        ),
                        TextSpan(
                          text: 'بهترکردن رابطه‌ات؛',
                          style: accentStyle,
                        ),
                        const TextSpan(text: ' حتی '),
                        TextSpan(
                          text: 'عکس یا اسکرین‌شات چتت',
                          style: accentStyle,
                        ),
                        const TextSpan(
                          text: ' را بفرست تا بگویم قدم بعدی چیست.',
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                  ),
                ),
                SizedBox(height: compact ? 15 : 21),
                _SuggestionChips(onOpen: onOpen),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroEmblem extends StatelessWidget {
  const _IntroEmblem({required this.compact});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final dimension = compact ? 65.0 : 78.0;

    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: dimension,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            Container(
              width: dimension,
              height: dimension,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Ui.white,
                    Color(0xFFFFF2F5),
                    Color(0xFFFFE3EC),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFFFFDFE8),
                  width: 1.5,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x28E77D9C),
                    blurRadius: 17,
                    offset: Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Color(0x35FFE4EC),
                    blurRadius: 5,
                    spreadRadius: 3,
                  ),
                ],
              ),
            ),
            _HeartChatIcon(
              size: compact ? 45 : 53,
              color: const Color(0xFFE1688B),
            ),
            const Positioned(
              top: 1,
              right: 0,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 15,
                color: Ui.rose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeartChatIcon extends StatelessWidget {
  const _HeartChatIcon({
    required this.size,
    required this.color,
    this.filled = false,
  });

  final double size;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: CustomPaint(
        size: Size.square(size),
        painter: _HeartChatPainter(
          color: color,
          filled: filled,
        ),
      ),
    );
  }
}

class _HeartChatPainter extends CustomPainter {
  const _HeartChatPainter({
    required this.color,
    required this.filled,
  });

  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 60, size.height / 60);

    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = filled ? 3.1 : 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final bubble = Path()
      ..moveTo(34, 9)
      ..lineTo(20, 9)
      ..cubicTo(11, 9, 6, 14, 6, 23)
      ..lineTo(6, 34)
      ..cubicTo(6, 42, 11, 47, 18, 48)
      ..lineTo(18, 55)
      ..lineTo(27, 48)
      ..lineTo(36, 48)
      ..cubicTo(45, 48, 50, 43, 50, 34)
      ..lineTo(50, 23);

    if (filled) {
      final background = Path()
        ..addPath(bubble, Offset.zero)
        ..quadraticBezierTo(50, 9, 34, 9)
        ..close();

      canvas.drawPath(
        background,
        Paint()
          ..color = const Color(0xFFFFE5ED)
          ..style = PaintingStyle.fill,
      );
    }

    canvas.drawPath(bubble, stroke);

    final heart = Path()
      ..moveTo(28, 39)
      ..cubicTo(25, 36, 16, 30, 16, 24)
      ..cubicTo(16, 17, 24, 16, 28, 22)
      ..cubicTo(32, 16, 40, 17, 40, 24)
      ..cubicTo(40, 30, 31, 36, 28, 39)
      ..close();

    if (filled) {
      canvas.drawPath(
        heart,
        Paint()
          ..color = color
          ..style = PaintingStyle.fill,
      );
    } else {
      canvas.drawPath(heart, stroke);
    }

    final sparkle = Path()
      ..moveTo(46, 2)
      ..quadraticBezierTo(47.5, 9.5, 55, 11)
      ..quadraticBezierTo(47.5, 12.5, 46, 20)
      ..quadraticBezierTo(44.5, 12.5, 37, 11)
      ..quadraticBezierTo(44.5, 9.5, 46, 2)
      ..close();

    canvas.drawPath(
      sparkle,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );

    canvas.drawCircle(
      const Offset(55, 3),
      1.7,
      Paint()..color = Ui.rose,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _HeartChatPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.filled != filled;
  }
}

class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({required this.onOpen});

  final ValueChanged<Section> onOpen;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final textScale = MediaQuery.textScalerOf(context).scale(13) / 13;
        final stackChips = constraints.maxWidth < 282 || textScale > 1.12;

        final chipWidth = stackChips
            ? constraints.maxWidth
            : (constraints.maxWidth - Ui.sm) / 2;

        return Wrap(
          alignment: WrapAlignment.center,
          spacing: Ui.sm,
          runSpacing: Ui.sm,
          children: [
            SizedBox(
              width: chipWidth,
              child: _SuggestionChip(
                icon: Icons.location_on_outlined,
                label: 'برای قرار اول کجا برم؟',
                onTap: () => onOpen(Section.places),
              ),
            ),
            SizedBox(
              width: chipWidth,
              child: _SuggestionChip(
                icon: Icons.card_giftcard_rounded,
                label: 'برای تولدش چی بخرم؟',
                onTap: () => onOpen(Section.shop),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFFFF0F4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(
          color: Color(0xFFF8DCE5),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: const Color(0x35F0A3B8),
        highlightColor: const Color(0x20F0A3B8),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 43),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 6,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 19,
                  color: const Color(0xFFD64F78),
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    label,
                    textAlign: TextAlign.center,
                    style: Ui.action.copyWith(
                      fontFamily: 'Vazirmatn',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF593746),
                      height: 1.65,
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

class _Conversation extends StatelessWidget {
  const _Conversation({
    required this.messages,
    required this.typing,
    required this.controller,
  });

  final List<_ChatMessage> messages;
  final bool typing;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final itemCount = messages.length + (typing ? 1 : 0);

    return ListView.builder(
      reverse: true,
      controller: controller,
      keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(
        Ui.lg,
        Ui.md,
        Ui.lg,
        Ui.md,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (typing && index == 0) {
          return const _TypingBubble();
        }

        final messageIndex =
            messages.length - 1 - index + (typing ? 1 : 0);

        return _ChatBubble(
          message: messages[messageIndex],
        );
      },
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final user = message.fromUser;

    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth = constraints.maxWidth * .85;
        final maxWidth = availableWidth > 380 ? 380.0 : availableWidth;

        return Align(
          alignment: user
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: Container(
            constraints: BoxConstraints(maxWidth: maxWidth),
            margin: const EdgeInsets.only(bottom: Ui.md),
            padding: const EdgeInsets.symmetric(
              horizontal: 15,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: user ? null : Ui.white,
              gradient: user
                  ? const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [
                        Color(0xFFEB7598),
                        Color(0xFFD94876),
                      ],
                    )
                  : null,
              border: user
                  ? null
                  : Border.all(
                      color: const Color(0xFFF3DAE3),
                    ),
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(user ? 6 : 20),
                topEnd: Radius.circular(user ? 20 : 6),
                bottomStart: const Radius.circular(20),
                bottomEnd: const Radius.circular(20),
              ),
              boxShadow: user
                  ? const [
                      BoxShadow(
                        color: Color(0x28D94876),
                        blurRadius: 12,
                        offset: Offset(0, 5),
                      ),
                    ]
                  : Ui.shadow,
            ),
            child: Text(
              message.text,
              textAlign: TextAlign.start,
              textDirection: TextDirection.rtl,
              style: Ui.body.copyWith(
                fontFamily: 'Vazirmatn',
                fontSize: 14.5,
                height: 1.8,
                color: user ? Ui.white : Ui.ink,
                fontWeight: user ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        );
      },
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      child: Container(
        margin: const EdgeInsets.only(bottom: Ui.md),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: Ui.white,
          border: Border.all(
            color: const Color(0xFFF3DAE3),
          ),
          borderRadius: const BorderRadiusDirectional.only(
            topStart: Radius.circular(20),
            topEnd: Radius.circular(6),
            bottomStart: Radius.circular(20),
            bottomEnd: Radius.circular(20),
          ),
          boxShadow: Ui.shadow,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _HeartChatIcon(
              size: 21,
              color: Ui.ruby,
            ),
            Ui.across,
            Flexible(
              child: Text(
                'در حال نوشتن…',
                style: Ui.note.copyWith(
                  fontFamily: 'Vazirmatn',
                  color: Ui.wine,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.onSend,
    required this.keyboardOpen,
  });

  final TextEditingController controller;
  final VoidCallback onSend;
  final bool keyboardOpen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Ui.md,
        Ui.xs,
        Ui.md,
        keyboardOpen ? 6 : Ui.md,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Ui.white,
          borderRadius: BorderRadius.circular(29),
          border: Border.all(
            color: const Color(0xFFEED4DE),
            width: 1.1,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x1AD57A97),
              blurRadius: 19,
              offset: Offset(0, 6),
            ),
            BoxShadow(
              color: Color(0x0BE27999),
              blurRadius: 8,
              offset: Offset(0, -2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 5,
          ),
          child: Row(
            textDirection: TextDirection.ltr,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Material(
                color: const Color(0xFFFFEEF3),
                shape: const CircleBorder(),
                clipBehavior: Clip.antiAlias,
                child: IconButton(
                  tooltip: 'افزودن عکس',
                  onPressed: () => notice(
                    context,
                    'ارسال عکس در نسخه نمایشی هنوز فعال نیست',
                  ),
                  constraints: const BoxConstraints.tightFor(
                    width: 44,
                    height: 44,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.add_photo_alternate_outlined,
                    color: Color(0xFFDA6086),
                    size: 25,
                  ),
                ),
              ),
              Ui.across,
              Expanded(
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: TextField(
                      controller: controller,
                      minLines: 1,
                      maxLines: 4,
                      keyboardType: TextInputType.multiline,
                      textInputAction: TextInputAction.newline,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      textAlignVertical: TextAlignVertical.center,
                      contextMenuBuilder: fieldMenu,
                      cursorColor: Ui.primary,
                      cursorRadius: const Radius.circular(2),
                      style: Ui.body.copyWith(
                        fontFamily: 'Vazirmatn',
                        fontSize: 14.5,
                        height: 1.7,
                      ),
                      decoration: InputDecoration(
                        hintText: 'پیامت را بنویس…',
                        hintTextDirection: TextDirection.rtl,
                        hintStyle: Ui.note.copyWith(
                          fontFamily: 'Vazirmatn',
                          fontSize: 14,
                          color: const Color(0xFFA48C98),
                          height: 1.7,
                        ),
                        isDense: true,
                        filled: false,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 2,
                          vertical: 10,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        disabledBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                    ),
                  ),
                ),
              ),
              Ui.across,
              Container(
                width: 44,
                height: 44,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFFFF8BAB),
                      Color(0xFFEE5C87),
                      Color(0xFFD94070),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x38E4517C),
                      blurRadius: 11,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: IconButton(
                    tooltip: 'ارسال پیام',
                    onPressed: onSend,
                    constraints: const BoxConstraints.tightFor(
                      width: 44,
                      height: 44,
                    ),
                    padding: EdgeInsets.zero,
                    icon: const Directionality(
                      textDirection: TextDirection.ltr,
                      child: Icon(
                        Icons.send_rounded,
                        color: Ui.white,
                        size: 24,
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

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.fromUser,
  });

  final String text;
  final bool fromUser;
}
