import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/photo_viewer.dart';

class PartnerChatPage extends StatefulWidget {
  const PartnerChatPage({
    super.key,
    required this.onHome,
    required this.onPet,
    required this.onGames,
    required this.onDaily,
    required this.onDayCounter,
    required this.onMemories,
    required this.onOccasions,
  });

  final VoidCallback onHome;
  final VoidCallback onPet;
  final VoidCallback onGames;
  final VoidCallback onDaily;
  final VoidCallback onDayCounter;
  final VoidCallback onMemories;
  final VoidCallback onOccasions;

  @override
  State<PartnerChatPage> createState() => _PartnerChatPageState();
}

class _PartnerChatPageState extends State<PartnerChatPage> {
  static const String _inviteCode = '۴۸۲۷۱۵';

  static const List<_RelationshipFeature> _features = [
    _RelationshipFeature(Icons.pets_outlined, 'پت مشترک'),
    _RelationshipFeature(Icons.sports_esports_outlined, 'بازی دونفره'),
    _RelationshipFeature(Icons.help_outline_rounded, 'سؤال روزانه'),
    _RelationshipFeature(Icons.photo_library_outlined, 'خاطره‌ها'),
    _RelationshipFeature(
      Icons.calendar_today_outlined,
      'شمارش روزهای رابطه',
    ),
    _RelationshipFeature(Icons.card_giftcard_outlined, 'مناسبت‌ها'),
  ];

  final TextEditingController _codeController = TextEditingController();
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _messagesScrollController = ScrollController();
  final FocusNode _messageFocus = FocusNode();

  final List<String> _requests = ['سارا', 'مریم'];
  final List<_ChatMessage> _messages = [];

  String? _partnerName;
  _ChatMessage? _replyingTo;
  _ChatMessage? _editingMessage;

  bool _featuresExpanded = false;
  bool _partnerTyping = false;
  Timer? _seenTimer;
  Timer? _typingTimer;
  Timer? _replyTimer;
  int _demoReplyIndex = 0;
  bool _recording = false;
  bool _recordCancel = false;
  int _recordSeconds = 0;
  Timer? _recordTimer;
  int _nextMessageId = 1;

  @override
  void dispose() {
    _codeController.dispose();
    _messageController.dispose();
    _messagesScrollController.dispose();
    _messageFocus.dispose();
    _recordTimer?.cancel();
    _seenTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    super.dispose();
  }

