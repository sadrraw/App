import 'dart:async';

import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/section_page.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  final List<_ChatMessage> _messages = [];

  Timer? _replyTimer;
  bool _typing = false;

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
      _typing = true;
    });

    _scrollToLatest();
    _scheduleDemoReply();
  }

  void _scheduleDemoReply() {
    if (_replyTimer != null) return;

    _replyTimer = Timer(const Duration(milliseconds: 850), () {
      _replyTimer = null;

      if (!mounted) return;

      setState(() {
        _typing = false;
        _messages.add(
          const _ChatMessage(
            text: 'این پاسخ نمایشی است؛ دستیار واقعی در مرحله بعد وصل می‌شود.',
            fromUser: false,
          ),
        );
      });

      _scrollToLatest();
    });
  }

  void _scrollToLatest() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;

      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _AssistantHeader(),
            Expanded(
              child: _messages.isEmpty && !_typing
                  ? const _IntroArea()
                  : _Conversation(
                      messages: _messages,
                      typing: _typing,
                      controller: _scrollController,
                    ),
            ),
            _MessageComposer(
              controller: _messageController,
              onSend: _sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

class _AssistantHeader extends StatelessWidget {
  const _AssistantHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Ui.md, Ui.sm, Ui.md, Ui.xs),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: Ui.panel(
              gradient: Ui.botTile,
              mini: true,
            ),
            child: const Icon(
              Icons.auto_awesome_rounded,
              color: Ui.wine,
              size: 23,
            ),
          ),
          Ui.across,
          const Expanded(
            child: Text(
              'چی بگم',
              style: Ui.heading,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroArea extends StatelessWidget {
  const _IntroArea();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: Ui.page,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight - Ui.page.vertical,
            ),
            child: Center(
              child: Panel(
                gradient: Ui.heroGradient,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Container(
                        width: 48,
                        height: 48,
                        alignment: Alignment.center,
                        decoration: Ui.panel(
                          gradient: Ui.botTile,
                          mini: true,
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: Ui.wine,
                          size: 27,
                        ),
                      ),
                    ),
                    Ui.space,
                    const Text(
                      'چی بگم؛ دستیار حرفه‌ای جذب و ارتباط',
                      style: Ui.heading,
                      textAlign: TextAlign.right,
                    ),
                    Ui.space,
                    const Text(
                      'با علم روان‌شناسی یاد می‌گیری چطور برای جذب دخترها حاضرجواب‌تر، جذاب‌تر و تأثیرگذارتر باشی؛ از شروع گفت‌وگو و مخ‌زدن تا جواب‌دادن در لحظه‌های حساس.',
                      style: Ui.body,
                      textAlign: TextAlign.right,
                    ),
                    Ui.space,
                    const Text(
                      'در رابطه هم کمکت می‌کنم با پارتنرت بهتر ارتباط بگیری، حرفت رو درست بزنی و رابطه رو گرم‌تر و محکم‌تر جلو ببری.',
                      style: Ui.body,
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        Ui.md,
        Ui.sm,
        Ui.md,
        Ui.md,
      ),
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (typing && index == messages.length) {
          return const _TypingBubble();
        }

        final message = messages[index];
        return _ChatBubble(message: message);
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

    return Align(
      alignment:
          user ? AlignmentDirectional.centerEnd : AlignmentDirectional.centerStart,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        margin: const EdgeInsets.only(bottom: Ui.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: Ui.md,
          vertical: Ui.sm,
        ),
        decoration: BoxDecoration(
          gradient: user ? Ui.accent : Ui.tile,
          border: user
              ? null
              : Border.all(color: Ui.stroke),
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(user ? 18 : 5),
            topEnd: Radius.circular(user ? 5 : 18),
            bottomStart: const Radius.circular(18),
            bottomEnd: const Radius.circular(18),
          ),
          boxShadow: user ? Ui.glow : Ui.shadow,
        ),
        child: Text(
          message.text,
          style: user ? Ui.body.copyWith(color: Ui.white) : Ui.body,
        ),
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        margin: const EdgeInsets.only(bottom: Ui.sm),
        padding: const EdgeInsets.symmetric(
          horizontal: Ui.md,
          vertical: Ui.sm,
        ),
        decoration: const BoxDecoration(
          gradient: Ui.tile,
          borderRadius: BorderRadiusDirectional.only(
            topStart: Radius.circular(5),
            topEnd: Radius.circular(18),
            bottomStart: Radius.circular(18),
            bottomEnd: Radius.circular(18),
          ),
          boxShadow: Ui.shadow,
        ),
        child: const Text(
          'در حال نوشتن…',
          style: Ui.note,
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.onSend,
  });

  final TextEditingController controller;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Ui.sm, Ui.xs, Ui.sm, Ui.sm),
      child: Row(
        textDirection: TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          IconButton(
            tooltip: 'افزودن عکس',
            onPressed: () => notice(
              context,
              'افزودن عکس در نسخه نمایشی هنوز فعال نیست',
            ),
            icon: const Icon(
              Icons.add_photo_alternate_outlined,
              color: Ui.primary,
            ),
          ),
          Ui.across,
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 4,
              contextMenuBuilder: fieldMenu,
              textInputAction: TextInputAction.newline,
              decoration: const InputDecoration(
                hintText: 'پیامت رو بنویس…',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: Ui.md,
                  vertical: Ui.sm,
                ),
              ),
            ),
          ),
          Ui.across,
          IconButton(
            tooltip: 'ارسال پیام',
            onPressed: onSend,
            icon: const Directionality(
              textDirection: TextDirection.ltr,
              child: Icon(
                Icons.send_rounded,
                color: Ui.primary,
              ),
            ),
          ),
        ],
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