  void _showSnack(String text) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          text,
          textDirection: TextDirection.rtl,
          style: Ui.body.copyWith(
            color: Ui.white,
            fontWeight: FontWeight.w500,
          ),
        ),
        backgroundColor: Ui.ink,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
    );
  }

  void _comingSoon() {
    _showSnack('به‌زودی');
  }

  void _openFeature(String label) {
    setState(() => _featuresExpanded = false);
    switch (label) {
      case 'پت مشترک':
        widget.onPet();
      case 'بازی دونفره':
        widget.onGames();
      case 'سؤال روزانه':
        widget.onDaily();
      case 'خاطره‌ها':
        widget.onMemories();
      case 'شمارش روزهای رابطه':
        widget.onDayCounter();
      case 'مناسبت‌ها':
        widget.onOccasions();
      default:
        _comingSoon();
    }
  }

  Future<void> _copyInviteCode() async {
    await Clipboard.setData(const ClipboardData(text: _inviteCode));
    if (mounted) _showSnack('کد دعوت کپی شد ✓');
  }

  Future<void> _pasteCode() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = (data?.text ?? '').trim();
    if (!mounted) return;
    if (text.isEmpty) {
      _showSnack('چیزی برای چسباندن نیست');
      return;
    }
    setState(() {
      _codeController.text = text;
      _codeController.selection = TextSelection.collapsed(offset: text.length);
    });
  }

  void _sendPhoto() {
    setState(() {
      _messages.add(_ChatMessage(
        id: _nextMessageId++,
        text: '',
        time: _currentTime(),
        isMine: true,
        imageAsset: 'assets/images/product_flower.webp',
        seen: false,
      ));
    });
    _scrollToEnd();
    _simulatePartnerResponse();
  }

  // Demo simulation until the backend connects: the sent message gets one
  // tick, then two ticks when seen; the partner briefly shows typing and
  // then a demo reply arrives.
  void _simulatePartnerResponse() {
    _seenTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();

    _seenTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        for (final message in _messages) {
          if (message.isMine) message.seen = true;
        }
      });
    });

    _typingTimer = Timer(const Duration(milliseconds: 700), () {
      if (!mounted || _partnerName == null) return;
      setState(() => _partnerTyping = true);
      _scrollToEnd();
    });

    _replyTimer = Timer(const Duration(milliseconds: 2700), () {
      if (!mounted || _partnerName == null) return;
      const replies = [
        'چه خوب 🥰',
        'آره، موافقم',
        'دلم برات تنگ شده بود 🤍',
        'باشه عزیزم، حتماً',
      ];
      setState(() {
        _partnerTyping = false;
        _messages.add(_ChatMessage(
          id: _nextMessageId++,
          text: replies[_demoReplyIndex++ % replies.length],
          time: _currentTime(),
          isMine: false,
        ));
      });
      _scrollToEnd();
    });
  }

  void _cancelPartnerSimulation() {
    _seenTimer?.cancel();
    _typingTimer?.cancel();
    _replyTimer?.cancel();
    _partnerTyping = false;
  }

  void _startRecording() {
    setState(() {
      _recording = true;
      _recordCancel = false;
      _recordSeconds = 0;
    });
    _recordTimer?.cancel();
    _recordTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _recordSeconds++);
    });
  }

  void _finishRecording() {
    if (!_recording) return;
    _recordTimer?.cancel();
    final seconds = _recordSeconds < 1 ? 1 : _recordSeconds;
    final cancelled = _recordCancel;
    setState(() {
      _recording = false;
      _recordCancel = false;
      _recordSeconds = 0;
    });
    if (cancelled) {
      _showSnack('ضبط لغو شد');
      return;
    }
    setState(() {
      _messages.add(_ChatMessage(
        id: _nextMessageId++,
        text: '',
        time: _currentTime(),
        isMine: true,
        voiceSeconds: seconds,
        seen: false,
      ));
    });
    _scrollToEnd();
    _simulatePartnerResponse();
  }

  String _recordTime() {
    final m = (_recordSeconds ~/ 60).toString().padLeft(2, '0');
    final sec = (_recordSeconds % 60).toString().padLeft(2, '0');
    return _persianDigits('$m:$sec');
  }

  String _persianDigits(String value) {
    const english = '0123456789';
    const persian = '۰۱۲۳۴۵۶۷۸۹';

    return value.split('').map((character) {
      final index = english.indexOf(character);
      return index < 0 ? character : persian[index];
    }).join();
  }

  String _currentTime() {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');

    return _persianDigits('$hour:$minute');
  }

  // Demo messages only. Remove these initial messages for an empty live chat.
  List<_ChatMessage> _demoMessages() {
    return [
      _ChatMessage(
        id: _nextMessageId++,
        text: 'سلام عزیزم، روزت چطور بود؟ 🤍',
        time: '۲۱:۱۴',
        isMine: false,
      ),
      _ChatMessage(
        id: _nextMessageId++,
        text: 'سلام جانم، خوب بود. تو چطوری؟',
        time: '۲۱:۱۵',
        isMine: true,
      ),
      _ChatMessage(
        id: _nextMessageId++,
        text: 'الان که با تو حرف می‌زنم بهترم 🥰',
        time: '۲۱:۱۶',
        isMine: false,
        reaction: '❤️',
      ),
      _ChatMessage(
        id: _nextMessageId++,
        text: 'دلم برات تنگ شده بود',
        time: '۲۱:۱۷',
        isMine: true,
      ),
      _ChatMessage(
        id: _nextMessageId++,
        text: 'منم همین‌طور، فردا همدیگه رو ببینیم؟',
        time: '۲۱:۱۸',
        isMine: false,
      ),
      _ChatMessage(
        id: _nextMessageId++,
        text: 'حتماً، بریم همون کافه همیشگی؟ ☕',
        time: '۲۱:۱۹',
        isMine: true,
      ),
    ];
  }

  void _connect(String name) {
    FocusScope.of(context).unfocus();
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    _codeController.clear();
    _messageController.clear();

    _cancelPartnerSimulation();
    setState(() {
      _partnerName = name;
      _featuresExpanded = false;
      _replyingTo = null;
      _editingMessage = null;
      _requests.remove(name);
      _nextMessageId = 1;

      _messages
        ..clear()
        ..addAll(_demoMessages());
    });
  }

  void _connectWithCode() {
    if (_codeController.text.trim().isEmpty) {
      _showSnack('کد دعوت پارتنرت را وارد کن');
      return;
    }

    // Demo partner for invite-code connections.
    _connect('سارا');
  }

  void _rejectRequest(String name) {
    setState(() {
      _requests.remove(name);
    });

    _showSnack('درخواست رد شد');
  }

  Future<void> _confirmRemovePartner() async {
    FocusScope.of(context).unfocus();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Ui.white,
          insetPadding: const EdgeInsets.symmetric(horizontal: 28),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () {
                      Navigator.of(dialogContext).pop(false);
                    },
                    tooltip: 'بستن',
                    icon: const Icon(Icons.close_rounded),
                    color: Ui.muted,
                  ),
                ),
                Container(
                  width: 66,
                  height: 66,
                  decoration: BoxDecoration(
                    color: Ui.light,
                    shape: BoxShape.circle,
                    border: Border.all(color: Ui.soft),
                  ),
                  child: const Icon(
                    Icons.person_remove_outlined,
                    color: Ui.ruby,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'حذف پارتنر',
                  style: Ui.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'می‌خواهی اتصال با $_partnerName را قطع کنی؟',
                  style: Ui.body.copyWith(
                    color: Ui.muted,
                    height: 1.8,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: _GradientButton(
                        label: 'حذف پارتنر',
                        onTap: () {
                          Navigator.of(dialogContext).pop(true);
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _OutlineButton(
                        label: 'انصراف',
                        onTap: () {
                          Navigator.of(dialogContext).pop(false);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || confirmed != true) {
      return;
    }

    _messageController.clear();
    _codeController.clear();

    _cancelPartnerSimulation();
    setState(() {
      _partnerName = null;
      _featuresExpanded = false;
      _replyingTo = null;
      _editingMessage = null;
      _messages.clear();
    });
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_messagesScrollController.hasClients) {
        return;
      }

      _messagesScrollController.animateTo(
        _messagesScrollController.position.minScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _sendMessage() {
    final text = _messageController.text.trim();

    if (text.isEmpty) {
      return;
    }

    final editing = _editingMessage;

    if (editing != null) {
      setState(() {
        editing.text = text;
        editing.edited = true;
        _editingMessage = null;
        _replyingTo = null;
      });

      _messageController.clear();
      return;
    }

    final reply = _replyingTo;

    setState(() {
      _messages.add(
        _ChatMessage(
          id: _nextMessageId++,
          text: text,
          time: _currentTime(),
          isMine: true,
          quotedText: reply?.text,
          quotedName: reply == null
              ? null
              : reply.isMine
                  ? 'شما'
                  : _partnerName,
          seen: false,
        ),
      );

      _replyingTo = null;
      _editingMessage = null;
    });

    _messageController.clear();
    _scrollToEnd();
    _simulatePartnerResponse();
  }

  void _startReply(_ChatMessage message) {
    if (_editingMessage != null) {
      _messageController.clear();
    }

    setState(() {
      _editingMessage = null;
      _replyingTo = message;
    });

    _messageFocus.requestFocus();
  }

  void _toggleLike(_ChatMessage message) {
    setState(() {
      message.reaction = message.reaction == '❤️' ? null : '❤️';
    });
  }

  void _startEditing(_ChatMessage message) {
    setState(() {
      _replyingTo = null;
      _editingMessage = message;
    });

    _messageController.value = TextEditingValue(
      text: message.text,
      selection: TextSelection.collapsed(
        offset: message.text.length,
      ),
    );

    _messageFocus.requestFocus();
  }

  void _cancelComposerAction() {
    if (_editingMessage != null) {
      _messageController.clear();
    }

    setState(() {
      _replyingTo = null;
      _editingMessage = null;
    });
  }

  void _deleteMessage(_ChatMessage message) {
    setState(() {
      _messages.remove(message);

      if (_replyingTo == message) {
        _replyingTo = null;
      }

      if (_editingMessage == message) {
        _editingMessage = null;
        _messageController.clear();
      }
    });
  }

  Future<void> _showMessageMenu(_ChatMessage message) async {
    FocusScope.of(context).unfocus();

    // Telegram-style small popup: reaction emojis on top, then action rows.
    final action = await showDialog<String>(
      context: context,
      barrierColor: Ui.ink.withAlpha(70),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(horizontal: 36),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Ui.white,
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(color: Ui.soft),
                  boxShadow: [
                    BoxShadow(
                      color: Ui.primary.withAlpha(28),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    for (final reaction in [
                      '❤️',
                      '👍',
                      '👎',
                      '🔥',
                      '🥰',
                      '👏',
                      '😁',
                    ])
                      InkWell(
                        onTap: () {
                          Navigator.of(dialogContext).pop(reaction);
                        },
                        customBorder: const CircleBorder(),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          width: 40,
                          height: 40,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: message.reaction == reaction
                                ? Ui.pink
                                : Colors.transparent,
                            border: Border.all(
                              color: message.reaction == reaction
                                  ? Ui.blush
                                  : Colors.transparent,
                            ),
                          ),
                          child: Text(
                            reaction,
                            style: const TextStyle(fontSize: 22),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Container(
                decoration: BoxDecoration(
                  color: Ui.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Ui.soft),
                  boxShadow: [
                    BoxShadow(
                      color: Ui.primary.withAlpha(28),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _MessageMenuItem(
                        icon: Icons.reply_rounded,
                        label: 'پاسخ',
                        onTap: () {
                          Navigator.of(dialogContext).pop('reply');
                        },
                      ),
                      if (message.text.isNotEmpty)
                        _MessageMenuItem(
                          icon: Icons.content_copy_rounded,
                          label: 'کپی',
                          onTap: () {
                            Navigator.of(dialogContext).pop('copy');
                          },
                        ),
                      if (message.isMine && message.text.isNotEmpty)
                        _MessageMenuItem(
                          icon: Icons.edit_outlined,
                          label: 'ویرایش',
                          onTap: () {
                            Navigator.of(dialogContext).pop('edit');
                          },
                        ),
                      _MessageMenuItem(
                        icon: Icons.delete_outline_rounded,
                        label: 'حذف',
                        destructive: true,
                        onTap: () {
                          Navigator.of(dialogContext).pop('delete');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (!mounted || action == null || !_messages.contains(message)) {
      return;
    }

    switch (action) {
      case 'reply':
        _startReply(message);
        break;
      case 'copy':
        await Clipboard.setData(ClipboardData(text: message.text));
        if (mounted) _showSnack('کپی شد ✓');
        break;
      case 'edit':
        _startEditing(message);
        break;
      case 'delete':
        _deleteMessage(message);
        break;
      default:
        setState(() {
          message.reaction = message.reaction == action ? null : action;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Ui.background,
      child: SafeArea(
        bottom: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const _ChatBackground(),
            if (_partnerName == null)
              _buildAddPartnerPage()
            else
              _buildChatPage(),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Add partner
  // ---------------------------------------------------------------------------

  Widget _buildAddPartnerPage() {
    return ListView(
      key: const PageStorageKey<String>('partner-invitation'),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 112),
      children: [
        _buildInvitationHeader(),
        const SizedBox(height: 24),
        _buildEmptyAvatars(),
        const SizedBox(height: 22),
        _buildInviteCodeCard(),
        const SizedBox(height: 14),
        _buildPartnerCodeCard(),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Text(
            'درخواست‌های اتصال',
            style: Ui.heading,
          ),
        ),
        if (_requests.isNotEmpty) const SizedBox(height: 12),
        for (final name in _requests)
          Padding(
            key: ValueKey<String>(name),
            padding: const EdgeInsets.only(bottom: 5),
            child: _buildRequestCard(name),
          ),
      ],
    );
  }

  Widget _buildInvitationHeader() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _HeartChatIcon(size: 36),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'چت با پارتنر',
                style: Ui.hero,
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
        const SizedBox(height: 5),
        Text(
          'برای شروع، پارتنرت را اضافه کن',
          style: Ui.note.copyWith(
            fontSize: 13,
            height: 1.7,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildEmptyAvatars() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const _EmptyAvatar(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15),
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Ui.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Ui.soft),
                  boxShadow: [
                    BoxShadow(
                      color: Ui.primary.withAlpha(18),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  size: 21,
                  color: Ui.ruby,
                ),
              ),
            ),
            const _EmptyAvatar(),
          ],
        ),
        const SizedBox(height: 14),
        Text(
          'وقتی به هم وصل شوید، عکس‌هایتان اینجا می‌آید',
          style: Ui.note.copyWith(height: 1.7),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildInviteCodeCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 17, 18, 17),
      decoration: Ui.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle(
            icon: Icons.confirmation_number_outlined,
            title: 'کد دعوت من',
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Ui.background,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Ui.soft),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        _inviteCode,
                        style: Ui.hero.copyWith(
                          color: Ui.primary,
                          fontSize: 30,
                          letterSpacing: 6,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Material(
                  color: Ui.white,
                  shape: CircleBorder(
                    side: BorderSide(color: Ui.soft),
                  ),
                  child: IconButton(
                    onPressed: _copyInviteCode,
                    tooltip: 'کپی کد دعوت',
                    icon: const Icon(Icons.copy_rounded),
                    color: Ui.ruby,
                    iconSize: 21,
                    constraints: const BoxConstraints.tightFor(
                      width: 42,
                      height: 42,
                    ),
                    padding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'این کد را برای پارتنرت بفرست',
            style: Ui.note,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPartnerCodeCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: Ui.panel(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _CardTitle(
            icon: Icons.person_add_outlined,
            title: 'کد پارتنرت را وارد کن',
          ),
          const SizedBox(height: 15),
          TextField(
            controller: _codeController,
            textDirection: TextDirection.ltr,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            maxLines: 1,
            maxLength: 6,
            cursorColor: Ui.primary,
            style: Ui.heading.copyWith(
              color: Ui.ink,
              letterSpacing: 5,
            ),
            onSubmitted: (_) => _connectWithCode(),
            decoration: InputDecoration(
              hintText: 'کد دعوت پارتنرت',
              hintTextDirection: TextDirection.rtl,
              hintStyle: Ui.note.copyWith(
                color: Ui.muted,
                fontSize: 13,
                letterSpacing: 0,
              ),
              counterText: '',
              suffixIcon: IconButton(
                onPressed: _pasteCode,
                tooltip: 'چسباندن',
                icon: const Icon(Icons.content_paste_rounded, size: 20),
                color: Ui.ruby,
              ),
              filled: true,
              fillColor: Ui.background,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 15,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Ui.soft),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Ui.soft),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                  color: Ui.ruby,
                  width: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          _GradientButton(
            label: 'اتصال به پارتنر',
            height: 50,
            onTap: _connectWithCode,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(String name) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 13,
      ),
      decoration: Ui.panel(mini: true),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 300 ||
              MediaQuery.textScalerOf(context).scale(14) > 17;

          final details = Row(
            children: [
              const _PartnerAvatar(size: 46),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: Ui.title),
                    const SizedBox(height: 3),
                    Text(
                      'می‌خواهد به تو وصل شود',
                      style: Ui.note.copyWith(
                        fontSize: 11.5,
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );

          final actions = Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _GradientButton(
                label: 'قبول',
                height: 37,
                horizontalPadding: 16,
                onTap: () => _connect(name),
              ),
              const SizedBox(width: 7),
              _OutlineButton(
                label: 'رد',
                height: 37,
                horizontalPadding: 16,
                onTap: () => _rejectRequest(name),
              ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                details,
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerLeft,
                  child: actions,
                ),
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: details),
              const SizedBox(width: 8),
              actions,
            ],
          );
        },
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Connected partner chat
  // ---------------------------------------------------------------------------

  Widget _buildChatPage() {
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final availableHeight = constraints.maxHeight;
              final compact = availableHeight < 260;

              final panelHeight =
                  (availableHeight - 160).clamp(0.0, 330.0).toDouble();

              if (availableHeight < 145) {
                return _buildMessageArea();
              }

              return Column(
                children: [
                  _buildChatHeader(compact: compact),
                  if (!compact) ...[
                    _buildFeaturesPill(),
                    _buildFeaturesPanel(panelHeight),
                  ],
                  Expanded(child: _buildMessageArea()),
                ],
              );
            },
          ),
        ),
        _buildComposer(),
      ],
    );
  }

  Widget _buildChatHeader({required bool compact}) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        17,
        compact ? 4 : 10,
        17,
        compact ? 8 : 15,
      ),
      child: Row(
        children: [
          _PartnerAvatar(
            size: compact ? 44 : 58,
            online: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _partnerName!,
                  style: Ui.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 3),
                Text(
                  _partnerTyping ? 'در حال نوشتن…' : 'آنلاین',
                  style: Ui.note.copyWith(
                    color: Ui.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Ui.white,
              border: Border.all(color: Ui.soft.withAlpha(120)),
              boxShadow: [
                BoxShadow(
                  color: Ui.primary.withAlpha(20),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: PopupMenuButton<String>(
              tooltip: 'گزینه‌های بیشتر',
              padding: EdgeInsets.zero,
              color: Ui.white,
              elevation: 5,
              position: PopupMenuPosition.under,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Ui.soft),
              ),
              icon: const Icon(
                Icons.more_horiz_rounded,
                size: 24,
                color: Ui.ink,
              ),
              onSelected: (value) {
                if (value == 'remove') {
                  _confirmRemovePartner();
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem<String>(
                  value: 'remove',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.person_remove_outlined,
                        color: Ui.ruby,
                        size: 21,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'حذف پارتنر',
                        style: Ui.body.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturesPill() {
    final radius = BorderRadius.circular(26);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerRight,
            end: Alignment.centerLeft,
            colors: [
              Ui.pink,
              Ui.light,
              Ui.pearl,
            ],
          ),
          borderRadius: radius,
          border: Border.all(
            color: Ui.soft.withAlpha(170),
          ),
          boxShadow: [
            BoxShadow(
              color: Ui.primary.withAlpha(20),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () {
              FocusScope.of(context).unfocus();

              setState(() {
                _featuresExpanded = !_featuresExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(15, 8, 10, 8),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Ui.white,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Ui.primary.withAlpha(20),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Ui.ruby,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'امکانات رابطه',
                      style: Ui.title,
                    ),
                  ),
                  AnimatedRotation(
                    turns: _featuresExpanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      textDirection: TextDirection.ltr,
                      color: Ui.ruby,
                      size: 25,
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

  Widget _buildFeaturesPanel(double maxHeight) {
    return AnimatedSize(
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 220),
      curve: Curves.easeInOutCubic,
      alignment: Alignment.topCenter,
      child: !_featuresExpanded || maxHeight < 50
          ? const SizedBox(
              width: double.infinity,
              height: 8,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
              child: Container(
                constraints: BoxConstraints(
                  maxHeight: maxHeight,
                ),
                decoration: Ui.panel(),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: ListView.separated(
                    primary: false,
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    itemCount: _features.length,
                    separatorBuilder: (context, index) {
                      return Divider(
                        height: 1,
                        thickness: 1,
                        indent: 18,
                        endIndent: 18,
                        color: Ui.light,
                      );
                    },
                    itemBuilder: (context, index) {
                      final feature = _features[index];

                      return InkWell(
                        onTap: () => _openFeature(feature.label),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                feature.icon,
                                color: Ui.ruby,
                                size: 23,
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Text(
                                  feature.label,
                                  style: Ui.body.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const Icon(
                                Icons.chevron_left_rounded,
                                textDirection: TextDirection.ltr,
                                color: Ui.rose,
                                size: 23,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }

  Widget _buildMessageArea() {
    if (_messages.isEmpty) {
      return _buildEmptyChat();
    }

    return ListView.builder(
      controller: _messagesScrollController,
      reverse: true,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 4),
      itemCount: _messages.length + (_partnerTyping ? 1 : 0),
      itemBuilder: (context, index) {
        // The reversed list keeps the newest message above the composer.
        // The typing bubble only appears while the partner is typing.
        if (_partnerTyping && index == 0) {
          return const _TypingBubble();
        }

        final offset = _partnerTyping ? 1 : 0;
        final message = _messages[_messages.length - 1 - (index - offset)];

        return _MessageBubble(
          key: ValueKey<int>(message.id),
          message: message,
          onLongPress: () => _showMessageMenu(message),
          onDoubleTap: () => _toggleLike(message),
          onSwipeReply: () => _startReply(message),
        );
      },
    );
  }

  Widget _buildEmptyChat() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxHeight < 240;

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: compact ? 90 : 142,
                  height: compact ? 90 : 142,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        Ui.pink,
                        Ui.light,
                        Ui.light.withAlpha(45),
                      ],
                      stops: const [0.1, 0.72, 1],
                    ),
                  ),
                  child: Container(
                    width: compact ? 72 : 112,
                    height: compact ? 72 : 112,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Ui.background,
                          Ui.pink,
                        ],
                      ),
                      border: Border.all(
                        color: Ui.soft.withAlpha(140),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Ui.primary.withAlpha(15),
                          blurRadius: 25,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: _HeartChatIcon(
                      size: compact ? 42 : 62,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 12 : 20),
                Text(
                  'هنوز پیامی نیست',
                  style: Ui.heading,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 7),
                Text(
                  'اولین پیام را برای پارتنرت بفرست',
                  style: Ui.note.copyWith(
                    fontSize: 13,
                    height: 1.7,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Message composer
  // ---------------------------------------------------------------------------

  Widget _buildComposer() {
    final hasPreview = _replyingTo != null || _editingMessage != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 10),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              color: Ui.white,
              borderRadius: BorderRadius.circular(29),
              border: Border.all(
                color: Ui.soft,
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Ui.primary.withAlpha(18),
                  blurRadius: 22,
                  offset: const Offset(0, 6),
                ),
                BoxShadow(
                  color: Ui.primary.withAlpha(8),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOutCubic,
                  alignment: Alignment.bottomCenter,
                  child: hasPreview
                      ? _buildComposerPreview()
                      : const SizedBox(width: double.infinity),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 5, 5, 5),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _buildSendButton(),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 44),
                          child: TextField(
                            controller: _messageController,
                            focusNode: _messageFocus,
                            minLines: 1,
                            maxLines: 4,
                            keyboardType: TextInputType.multiline,
                            textInputAction: TextInputAction.newline,
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.start,
                            textAlignVertical: TextAlignVertical.center,
                            cursorColor: Ui.primary,
                            style: Ui.body.copyWith(
                              height: 1.6,
                            ),
                            decoration: InputDecoration(
                              hintText: 'پیامت را بنویس…',
                              hintStyle: Ui.body.copyWith(
                                color: Ui.muted,
                                fontWeight: FontWeight.w400,
                              ),
                              isDense: true,
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 2,
                                vertical: 11,
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                              disabledBorder: InputBorder.none,
                            ),
                          ),
                        ),
                      ),
                      GestureDetector(
                        key: const ValueKey('voice-record-button'),
                        onLongPressStart: (_) => _startRecording(),
                        onLongPressMoveUpdate: (details) {
                          final cancel = details.offsetFromOrigin.dx < -60;
                          if (cancel != _recordCancel) {
                            setState(() => _recordCancel = cancel);
                          }
                        },
                        onLongPressEnd: (_) => _finishRecording(),
                        onLongPressCancel: _finishRecording,
                        onLongPressUp: _finishRecording,
                        onTap: () =>
                            _showSnack('برای ضبط صدا، دکمه را نگه دار'),
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          child: Icon(
                            _recording
                                ? Icons.mic_rounded
                                : Icons.mic_none_rounded,
                            color: _recording ? Colors.red : Ui.ruby,
                            size: _recording ? 30 : 24,
                          ),
                        ),
                      ),
                      _ComposerIconButton(
                        icon: Icons.image_outlined,
                        tooltip: 'ارسال عکس',
                        onTap: _sendPhoto,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (_recording)
            Positioned(
              left: 0,
              right: 0,
              bottom: 68,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Ui.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Ui.soft),
                  boxShadow: [
                    BoxShadow(
                      color: Ui.primary.withAlpha(30),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _recordTime(),
                      style: Ui.body.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _recordCancel
                            ? 'رها کن تا لغو شود'
                            : 'در حال ضبط… رها کن تا ارسال شود، بکش تا لغو شود',
                        style: Ui.note.copyWith(
                          color: _recordCancel ? Colors.red : Ui.muted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSendButton() {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        gradient: Ui.accent,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(55),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          onPressed: _sendMessage,
          padding: EdgeInsets.zero,
          tooltip: _editingMessage == null ? 'ارسال پیام' : 'ذخیره ویرایش',
          icon: _editingMessage != null
              ? const Icon(
                  Icons.check_rounded,
                  color: Ui.white,
                  size: 25,
                )
              : const Icon(
                  Icons.send_rounded,
                  textDirection: TextDirection.ltr,
                  color: Ui.white,
                  size: 23,
                ),
        ),
      ),
    );
  }

  Widget _buildComposerPreview() {
    final editing = _editingMessage != null;
    final message = _editingMessage ?? _replyingTo!;

    final title = editing
        ? 'ویرایش پیام'
        : message.isMine
            ? 'پاسخ به خودت'
            : 'پاسخ به $_partnerName';

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 3),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 6,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: Ui.background,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Row(
          children: [
            IconButton(
              onPressed: _cancelComposerAction,
              tooltip: 'بستن',
              icon: const Icon(Icons.close_rounded),
              color: Ui.muted,
              iconSize: 20,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(
                width: 34,
                height: 36,
              ),
            ),
            Container(
              width: 3,
              height: 37,
              decoration: BoxDecoration(
                color: Ui.ruby,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Ui.action.copyWith(fontSize: 12),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message.text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Ui.note,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              editing ? Icons.edit_outlined : Icons.reply_rounded,
              color: Ui.ruby,
              size: 21,
            ),
            const SizedBox(width: 5),
          ],
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Local demo models
// -----------------------------------------------------------------------------

class _ChatMessage {
  _ChatMessage({
    required this.id,
    required this.text,
    required this.time,
    required this.isMine,
    this.quotedText,
    this.quotedName,
    this.reaction,
    this.imageAsset,
    this.voiceSeconds,
    this.seen = true,
  });

  final int id;
  String text;
  final String time;
  final bool isMine;
  final String? quotedText;
  final String? quotedName;

  final String? imageAsset;
  final int? voiceSeconds;
  String? reaction;
  bool edited = false;
  bool seen;
}

class _RelationshipFeature {
  const _RelationshipFeature(this.icon, this.label);

  final IconData icon;
  final String label;
}

// -----------------------------------------------------------------------------
// Message bubbles
// -----------------------------------------------------------------------------

class _MessageBubble extends StatefulWidget {
  const _MessageBubble({
    super.key,
    required this.message,
    required this.onLongPress,
    required this.onDoubleTap,
    required this.onSwipeReply,
  });

  final _ChatMessage message;
  final VoidCallback onLongPress;
  final VoidCallback onDoubleTap;
  final VoidCallback onSwipeReply;

  @override
  State<_MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends State<_MessageBubble>
    with SingleTickerProviderStateMixin {
  double _dragOffset = 0;
  // Manual double-tap detection: the gesture arena (horizontal drag for
  // swipe-reply + long-press) can swallow a fast double tap, so taps are
  // timed directly from pointer events instead.
  DateTime? _lastTapUpTime;
  Offset? _lastTapUpPosition;
  DateTime? _pointerDownTime;
  Offset? _pointerDownPosition;
  late final AnimationController _heartController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );
  late final Animation<double> _heartScale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.3, end: 1.25), weight: 45),
    TweenSequenceItem(tween: Tween(begin: 1.25, end: 1.0), weight: 25),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 30),
  ]).animate(CurvedAnimation(parent: _heartController, curve: Curves.easeOut));
  late final Animation<double> _heartOpacity = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.0, end: 1.0), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.0), weight: 40),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 30),
  ]).animate(_heartController);

  @override
  void dispose() {
    _heartController.dispose();
    super.dispose();
  }

  void _handleDoubleTap() {
    widget.onDoubleTap();
    if (widget.message.reaction == '❤️') {
      _heartController.forward(from: 0);
    }
  }

  void _onPointerDown(PointerDownEvent event) {
    _pointerDownTime = DateTime.now();
    _pointerDownPosition = event.position;
  }

  void _onPointerUp(PointerUpEvent event) {
    final downTime = _pointerDownTime;
    final downPosition = _pointerDownPosition;
    _pointerDownTime = null;
    _pointerDownPosition = null;
    if (downTime == null || downPosition == null) return;

    final now = DateTime.now();
    final held = now.difference(downTime);
    final moved = (event.position - downPosition).distance;
    // A swipe or a long press is not a tap.
    if (held > const Duration(milliseconds: 300) || moved > 18) {
      _lastTapUpTime = null;
      _lastTapUpPosition = null;
      return;
    }

    final lastTime = _lastTapUpTime;
    final lastPosition = _lastTapUpPosition;
    if (lastTime != null &&
        lastPosition != null &&
        now.difference(lastTime) <= const Duration(milliseconds: 400) &&
        (event.position - lastPosition).distance <= 48) {
      _lastTapUpTime = null;
      _lastTapUpPosition = null;
      _handleDoubleTap();
      return;
    }

    _lastTapUpTime = now;
    _lastTapUpPosition = event.position;
  }

  void _onPointerCancel(PointerCancelEvent event) {
    _pointerDownTime = null;
    _pointerDownPosition = null;
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.message;
    final mine = message.isMine;
    final hasReaction = message.reaction != null;

    final bubbleRadius = BorderRadius.only(
      topLeft: const Radius.circular(21),
      topRight: const Radius.circular(21),
      bottomLeft: Radius.circular(mine ? 21 : 6),
      bottomRight: Radius.circular(mine ? 6 : 21),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Align(
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: constraints.maxWidth * 0.82,
              ),
              child: Listener(
                onPointerDown: _onPointerDown,
                onPointerUp: _onPointerUp,
                onPointerCancel: _onPointerCancel,
                child: GestureDetector(
                  onLongPress: widget.onLongPress,
                  onHorizontalDragUpdate: (details) {
                    setState(() {
                      _dragOffset =
                          (_dragOffset + details.delta.dx).clamp(-72.0, 72.0);
                    });
                  },
                  onHorizontalDragEnd: (_) {
                    if (_dragOffset.abs() >= 56) {
                      widget.onSwipeReply();
                    }
                    setState(() => _dragOffset = 0);
                  },
                  onHorizontalDragCancel: () {
                    setState(() => _dragOffset = 0);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Transform.translate(
                    offset: Offset(_dragOffset, 0),
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Padding(
                          padding: EdgeInsets.only(
                            bottom: hasReaction ? 12 : 0,
                          ),
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(10, 4, 10, 3),
                            decoration: BoxDecoration(
                              color: mine ? null : Ui.white,
                              gradient: mine ? Ui.accent : null,
                              borderRadius: bubbleRadius,
                              border: mine
                                  ? null
                                  : Border.all(
                                      color: Ui.soft.withAlpha(180),
                                    ),
                              boxShadow: [
                                BoxShadow(
                                  color: Ui.primary.withAlpha(mine ? 27 : 15),
                                  blurRadius: mine ? 13 : 11,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (message.quotedText != null) ...[
                                  _QuotedMessage(
                                    name: message.quotedName ?? '',
                                    text: message.quotedText!,
                                    isMine: mine,
                                  ),
                                  const SizedBox(height: 7),
                                ],
                                if (message.imageAsset != null)
                                  GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onTap: () => showPhotoViewer(
                                      context,
                                      images: [message.imageAsset!],
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.asset(
                                        message.imageAsset!,
                                        width: 165,
                                        height: 105,
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, __, ___) =>
                                            const SizedBox(
                                          width: 165,
                                          height: 105,
                                          child: Icon(
                                            Icons.image_outlined,
                                            size: 48,
                                            color: Ui.rose,
                                          ),
                                        ),
                                      ),
                                    ),
                                  )
                                else if (message.voiceSeconds != null)
                                  _VoiceBubble(
                                    seconds: message.voiceSeconds!,
                                    mine: mine,
                                  )
                                else
                                  Text(
                                    message.text,
                                    textDirection: TextDirection.rtl,
                                    style: Ui.body.copyWith(
                                      color: mine ? Ui.white : Ui.ink,
                                      height: 1.35,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                const SizedBox(height: 2),
                                _MessageTime(message: message),
                              ],
                            ),
                          ),
                        ),
                        if (hasReaction)
                          Positioned(
                            bottom: 0,
                            left: mine ? null : 9,
                            right: mine ? 9 : null,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 34,
                                minHeight: 27,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 3,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Ui.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: Ui.soft,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Ui.primary.withAlpha(22),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Text(
                                message.reaction!,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.15,
                                ),
                              ),
                            ),
                          ),
                        Positioned.fill(
                          child: IgnorePointer(
                            child: Center(
                              child: AnimatedBuilder(
                                animation: _heartController,
                                builder: (context, child) {
                                  if (_heartController.isDismissed) {
                                    return const SizedBox.shrink();
                                  }
                                  return Opacity(
                                    opacity: _heartOpacity.value,
                                    child: Transform.scale(
                                      scale: _heartScale.value,
                                      child: child,
                                    ),
                                  );
                                },
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  size: 54,
                                  color: Ui.primary,
                                  shadows: [
                                    Shadow(
                                      color: Colors.white,
                                      blurRadius: 14,
                                    ),
                                  ],
                                ),
                              ),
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
        },
      ),
    );
  }
}

class _VoiceBubble extends StatefulWidget {
  const _VoiceBubble({required this.seconds, required this.mine});
  final int seconds;
  final bool mine;
  @override
  State<_VoiceBubble> createState() => _VoiceBubbleState();
}

class _VoiceBubbleState extends State<_VoiceBubble> {
  bool _playing = false;
  @override
  Widget build(BuildContext context) {
    final color = widget.mine ? Ui.white : Ui.primary;
    final m = (widget.seconds ~/ 60).toString().padLeft(2, '0');
    final sec = (widget.seconds % 60).toString().padLeft(2, '0');
    const bars = [
      8.0,
      14.0,
      20.0,
      12.0,
      22.0,
      16.0,
      10.0,
      18.0,
      24.0,
      13.0,
      19.0,
      9.0,
      15.0,
      21.0,
      11.0,
      17.0
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: () => setState(() => _playing = !_playing),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: widget.mine ? Ui.white.withAlpha(45) : Ui.light,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: color,
              size: 24,
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            for (final h in bars)
              Container(
                width: 3,
                height: h,
                margin: const EdgeInsets.symmetric(horizontal: 1.5),
                decoration: BoxDecoration(
                  color: color.withAlpha(_playing ? 255 : 170),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
          ],
        ),
        const SizedBox(width: 8),
        Text(
          '$m:$sec',
          textDirection: TextDirection.ltr,
          style: Ui.note.copyWith(color: color, fontSize: 11),
        ),
      ],
    );
  }
}

class _MessageTime extends StatelessWidget {
  const _MessageTime({required this.message});

  final _ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final color = message.isMine ? Ui.white.withAlpha(210) : Ui.muted;

    final style = Ui.note.copyWith(
      color: color,
      fontSize: 10,
      height: 1.3,
      fontWeight: FontWeight.w400,
    );

    return Wrap(
      direction: Axis.horizontal,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      runSpacing: 2,
      children: [
        if (message.edited)
          Text(
            'ویرایش شد',
            style: style,
          ),
        Text(
          message.time,
          textDirection: TextDirection.ltr,
          style: style,
        ),
        if (message.isMine)
          Icon(
            message.seen ? Icons.done_all_rounded : Icons.done_rounded,
            size: 15,
            color: color,
            textDirection: TextDirection.ltr,
          ),
      ],
    );
  }
}

class _QuotedMessage extends StatelessWidget {
  const _QuotedMessage({
    required this.name,
    required this.text,
    required this.isMine,
  });

  final String name;
  final String text;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(10, 7, 10, 7),
      decoration: BoxDecoration(
        color: isMine ? Ui.white.withAlpha(40) : Ui.light,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          right: BorderSide(
            color: isMine ? Ui.white.withAlpha(210) : Ui.ruby,
            width: 3,
          ),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Ui.label.copyWith(
              color: isMine ? Ui.white : Ui.primary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Ui.note.copyWith(
              color: isMine ? Ui.white.withAlpha(225) : Ui.ink,
              fontSize: 12,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: Ui.white,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
            bottomLeft: Radius.circular(6),
            bottomRight: Radius.circular(20),
          ),
          border: Border.all(
            color: Ui.soft.withAlpha(180),
          ),
          boxShadow: [
            BoxShadow(
              color: Ui.primary.withAlpha(15),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'در حال نوشتن…',
              style: Ui.note.copyWith(
                color: Ui.muted,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 9),
            const _TypingDots(),
          ],
        ),
      ),
    );
  }
}

class _TypingDots extends StatefulWidget {
  const _TypingDots();

  @override
  State<_TypingDots> createState() => _TypingDotsState();
}

class _TypingDotsState extends State<_TypingDots>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: List.generate(3, (index) {
            final phase = (_controller.value + index / 3) % 1.0;
            final strength = 1.0 - (phase * 2.0 - 1.0).abs();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.translate(
                offset: Offset(0, -2.5 * strength),
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color.lerp(
                      Ui.blush,
                      Ui.ruby,
                      strength,
                    ),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}

// -----------------------------------------------------------------------------
// Shared controls
// -----------------------------------------------------------------------------

class _GradientButton extends StatelessWidget {
  const _GradientButton({
    required this.label,
    required this.onTap,
    this.height = 46,
    this.horizontalPadding = 18,
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: Ui.accent,
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(36),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            constraints: BoxConstraints(minHeight: height),
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 7,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: Ui.button.copyWith(
                fontSize: height < 40 ? 12.5 : 14,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineButton extends StatelessWidget {
  const _OutlineButton({
    required this.label,
    required this.onTap,
    this.height = 46,
    this.horizontalPadding = 18,
  });

  final String label;
  final VoidCallback onTap;
  final double height;
  final double horizontalPadding;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return Material(
      color: Ui.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(color: Ui.soft),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          constraints: BoxConstraints(minHeight: height),
          padding: EdgeInsets.symmetric(
            horizontal: horizontalPadding,
            vertical: 7,
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Ui.button.copyWith(
              color: Ui.ink,
              fontSize: height < 40 ? 12.5 : 14,
            ),
          ),
        ),
      ),
    );
  }
}

class _CardTitle extends StatelessWidget {
  const _CardTitle({
    required this.icon,
    required this.title,
  });

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          color: Ui.ruby,
          size: 23,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            title,
            style: Ui.title,
          ),
        ),
      ],
    );
  }
}

class _ComposerIconButton extends StatelessWidget {
  const _ComposerIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 38,
      height: 44,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints.tightFor(
          width: 38,
          height: 44,
        ),
        icon: Icon(
          icon,
          color: Ui.ruby,
          size: 25,
        ),
      ),
    );
  }
}

class _MessageMenuItem extends StatelessWidget {
  const _MessageMenuItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.destructive = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      leading: Icon(
        icon,
        color: destructive ? Ui.wine : Ui.ruby,
        size: 23,
      ),
      title: Text(
        label,
        style: Ui.body.copyWith(
          color: destructive ? Ui.wine : Ui.ink,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _EmptyAvatar extends StatelessWidget {
  const _EmptyAvatar();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Ui.background,
            Ui.pink,
          ],
        ),
        border: Border.all(
          color: Ui.soft,
          width: 1.3,
        ),
        boxShadow: [
          BoxShadow(
            color: Ui.primary.withAlpha(17),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        '؟',
        style: Ui.hero.copyWith(
          color: Ui.rose,
          fontSize: 38,
          height: 1.3,
        ),
      ),
    );
  }
}

class _PartnerAvatar extends StatelessWidget {
  const _PartnerAvatar({
    required this.size,
    this.online = false,
  });

  final double size;
  final bool online;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Ui.light,
                    Ui.pink,
                  ],
                ),
                border: Border.all(
                  color: Ui.soft,
                  width: 1,
                ),
              ),
              child: Icon(
                Icons.person_outline_rounded,
                color: Ui.ruby,
                size: size * 0.57,
              ),
            ),
          ),
          if (online)
            Positioned(
              right: 0,
              bottom: 1,
              child: Container(
                width: size * 0.27,
                height: size * 0.27,
                decoration: BoxDecoration(
                  color: const Color(0xFF42C886),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Ui.white,
                    width: 2,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Heart-in-bubble illustration
// -----------------------------------------------------------------------------

class _HeartChatIcon extends StatelessWidget {
  const _HeartChatIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _HeartBubblePainter(
                color: Ui.ruby,
              ),
            ),
          ),
          Positioned(
            top: size * 0.245,
            child: Icon(
              Icons.favorite_rounded,
              size: size * 0.46,
              color: Ui.ruby,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeartBubblePainter extends CustomPainter {
  const _HeartBubblePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.045
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    final path = Path()
      ..moveTo(w * 0.49, h * 0.065)
      ..cubicTo(
        w * 0.22,
        h * 0.065,
        w * 0.055,
        h * 0.23,
        w * 0.055,
        h * 0.47,
      )
      ..cubicTo(
        w * 0.055,
        h * 0.59,
        w * 0.085,
        h * 0.67,
        w * 0.15,
        h * 0.74,
      )
      ..lineTo(w * 0.095, h * 0.94)
      ..lineTo(w * 0.29, h * 0.855)
      ..cubicTo(
        w * 0.355,
        h * 0.88,
        w * 0.415,
        h * 0.895,
        w * 0.5,
        h * 0.895,
      )
      ..cubicTo(
        w * 0.775,
        h * 0.895,
        w * 0.945,
        h * 0.73,
        w * 0.945,
        h * 0.47,
      )
      ..cubicTo(
        w * 0.945,
        h * 0.23,
        w * 0.775,
        h * 0.065,
        w * 0.49,
        h * 0.065,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HeartBubblePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

// -----------------------------------------------------------------------------
// Soft patterned background
// -----------------------------------------------------------------------------

class _ChatBackground extends StatelessWidget {
  const _ChatBackground();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Ui.light.withAlpha(105),
                      Ui.background,
                      Ui.white.withAlpha(175),
                      Ui.background,
                    ],
                    stops: const [0, 0.22, 0.65, 1],
                  ),
                ),
              ),
              const Positioned(
                top: 170,
                left: -85,
                child: _BackgroundGlow(size: 155),
              ),
              const Positioned(
                bottom: 55,
                right: -80,
                child: _BackgroundGlow(size: 160),
              ),
              const Positioned(
                top: 22,
                left: 77,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 17,
                  angle: -0.15,
                ),
              ),
              const Positioned(
                top: 154,
                right: 18,
                child: _PatternIcon(
                  icon: Icons.send_outlined,
                  size: 32,
                  angle: -0.55,
                ),
              ),
              const Positioned(
                top: 185,
                left: 28,
                child: _PatternIcon(
                  icon: Icons.chat_bubble_outline_rounded,
                  size: 24,
                  angle: -0.23,
                ),
              ),
              const Positioned(
                top: 235,
                right: 108,
                child: _PatternIcon(
                  icon: Icons.favorite_rounded,
                  size: 14,
                  angle: 0.2,
                ),
              ),
              const Positioned(
                top: 285,
                right: 40,
                child: _PatternDots(),
              ),
              const Positioned(
                top: 314,
                left: 94,
                child: _PatternIcon(
                  icon: Icons.auto_awesome_outlined,
                  size: 14,
                  angle: 0.12,
                ),
              ),
              const Positioned(
                top: 367,
                left: 16,
                child: _PatternIcon(
                  icon: Icons.shopping_bag_outlined,
                  size: 39,
                  angle: 0.26,
                ),
              ),
              const Positioned(
                top: 386,
                right: 11,
                child: _PatternIcon(
                  icon: Icons.location_on_outlined,
                  size: 32,
                  angle: 0.14,
                ),
              ),
              const Positioned(
                bottom: 222,
                left: 35,
                child: _PatternIcon(
                  icon: Icons.favorite_rounded,
                  size: 11,
                  angle: -0.16,
                ),
              ),
              const Positioned(
                bottom: 169,
                right: 28,
                child: _PatternDots(),
              ),
              const Positioned(
                bottom: 103,
                right: 95,
                child: _PatternIcon(
                  icon: Icons.favorite_border_rounded,
                  size: 16,
                  angle: 0.21,
                ),
              ),
              const Positioned(
                bottom: 69,
                left: 41,
                child: _PatternIcon(
                  icon: Icons.card_giftcard_outlined,
                  size: 33,
                  angle: 0.17,
                ),
              ),
              const Positioned(
                bottom: 29,
                right: 22,
                child: _PatternIcon(
                  icon: Icons.favorite_rounded,
                  size: 12,
                  angle: -0.18,
                ),
              ),
              const Positioned(
                top: 78,
                right: 31,
                child: _PatternDots(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackgroundGlow extends StatelessWidget {
  const _BackgroundGlow({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            Ui.blush.withAlpha(65),
            Ui.pink.withAlpha(35),
            Ui.pink.withAlpha(0),
          ],
          stops: const [0, 0.55, 1],
        ),
      ),
    );
  }
}

class _PatternIcon extends StatelessWidget {
  const _PatternIcon({
    required this.icon,
    required this.size,
    required this.angle,
  });

  final IconData icon;
  final double size;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Icon(
        icon,
        size: size,
        color: Ui.blush.withAlpha(74),
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

class _PatternDots extends StatelessWidget {
  const _PatternDots();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 23,
      height: 23,
      child: Wrap(
        spacing: 5,
        runSpacing: 5,
        children: List.generate(
          9,
          (index) => Container(
            width: 3,
            height: 3,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Ui.blush.withAlpha(
                index.isEven ? 78 : 46,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
