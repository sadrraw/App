import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/photo_viewer.dart';

const String _flowerAsset = 'assets/images/product_flower.webp';

const List<String> _reactions = <String>[
  '❤️',
  '👍',
  '👎',
  '🔥',
  '🥰',
  '👏',
  '😁',
];

String _persianDigits(String value) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';
  return value.replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => digits[int.parse(match.group(0)!)],
  );
}

String _clockTime(DateTime date) {
  final hour = date.hour.toString().padLeft(2, '0');
  final minute = date.minute.toString().padLeft(2, '0');
  return _persianDigits('$hour:$minute');
}

String _durationText(int totalSeconds) {
  final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
  final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
  return _persianDigits('$minutes:$seconds');
}

enum _MessageKind { text, photo, voice }

class _ChatUser {
  const _ChatUser({
    required this.id,
    required this.name,
    required this.city,
    this.avatarColor = const Color(0xFFFDEAF0),
    this.iconColor = const Color(0xFFE66B91),
  });

  final String id;
  final String name;
  final String city;
  final Color avatarColor;
  final Color iconColor;
}

const _me = _ChatUser(
  id: 'me',
  name: 'شما',
  city: 'تهران',
);

const _sara = _ChatUser(
  id: 'sara',
  name: 'سارا',
  city: 'تهران',
);

const _ali = _ChatUser(
  id: 'ali',
  name: 'علی',
  city: 'تهران',
  avatarColor: Color(0xFFF0E9F7),
  iconColor: Color(0xFFAA82AE),
);

const _negar = _ChatUser(
  id: 'negar',
  name: 'نگار',
  city: 'تهران',
  avatarColor: Color(0xFFFFEEEA),
  iconColor: Color(0xFFE58C8F),
);

const _maryam = _ChatUser(
  id: 'maryam',
  name: 'مریم',
  city: 'تهران',
  avatarColor: Color(0xFFFBE4ED),
  iconColor: Color(0xFFD9678C),
);

const _amir = _ChatUser(
  id: 'amir',
  name: 'امیر',
  city: 'اصفهان',
  avatarColor: Color(0xFFE9EFF8),
  iconColor: Color(0xFF8198BC),
);

const _niloofar = _ChatUser(
  id: 'niloofar',
  name: 'نیلوفر',
  city: 'شیراز',
  avatarColor: Color(0xFFF5E8F5),
  iconColor: Color(0xFFBF87B5),
);

const _reza = _ChatUser(
  id: 'reza',
  name: 'رضا',
  city: 'رشت',
  avatarColor: Color(0xFFE8F3F0),
  iconColor: Color(0xFF75A89D),
);

const _mahsa = _ChatUser(
  id: 'mahsa',
  name: 'مهسا',
  city: 'تبریز',
  avatarColor: Color(0xFFFFEAEF),
  iconColor: Color(0xFFDE7997),
);

class _QuotedMessage {
  const _QuotedMessage({
    required this.id,
    required this.sender,
    required this.preview,
  });

  final int id;
  final _ChatUser sender;
  final String preview;
}

class _ChatMessage {
  _ChatMessage({
    required this.id,
    required this.sender,
    required this.time,
    this.kind = _MessageKind.text,
    this.text = '',
    this.photoAsset,
    this.voiceSeconds = 0,
    this.quote,
    this.reaction,
    this.viewed = true,
  });

  final int id;
  final _ChatUser sender;
  final String time;
  final _MessageKind kind;
  String text;
  bool edited = false;
  final String? photoAsset;
  final int voiceSeconds;

  _QuotedMessage? quote;
  String? reaction;
  bool viewed;

  bool get isMine => sender.id == _me.id;

  String get preview {
    switch (kind) {
      case _MessageKind.text:
        return text;
      case _MessageKind.photo:
        return 'تصویر';
      case _MessageKind.voice:
        return 'پیام صوتی • ${_durationText(voiceSeconds)}';
    }
  }

  _QuotedMessage toQuote() {
    return _QuotedMessage(
      id: id,
      sender: sender,
      preview: preview,
    );
  }
}

// Local demonstration data only. No backend or network connection.
List<List<_ChatMessage>> _createDemoMessages() {
  return <List<_ChatMessage>>[
    <_ChatMessage>[
      _ChatMessage(
        id: 1,
        sender: _maryam,
        time: '۲۱:۰۴',
        text: 'سلام بچه‌ها! برای قرار اول کافه‌ی خوب سمت سعادت‌آباد سراغ دارین؟',
      ),
      _ChatMessage(
        id: 2,
        sender: _ali,
        time: '۲۱:۰۶',
        text: 'کافه ماه خیلی دنج و قشنگه، من چند بار رفتم.',
        reaction: '❤️',
      ),
      _ChatMessage(
        id: 3,
        sender: _negar,
        time: '۲۱:۰۸',
        text: 'منم تعریفش رو شنیدم، عکساش خیلی خوبه 😍',
      ),
      _ChatMessage(
        id: 4,
        sender: _sara,
        time: '۲۱:۱۰',
        kind: _MessageKind.photo,
        photoAsset: _flowerAsset,
      ),
      _ChatMessage(
        id: 5,
        sender: _ali,
        time: '۲۱:۱۲',
        kind: _MessageKind.voice,
        voiceSeconds: 18,
      ),
      _ChatMessage(
        id: 6,
        sender: _me,
        time: '۲۱:۱۴',
        text: 'مرسی! پس همین هفته امتحانش می‌کنم.',
      ),
    ],
    <_ChatMessage>[
      _ChatMessage(
        id: 7,
        sender: _niloofar,
        time: '۲۰:۴۲',
        text: 'سلام به همه! اگه یه روز وقت آزاد داشته باشین، کجا می‌رین؟ 🌸',
      ),
      _ChatMessage(
        id: 8,
        sender: _reza,
        time: '۲۰:۴۴',
        text: 'من که یه پیاده‌روی زیر بارون رشت رو با هیچی عوض نمی‌کنم.',
        reaction: '❤️',
      ),
      _ChatMessage(
        id: 9,
        sender: _amir,
        time: '۲۰:۴۷',
        text: 'یه عصر آروم کنار سی‌وسه‌پل و یه چای داغ ☕',
      ),
      _ChatMessage(
        id: 10,
        sender: _mahsa,
        time: '۲۰:۵۰',
        kind: _MessageKind.voice,
        voiceSeconds: 12,
      ),
      _ChatMessage(
        id: 11,
        sender: _me,
        time: '۲۰:۵۲',
        text: 'من یه جای سرسبز و خلوت رو انتخاب می‌کنم.',
      ),
      _ChatMessage(
        id: 12,
        sender: _sara,
        time: '۲۰:۵۵',
        text: 'چه انتخاب‌های خوبی! دلم یه سفر کوتاه می‌خواد 😍',
      ),
    ],
  ];
}

class DorhamiPage extends StatefulWidget {
  const DorhamiPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  State<DorhamiPage> createState() => _DorhamiPageState();
}

class _DorhamiPageState extends State<DorhamiPage>
    with TickerProviderStateMixin {
  final List<List<_ChatMessage>> _rooms = _createDemoMessages();

  final List<ScrollController> _scrollControllers = <ScrollController>[
    ScrollController(),
    ScrollController(),
  ];

  final List<TextEditingController> _textControllers =
      <TextEditingController>[
    TextEditingController(),
    TextEditingController(),
  ];

  final List<_QuotedMessage?> _replies = <_QuotedMessage?>[
    null,
    null,
  ];

  final List<_ChatMessage?> _editing = <_ChatMessage?>[null, null];

  _ChatMessage? get _currentEditing => _editing[_selectedTab];

  final Set<String> _blockedUsers = <String>{};

  final Map<int, AnimationController> _viewTimers =
      <int, AnimationController>{};

  final FocusNode _composerFocus = FocusNode();

  late final AnimationController _tabAnimation;
  late final AnimationController _typingTimer;
  late final AnimationController _recordingAnimation;
  late final AnimationController _playbackController;

  int _selectedTab = 0;
  int _nextMessageId = 100;

  _ChatUser? _typingUser;
  int _typingRoom = 0;

  bool _recording = false;
  bool _cancelRecording = false;

  final Stopwatch _recordingWatch = Stopwatch();

  int? _playingMessageId;

  TextEditingController get _textController =>
      _textControllers[_selectedTab];

  _QuotedMessage? get _currentReply => _replies[_selectedTab];

  @override
  void initState() {
    super.initState();

    _tabAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
      value: 1,
    );

    _typingTimer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5000),
      animationBehavior: AnimationBehavior.preserve,
    )..addListener(_updateTyping);

    _recordingAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
      animationBehavior: AnimationBehavior.preserve,
    );

    _playbackController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener(_playbackStatusChanged);

    _scheduleTyping();
  }

  @override
  void dispose() {
    _recordingWatch.stop();

    for (final timer in _viewTimers.values) {
      timer.dispose();
    }
    _viewTimers.clear();

    for (final controller in _scrollControllers) {
      controller.dispose();
    }

    for (final controller in _textControllers) {
      controller.dispose();
    }

    _composerFocus.dispose();
    _tabAnimation.dispose();
    _typingTimer.dispose();
    _recordingAnimation.dispose();
    _playbackController.dispose();

    super.dispose();
  }

  void _showSnack(String message) {
    if (!mounted) return;

    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            textDirection: TextDirection.rtl,
            style: Ui.button.copyWith(color: Ui.white),
          ),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Ui.ink,
          duration: const Duration(milliseconds: 2200),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
  }

  void _changeTab(int index) {
    if (_selectedTab == index || _recording) return;

    _typingTimer.stop();
    _stopPlayback();

    setState(() {
      _selectedTab = index;
      _typingUser = null;
    });

    _tabAnimation.forward(from: 0);
    _scheduleTyping();
  }

  void _scheduleTyping() {
    _typingRoom = _selectedTab;
    _typingTimer.stop();

    if (_typingUser != null && mounted) {
      setState(() {
        _typingUser = null;
      });
    }

    _typingTimer.forward(from: 0);
  }

  void _updateTyping() {
    if (!mounted || _typingRoom != _selectedTab) return;

    final progress = _typingTimer.value;

    if (progress >= 0.44 && progress < 1) {
      if (_typingUser != null) return;

      final candidates = _selectedTab == 0
          ? const <_ChatUser>[_sara, _negar, _maryam, _ali]
          : const <_ChatUser>[_niloofar, _sara, _amir, _reza, _mahsa];

      for (final user in candidates) {
        if (!_blockedUsers.contains(user.id) &&
            _rooms[_selectedTab].any(
              (message) => message.sender.id == user.id,
            )) {
          setState(() {
            _typingUser = user;
          });
          break;
        }
      }
    } else if (progress >= 1 && _typingUser != null) {
      setState(() {
        _typingUser = null;
      });
    }
  }

  void _simulateFirstView(_ChatMessage message) {
    // A disposable, vsync-backed two-second timer. The first view by
    // anyone in this public room changes one tick into two ticks.
    final timer = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
      animationBehavior: AnimationBehavior.preserve,
    );

    _viewTimers[message.id] = timer;

    timer.forward().then<void>((_) {
      if (!mounted) return;

      final completedTimer = _viewTimers.remove(message.id);
      completedTimer?.dispose();

      if (!_rooms.any((room) => room.contains(message))) return;

      setState(() {
        message.viewed = true;
      });
    });
  }

  void _scrollToNewest(int tab) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || tab != _selectedTab) return;

      final controller = _scrollControllers[tab];
      if (!controller.hasClients) return;

      controller.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _sendText() {
    if (_recording) return;

    final value = _textController.text.trim();
    if (value.isEmpty) return;

    _textController.clear();

    final editing = _currentEditing;
    if (editing != null) {
      setState(() {
        editing.text = value;
        editing.edited = true;
        _editing[_selectedTab] = null;
        _replies[_selectedTab] = null;
        // Keep quotes of this message in sync with the new text.
        for (final room in _rooms) {
          for (final item in room) {
            if (item.quote?.id == editing.id) {
              item.quote = editing.toQuote();
            }
          }
        }
        for (int i = 0; i < _replies.length; i++) {
          if (_replies[i]?.id == editing.id) {
            _replies[i] = editing.toQuote();
          }
        }
      });
      return;
    }

    _sendMessage(
      kind: _MessageKind.text,
      text: value,
    );
  }

  void _sendPhoto() {
    if (_recording) return;

    _sendMessage(
      kind: _MessageKind.photo,
      photoAsset: _flowerAsset,
    );
  }

  void _sendMessage({
    required _MessageKind kind,
    String text = '',
    String? photoAsset,
    int voiceSeconds = 0,
  }) {
    final tab = _selectedTab;

    final message = _ChatMessage(
      id: _nextMessageId++,
      sender: _me,
      time: _clockTime(DateTime.now()),
      kind: kind,
      text: text,
      photoAsset: photoAsset,
      voiceSeconds: voiceSeconds,
      quote: _replies[tab],
      viewed: false,
    );

    setState(() {
      _rooms[tab].add(message);
      _replies[tab] = null;
    });

    _simulateFirstView(message);
    _scrollToNewest(tab);
    _scheduleTyping();
  }

  void _replyTo(_ChatMessage message) {
    if (_recording || !_rooms[_selectedTab].contains(message)) return;

    if (_currentEditing != null) _textController.clear();
    setState(() {
      _editing[_selectedTab] = null;
      _replies[_selectedTab] = message.toQuote();
    });

    _composerFocus.requestFocus();
  }

  void _startEditing(_ChatMessage message) {
    if (_recording ||
        !message.isMine ||
        message.kind != _MessageKind.text ||
        !_rooms[_selectedTab].contains(message)) {
      return;
    }

    setState(() {
      _replies[_selectedTab] = null;
      _editing[_selectedTab] = message;
    });

    _textController.value = TextEditingValue(
      text: message.text,
      selection: TextSelection.collapsed(offset: message.text.length),
    );
    _composerFocus.requestFocus();
  }

  void _cancelEditing() {
    _textController.clear();
    setState(() => _editing[_selectedTab] = null);
  }

  void _clearReply() {
    setState(() {
      _replies[_selectedTab] = null;
    });
  }

  void _toggleHeart(_ChatMessage message) {
    if (!mounted || !_rooms[_selectedTab].contains(message)) return;

    setState(() {
      message.reaction = message.reaction == '❤️' ? null : '❤️';
    });
  }

  void _setReaction(_ChatMessage message, String reaction) {
    if (!mounted || !_rooms[_selectedTab].contains(message)) return;

    setState(() {
      message.reaction = reaction;
    });
  }

  Future<void> _copyMessage(_ChatMessage message) async {
    if (message.kind != _MessageKind.text) return;

    try {
      await Clipboard.setData(ClipboardData(text: message.text));

      if (!mounted) return;
      _showSnack('کپی شد');
    } on PlatformException {
      if (!mounted) return;
      _showSnack('کپی پیام انجام نشد');
    }
  }

  void _deleteMessage(_ChatMessage message) {
    if (!message.isMine) return;

    _viewTimers.remove(message.id)?.dispose();

    if (_playingMessageId == message.id) {
      _stopPlayback();
    }

    setState(() {
      _rooms[_selectedTab].remove(message);

      for (int index = 0; index < _replies.length; index++) {
        if (_replies[index]?.id == message.id) {
          _replies[index] = null;
        }
        if (_editing[index] == message) {
          _editing[index] = null;
          _textControllers[index].clear();
        }
      }

      for (final room in _rooms) {
        for (final item in room) {
          if (item.quote?.id == message.id) {
            item.quote = null;
          }
        }
      }
    });
  }

  Future<bool> _confirm({
    required String title,
    required String description,
    required String confirmLabel,
    required IconData icon,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x4448263D),
      builder: (dialogContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: Ui.white,
            surfaceTintColor: Colors.transparent,
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 22,
              vertical: 24,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Ui.stroke),
            ),
            titlePadding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
            contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            title: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Ui.light,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    color: Ui.wine,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: Ui.heading,
                  ),
                ),
              ],
            ),
            content: Text(
              description,
              style: Ui.body.copyWith(height: 1.8),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(
                  'انصراف',
                  style: Ui.action.copyWith(color: Ui.muted),
                ),
              ),
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: Ui.accent,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: Ui.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    confirmLabel,
                    style: Ui.button,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    return result ?? false;
  }

  Future<void> _reportMessage(_ChatMessage message) async {
    final confirmed = await _confirm(
      title: 'گزارش پیام',
      description: 'می‌خوای این پیام رو برای بررسی گزارش کنی؟',
      confirmLabel: 'گزارش',
      icon: Icons.flag_outlined,
    );

    if (!mounted || !confirmed) return;

    _showSnack('گزارش ثبت شد');
  }

  Future<void> _reportUser(_ChatUser user) async {
    final confirmed = await _confirm(
      title: 'گزارش کاربر',
      description: 'می‌خوای ${user.name} رو برای بررسی گزارش کنی؟',
      confirmLabel: 'گزارش',
      icon: Icons.flag_outlined,
    );

    if (!mounted || !confirmed) return;

    _showSnack('گزارش ثبت شد');
  }

  Future<void> _blockUser(_ChatUser user) async {
    final confirmed = await _confirm(
      title: 'مسدود کردن کاربر',
      description:
          'با مسدود کردن ${user.name}، دیگه پیام‌هاش رو در دورهمی نمی‌بینی. مطمئنی؟',
      confirmLabel: 'مسدود کردن',
      icon: Icons.block_outlined,
    );

    if (!mounted || !confirmed) return;

    final playingBlockedMessage = _rooms.any(
      (room) => room.any(
        (message) =>
            message.id == _playingMessageId &&
            message.sender.id == user.id,
      ),
    );

    if (playingBlockedMessage) {
      _stopPlayback();
    }

    setState(() {
      _blockedUsers.add(user.id);

      for (final room in _rooms) {
        room.removeWhere((message) => message.sender.id == user.id);

        for (final message in room) {
          if (message.quote?.sender.id == user.id) {
            message.quote = null;
          }
        }
      }

      for (int index = 0; index < _replies.length; index++) {
        if (_replies[index]?.sender.id == user.id) {
          _replies[index] = null;
        }
      }

      if (_typingUser?.id == user.id) {
        _typingUser = null;
      }
    });

    _showSnack('${user.name} مسدود شد');
  }

  Future<void> _showUserOptions(_ChatUser user) async {
    if (user.id == _me.id || _recording) return;

    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: const Color(0x4448263D),
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Container(
                decoration: Ui.panel(),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(24),
                  clipBehavior: Clip.antiAlias,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 38,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Ui.soft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 18),
                        Row(
                          children: [
                            _UserAvatar(
                              user: user,
                              size: 56,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(user.name, style: Ui.heading),
                                  const SizedBox(height: 3),
                                  Text(user.city, style: Ui.note),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Divider(
                          color: Ui.stroke,
                          height: 1,
                        ),
                        const SizedBox(height: 8),
                        _OptionRow(
                          icon: Icons.favorite_border_rounded,
                          label: 'دعوت به چت پارتنر',
                          color: Ui.primary,
                          onTap: () =>
                              Navigator.of(sheetContext).pop('invite'),
                        ),
                        _OptionRow(
                          icon: Icons.flag_outlined,
                          label: 'گزارش',
                          onTap: () =>
                              Navigator.of(sheetContext).pop('report'),
                        ),
                        _OptionRow(
                          icon: Icons.block_outlined,
                          label: 'مسدود کردن',
                          color: Ui.wine,
                          onTap: () =>
                              Navigator.of(sheetContext).pop('block'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    switch (action) {
      case 'invite':
        _showSnack('دعوت برای ${user.name} فرستاده شد');
        break;
      case 'report':
        await _reportUser(user);
        break;
      case 'block':
        await _blockUser(user);
        break;
    }
  }

  Future<void> _showMessageMenu(
    _ChatMessage message,
    Rect anchor,
  ) async {
    if (_recording) return;

    final action = await showDialog<String>(
      context: context,
      useSafeArea: false,
      barrierDismissible: true,
      barrierColor: const Color(0x3348263D),
      builder: (dialogContext) {
        final media = MediaQuery.of(dialogContext);

        return Directionality(
          textDirection: TextDirection.rtl,
          child: CustomSingleChildLayout(
            delegate: _MessageMenuPosition(
              anchor: anchor,
              padding: EdgeInsets.fromLTRB(
                media.padding.left + 12,
                media.padding.top + 12,
                media.padding.right + 12,
                media.viewInsets.bottom +
                    media.padding.bottom +
                    12,
              ),
              isMine: message.isMine,
            ),
            child: Container(
              decoration: Ui.panel(),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(24),
                clipBehavior: Clip.antiAlias,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: Ui.light,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          textDirection: TextDirection.ltr,
                          children: [
                            for (final emoji in _reactions)
                              Expanded(
                                child: Material(
                                  color: message.reaction == emoji
                                      ? Ui.white
                                      : Colors.transparent,
                                  shape: const CircleBorder(),
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () =>
                                        Navigator.of(dialogContext).pop(emoji),
                                    child: SizedBox(
                                      height: 38,
                                      child: Center(
                                        child: Padding(
                                          padding: const EdgeInsets.all(2),
                                          child: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              emoji,
                                              style: const TextStyle(
                                                fontSize: 23,
                                                height: 1.2,
                                              ),
                                            ),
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
                      const SizedBox(height: 6),
                      _OptionRow(
                        icon: Icons.reply_rounded,
                        label: 'پاسخ',
                        onTap: () =>
                            Navigator.of(dialogContext).pop('reply'),
                      ),
                      if (message.kind == _MessageKind.text)
                        _OptionRow(
                          icon: Icons.copy_rounded,
                          label: 'کپی',
                          onTap: () =>
                              Navigator.of(dialogContext).pop('copy'),
                        ),
                      if (message.isMine &&
                          message.kind == _MessageKind.text)
                        _OptionRow(
                          icon: Icons.edit_outlined,
                          label: 'ویرایش',
                          onTap: () =>
                              Navigator.of(dialogContext).pop('edit'),
                        ),
                      Divider(
                        color: Ui.stroke,
                        height: 1,
                        indent: 10,
                        endIndent: 10,
                      ),
                      if (message.isMine)
                        _OptionRow(
                          icon: Icons.delete_outline_rounded,
                          label: 'حذف',
                          color: Ui.wine,
                          onTap: () =>
                              Navigator.of(dialogContext).pop('delete'),
                        )
                      else
                        _OptionRow(
                          icon: Icons.flag_outlined,
                          label: 'گزارش',
                          color: Ui.wine,
                          onTap: () =>
                              Navigator.of(dialogContext).pop('report'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || action == null) return;

    if (_reactions.contains(action)) {
      _setReaction(message, action);
      return;
    }

    switch (action) {
      case 'reply':
        _replyTo(message);
        break;
      case 'copy':
        await _copyMessage(message);
        break;
      case 'edit':
        _startEditing(message);
        break;
      case 'delete':
        _deleteMessage(message);
        break;
      case 'report':
        await _reportMessage(message);
        break;
    }
  }

  Future<void> _openPhoto(_ChatMessage message) async {
    if (!mounted ||
        _recording ||
        !_rooms[_selectedTab].contains(message)) {
      return;
    }

    await showPhotoViewer(
      context,
      images: <String>[message.photoAsset ?? _flowerAsset],
      initialIndex: 0,
      fallbackIcon: Icons.image_outlined,
    );
  }

  void _playbackStatusChanged(AnimationStatus status) {
    if (!mounted || status != AnimationStatus.completed) return;

    setState(() {
      _playingMessageId = null;
    });
  }

  void _togglePlayback(_ChatMessage message) {
    if (_recording || message.kind != _MessageKind.voice) return;

    if (_playingMessageId == message.id) {
      if (_playbackController.isAnimating) {
        _playbackController.stop();
      } else {
        _playbackController.forward();
      }

      setState(() {});
      return;
    }

    _playbackController.stop();
    _playbackController.duration = Duration(
      seconds: message.voiceSeconds > 0 ? message.voiceSeconds : 1,
    );

    setState(() {
      _playingMessageId = message.id;
    });

    // Simulated voice playback, without device audio or recording.
    _playbackController.forward(from: 0);
  }

  void _stopPlayback() {
    _playbackController.stop();
    _playbackController.reset();

    if (_playingMessageId != null && mounted) {
      setState(() {
        _playingMessageId = null;
      });
    }
  }

  void _startRecording(LongPressStartDetails details) {
    if (_recording) return;

    _stopPlayback();

    _recordingWatch
      ..reset()
      ..start();

    setState(() {
      _recording = true;
      _cancelRecording = false;
    });

    _recordingAnimation.repeat();
  }

  void _moveRecording(LongPressMoveUpdateDetails details) {
    if (!_recording) return;

    final shouldCancel = details.offsetFromOrigin.distance >= 64;

    if (shouldCancel != _cancelRecording) {
      setState(() {
        _cancelRecording = shouldCancel;
      });
    }
  }

  void _finishRecording({bool forceCancel = false}) {
    if (!_recording) return;

    _recordingWatch.stop();
    _recordingAnimation.stop();

    final shouldCancel = forceCancel || _cancelRecording;
    final milliseconds = _recordingWatch.elapsedMilliseconds;
    final seconds = ((milliseconds + 999) ~/ 1000).clamp(1, 86400).toInt();

    setState(() {
      _recording = false;
      _cancelRecording = false;
    });

    if (shouldCancel) {
      _showSnack('ضبط لغو شد');
      return;
    }

    _sendMessage(
      kind: _MessageKind.voice,
      voiceSeconds: seconds,
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Ui.white,
              shape: BoxShape.circle,
              border: Border.all(color: Ui.stroke),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x12B93760),
                  blurRadius: 14,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.onBack,
                child: Center(
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    textDirection: TextDirection.ltr,
                    color: Ui.ink,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _DorhamiMark(),
                    const SizedBox(width: 7),
                    Flexible(
                      child: Text(
                        'دورهمی',
                        style: Ui.hero.copyWith(
                          color: Ui.ink,
                          fontWeight: FontWeight.w800,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'با کاربرهای شهرت و همه‌ی ایران حرف بزن',
                  textAlign: TextAlign.center,
                  style: Ui.note.copyWith(
                    fontSize: 11.5,
                    height: 1.6,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 50),
        ],
      ),
    );
  }

  Widget _buildTabs() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Ui.light,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: Ui.stroke),
        ),
        child: Row(
          children: [
            Expanded(
              child: _RoomTab(
                label: 'شهر من',
                icon: Icons.location_on_rounded,
                selected: _selectedTab == 0,
                onTap: () => _changeTab(0),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _RoomTab(
                label: 'همه کاربرها',
                icon: Icons.groups_rounded,
                selected: _selectedTab == 1,
                onTap: () => _changeTab(1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageList(int tab) {
    final messages = _rooms[tab];

    if (messages.isEmpty) {
      return const _EmptyChat();
    }

    return ListView.builder(
      key: PageStorageKey<String>('dorhami-room-$tab'),
      controller: _scrollControllers[tab],
      reverse: true,
      primary: false,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(
        parent: ClampingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 6),
      itemCount: messages.length,
      findChildIndexCallback: (key) {
        if (key is! ValueKey<int>) return null;

        final index = messages.indexWhere(
          (message) => message.id == key.value,
        );

        return index < 0 ? null : messages.length - 1 - index;
      },
      itemBuilder: (context, index) {
        final message = messages[messages.length - 1 - index];

        return _MessageRow(
          key: ValueKey<int>(message.id),
          message: message,
          playback: _playbackController,
          isActiveVoice: _playingMessageId == message.id,
          isPlaying: _playingMessageId == message.id &&
              _playbackController.isAnimating,
          onVoiceTap: () => _togglePlayback(message),
          onReply: () => _replyTo(message),
          onDoubleTap: () => _toggleHeart(message),
          onLongPress: (rect) => _showMessageMenu(message, rect),
          onUserTap: () => _showUserOptions(message.sender),
          onPhotoTap: () => _openPhoto(message),
        );
      },
    );
  }

  Widget _buildChatArea() {
    return Stack(
      fit: StackFit.expand,
      children: [
        FadeTransition(
          opacity: _tabAnimation.drive(
            Tween<double>(begin: 0.35, end: 1).chain(
              CurveTween(curve: Curves.easeOut),
            ),
          ),
          child: SlideTransition(
            position: _tabAnimation.drive(
              Tween<Offset>(
                begin: Offset(_selectedTab == 0 ? 0.05 : -0.05, 0),
                end: Offset.zero,
              ).chain(
                CurveTween(curve: Curves.easeOutCubic),
              ),
            ),
            child: IndexedStack(
              index: _selectedTab,
              sizing: StackFit.expand,
              children: [
                _buildMessageList(0),
                _buildMessageList(1),
              ],
            ),
          ),
        ),
        if (_recording)
          Positioned(
            left: 14,
            right: 14,
            bottom: 8,
            child: IgnorePointer(
              child: _RecordingPill(
                animation: _recordingAnimation,
                watch: _recordingWatch,
                cancelling: _cancelRecording,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTypingIndicator() {
    final user = _typingUser;

    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      alignment: Alignment.bottomCenter,
      child: user == null || _recording
          ? const SizedBox(
              width: double.infinity,
              height: 0,
            )
          : Padding(
              padding: const EdgeInsets.fromLTRB(20, 2, 20, 7),
              child: Row(
                children: [
                  _TypingDots(animation: _typingTimer),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${user.name} در حال نوشتن است…',
                      style: Ui.note.copyWith(
                        color: Ui.muted,
                        fontSize: 11.5,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildReplyPreview() {
    final reply = _currentReply;

    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: reply == null
          ? const SizedBox(
              width: double.infinity,
              height: 0,
            )
          : Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(5, 8, 12, 8),
                decoration: Ui.panel(mini: true),
                child: Row(
                  children: [
                    Icon(
                      Icons.reply_rounded,
                      color: Ui.ruby,
                      size: 23,
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(width: 9),
                    Container(
                      width: 3,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Ui.ruby,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            reply.sender.name,
                            style: Ui.label.copyWith(
                              color: Ui.primary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            reply.preview,
                            style: Ui.note.copyWith(
                              color: Ui.ink,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _clearReply,
                      tooltip: 'لغو پاسخ',
                      icon: Icon(
                        Icons.close_rounded,
                        size: 21,
                        color: Ui.muted,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      padding: const EdgeInsets.all(7),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildComposerBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(6, 5, 5, 5),
      decoration: BoxDecoration(
        color: Ui.white,
        borderRadius: BorderRadius.circular(29),
        border: Border.all(
          color: Ui.soft,
          width: 1,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12B93760),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
          BoxShadow(
            color: Color(0x08D94876),
            blurRadius: 5,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Semantics(
            button: true,
            label: _currentEditing == null ? 'ارسال پیام' : 'ذخیره ویرایش',
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: Ui.accent,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x35D94876),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Material(
                type: MaterialType.transparency,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: _sendText,
                  child: Center(
                    child: _currentEditing != null
                        ? const Icon(
                            Icons.check_rounded,
                            size: 25,
                            color: Ui.white,
                          )
                        : const Icon(
                            Icons.send_rounded,
                            textDirection: TextDirection.ltr,
                            size: 23,
                            color: Ui.white,
                          ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              key: ValueKey<String>('dorhami-input-$_selectedTab'),
              controller: _textController,
              focusNode: _composerFocus,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.right,
              textAlignVertical: TextAlignVertical.center,
              minLines: 1,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              cursorColor: Ui.primary,
              cursorWidth: 1.6,
              style: Ui.body.copyWith(
                height: 1.65,
                color: Ui.ink,
              ),
              decoration: InputDecoration(
                hintText: 'پیامت را بنویس…',
                hintMaxLines: 1,
                hintStyle: Ui.body.copyWith(
                  color: Ui.muted,
                  fontSize: 13,
                ),
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 9,
                ),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'برای ضبط صدا دکمه را نگه دار',
            child: Listener(
              onPointerCancel: (_) {
                if (_recording) {
                  _finishRecording(forceCancel: true);
                }
              },
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _showSnack('برای ضبط صدا، دکمه را نگه دار');
                },
                onLongPressStart: _startRecording,
                onLongPressMoveUpdate: _moveRecording,
                onLongPressEnd: (_) => _finishRecording(),
                onLongPressCancel: () {
                  if (_recording) {
                    _finishRecording(forceCancel: true);
                  }
                },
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
            ),
          ),
          Semantics(
            button: true,
            label: 'ارسال عکس',
            child: SizedBox(
              width: 38,
              height: 44,
              child: IconButton(
                tooltip: 'ارسال عکس',
                onPressed: _sendPhoto,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints.tightFor(
                  width: 38,
                  height: 44,
                ),
                icon: const Icon(
                  Icons.image_outlined,
                  color: Ui.ruby,
                  size: 25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditPreview() {
    final editing = _currentEditing;
    return AnimatedSize(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      alignment: Alignment.bottomCenter,
      child: editing == null
          ? const SizedBox(width: double.infinity, height: 0)
          : Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Container(
                padding: const EdgeInsets.fromLTRB(5, 8, 12, 8),
                decoration: Ui.panel(mini: true),
                child: Row(
                  children: [
                    const Icon(
                      Icons.edit_outlined,
                      color: Ui.ruby,
                      size: 23,
                    ),
                    const SizedBox(width: 9),
                    Container(
                      width: 3,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Ui.ruby,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'ویرایش پیام',
                            style: Ui.label.copyWith(color: Ui.primary),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            editing.text,
                            style: Ui.note.copyWith(color: Ui.ink),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _cancelEditing,
                      tooltip: 'لغو ویرایش',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 21,
                        color: Ui.muted,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 38,
                        minHeight: 38,
                      ),
                      padding: const EdgeInsets.all(7),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildComposer() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildEditPreview(),
          _buildReplyPreview(),
          _buildComposerBar(),
        ],
      ),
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
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Positioned.fill(
                child: IgnorePointer(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _ChatBackgroundPainter(),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  _buildHeader(),
                  _buildTabs(),
                  const SizedBox(height: 4),
                  Expanded(
                    child: _buildChatArea(),
                  ),
                  _buildTypingIndicator(),
                  _buildComposer(),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DorhamiMark extends StatelessWidget {
  const _DorhamiMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      height: 36,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            bottom: 0,
            child: Icon(
              Icons.groups_rounded,
              color: Ui.ruby,
              size: 33,
            ),
          ),
          Positioned(
            top: 0,
            child: Icon(
              Icons.favorite_rounded,
              color: Ui.primary,
              size: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _RoomTab extends StatelessWidget {
  const _RoomTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        decoration: BoxDecoration(
          gradient: selected ? Ui.accent : null,
          color: selected ? null : Colors.transparent,
          borderRadius: BorderRadius.circular(19),
          boxShadow: selected
              ? const [
                  BoxShadow(
                    color: Color(0x29D94876),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ]
              : const [],
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: BorderRadius.circular(19),
          child: InkWell(
            borderRadius: BorderRadius.circular(19),
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 43),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 9,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      icon,
                      color: selected ? Ui.white : Ui.ruby,
                      size: 20,
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        label,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Ui.action.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: selected ? Ui.white : Ui.ink,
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
    );
  }
}

class _MessageRow extends StatefulWidget {
  const _MessageRow({
    super.key,
    required this.message,
    required this.playback,
    required this.isActiveVoice,
    required this.isPlaying,
    required this.onReply,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onUserTap,
    required this.onPhotoTap,
    required this.onVoiceTap,
  });

  final _ChatMessage message;
  final AnimationController playback;
  final bool isActiveVoice;
  final bool isPlaying;
  final VoidCallback onReply;
  final VoidCallback onDoubleTap;
  final ValueChanged<Rect> onLongPress;
  final VoidCallback onUserTap;
  final VoidCallback onPhotoTap;
  final VoidCallback onVoiceTap;

  @override
  State<_MessageRow> createState() => _MessageRowState();
}

class _MessageRowState extends State<_MessageRow>
    with TickerProviderStateMixin {
  final GlobalKey _bubbleKey = GlobalKey();

  late final AnimationController _returnAnimation;
  late final AnimationController _heartAnimation;
  late final AnimationController _singleTapTimer;

  final Stopwatch _tapWatch = Stopwatch();

  Offset? _previousTapPosition;

  double _dragOffset = 0;
  double _returnFrom = 0;

  static const double _replyThreshold = 48;
  static const double _maximumDrag = 86;
  static const int _doubleTapMilliseconds = 290;

  @override
  void initState() {
    super.initState();

    _returnAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 210),
    )..addListener(() {
        if (!mounted) return;

        final value = Curves.easeOutCubic.transform(
          _returnAnimation.value,
        );

        setState(() {
          _dragOffset = _returnFrom * (1 - value);
        });
      });

    _heartAnimation = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _singleTapTimer = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: _doubleTapMilliseconds),
      animationBehavior: AnimationBehavior.preserve,
    )..addStatusListener((status) {
        if (!mounted || status != AnimationStatus.completed) return;

        final hadTap = _previousTapPosition != null;

        _previousTapPosition = null;

        _tapWatch
          ..stop()
          ..reset();

        if (hadTap && widget.message.kind == _MessageKind.photo) {
          widget.onPhotoTap();
        }
      });
  }

  @override
  void dispose() {
    _tapWatch.stop();
    _returnAnimation.dispose();
    _heartAnimation.dispose();
    _singleTapTimer.dispose();

    super.dispose();
  }

  void _forgetTap() {
    _previousTapPosition = null;

    _tapWatch
      ..stop()
      ..reset();

    _singleTapTimer.stop();
  }

  void _onTapUp(TapUpDetails details) {
    final previous = _previousTapPosition;
    final current = details.globalPosition;

    // Receive completed taps directly instead of waiting for the default
    // double-tap recognizer. Very quick consecutive taps are accepted.
    final isDoubleTap = previous != null &&
        _tapWatch.isRunning &&
        _tapWatch.elapsedMilliseconds <= _doubleTapMilliseconds &&
        (previous - current).distance <= 52;

    if (isDoubleTap) {
      _forgetTap();

      final liking = widget.message.reaction != '❤️';

      widget.onDoubleTap();

      if (liking) {
        _heartAnimation.forward(from: 0);
      } else {
        _heartAnimation.reset();
      }

      return;
    }

    _previousTapPosition = current;

    _tapWatch
      ..reset()
      ..start();

    _singleTapTimer.forward(from: 0);
  }

  void _onDragStart(DragStartDetails details) {
    _forgetTap();
    _returnAnimation.stop();
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final delta = details.primaryDelta ?? 0;

    setState(() {
      _dragOffset = (_dragOffset + delta)
          .clamp(-_maximumDrag, _maximumDrag)
          .toDouble();
    });
  }

  void _onDragEnd(DragEndDetails details) {
    final shouldReply = _dragOffset.abs() >= _replyThreshold;

    _returnBubble();

    if (shouldReply) {
      widget.onReply();
    }
  }

  void _returnBubble() {
    _returnFrom = _dragOffset;
    _returnAnimation.forward(from: 0);
  }

  void _openMenu() {
    _forgetTap();

    final renderObject = _bubbleKey.currentContext?.findRenderObject();

    if (renderObject is! RenderBox || !renderObject.hasSize) return;

    final position = renderObject.localToGlobal(Offset.zero);

    widget.onLongPress(position & renderObject.size);
  }

  Widget _buildName() {
    final sender = widget.message.sender;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: widget.onUserTap,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 1),
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: sender.name,
                style: Ui.label.copyWith(
                  color: Ui.wine,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
              TextSpan(
                text: '  •  ',
                style: Ui.note.copyWith(
                  fontSize: 10,
                  color: Ui.rose,
                ),
              ),
              TextSpan(
                text: sender.city,
                style: Ui.note.copyWith(
                  fontSize: 10,
                  color: Ui.muted,
                ),
              ),
            ],
          ),
          textDirection: TextDirection.rtl,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  Widget _buildQuote(_QuotedMessage quote) {
    final mine = widget.message.isMine;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 9,
          vertical: 7,
        ),
        decoration: BoxDecoration(
          color: mine ? const Color(0x29FFFFFF) : Ui.light,
          borderRadius: BorderRadius.circular(12),
          border: Border(
            right: BorderSide(
              color: mine ? const Color(0xCCFFFFFF) : Ui.ruby,
              width: 3,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              quote.sender.name,
              style: Ui.label.copyWith(
                color: mine ? Ui.white : Ui.primary,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              quote.preview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Ui.note.copyWith(
                fontSize: 11.5,
                color: mine ? const Color(0xE6FFFFFF) : Ui.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoto() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(15),
      child: SizedBox(
        width: 150,
        height: 100,
        child: Image.asset(
          widget.message.photoAsset ?? _flowerAsset,
          fit: BoxFit.cover,
          filterQuality: FilterQuality.medium,
          errorBuilder: (context, error, stackTrace) {
            return ColoredBox(
              color: Ui.light,
              child: Center(
                child: Icon(
                  Icons.image_outlined,
                  color: Ui.ruby,
                  size: 42,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent() {
    final message = widget.message;

    switch (message.kind) {
      case _MessageKind.text:
        return Text(
          message.text,
          textDirection: TextDirection.rtl,
          textAlign: TextAlign.right,
          style: Ui.body.copyWith(
            color: message.isMine ? Ui.white : Ui.ink,
            height: 1.35,
            fontSize: 13,
          ),
        );

      case _MessageKind.photo:
        return _buildPhoto();

      case _MessageKind.voice:
        return _VoiceBubbleContent(
          duration: message.voiceSeconds,
          mine: message.isMine,
          playback: widget.playback,
          active: widget.isActiveVoice,
          playing: widget.isPlaying,
          onTap: widget.onVoiceTap,
        );
    }
  }

  Widget _buildTime() {
    final message = widget.message;
    final mine = message.isMine;

    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.ltr,
        children: [
          if (message.edited) ...[
            Text(
              'ویرایش شد',
              style: Ui.note.copyWith(
                fontSize: 10,
                height: 1.3,
                color: mine ? const Color(0xE6FFFFFF) : Ui.muted,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            message.time,
            textDirection: TextDirection.ltr,
            style: Ui.note.copyWith(
              fontSize: 10,
              height: 1.3,
              color: mine ? const Color(0xE6FFFFFF) : Ui.muted,
            ),
          ),
          if (mine) ...[
            const SizedBox(width: 4),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                message.viewed
                    ? Icons.done_all_rounded
                    : Icons.done_rounded,
                key: ValueKey<bool>(message.viewed),
                color: Ui.white,
                size: 16,
                textDirection: TextDirection.ltr,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBubble(double maxWidth) {
    final message = widget.message;
    final mine = message.isMine;

    final radius = BorderRadius.only(
      topLeft: Radius.circular(mine ? 22 : 6),
      topRight: Radius.circular(mine ? 6 : 22),
      bottomLeft: const Radius.circular(22),
      bottomRight: const Radius.circular(22),
    );

    return Container(
      key: _bubbleKey,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
        minWidth: 72,
      ),
      padding: EdgeInsets.fromLTRB(
        10,
        mine ? 4 : 5,
        10,
        3,
      ),
      decoration: BoxDecoration(
        color: mine ? null : Ui.white,
        gradient: mine ? Ui.accent : null,
        borderRadius: radius,
        border: mine ? null : Border.all(color: Ui.stroke),
        boxShadow: [
          BoxShadow(
            color: mine
                ? const Color(0x20D94876)
                : const Color(0x0EB93760),
            blurRadius: 13,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Color(0x06B93760),
            blurRadius: 4,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!mine) _buildName(),
          if (message.quote != null) _buildQuote(message.quote!),
          _buildContent(),
          _buildTime(),
        ],
      ),
    );
  }

  Widget _buildHeartPop() {
    return Positioned.fill(
      child: IgnorePointer(
        child: AnimatedBuilder(
          animation: _heartAnimation,
          builder: (context, child) {
            final value = _heartAnimation.value;

            if (value <= 0 || value >= 1) {
              return const SizedBox.shrink();
            }

            final scale = value < 0.42
                ? Curves.easeOutBack.transform(value / 0.42)
                : 1.0 - ((value - 0.42) / 0.58) * 0.25;

            final opacity = value < 0.55
                ? 1.0
                : (1.0 - (value - 0.55) / 0.45)
                    .clamp(0.0, 1.0)
                    .toDouble();

            return Center(
              child: Transform.translate(
                offset: Offset(0, -10 * value),
                child: Opacity(
                  opacity: opacity,
                  child: Transform.scale(
                    scale: scale,
                    child: child,
                  ),
                ),
              ),
            );
          },
          child: const Text(
            '❤️',
            style: TextStyle(
              fontSize: 43,
              height: 1.1,
              shadows: [
                Shadow(
                  color: Color(0x33B93760),
                  blurRadius: 9,
                  offset: Offset(0, 3),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReactionBadge() {
    final reaction = widget.message.reaction;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 220),
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      transitionBuilder: (child, animation) {
        return ScaleTransition(
          scale: animation,
          child: child,
        );
      },
      child: reaction == null
          ? const SizedBox.shrink(
              key: ValueKey<String>('no-reaction'),
            )
          : Padding(
              key: ValueKey<String>(reaction),
              padding: const EdgeInsets.only(
                top: 3,
                left: 7,
                right: 7,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: Ui.white,
                  border: Border.all(color: Ui.stroke),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12B93760),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  reaction,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.25,
                  ),
                ),
              ),
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final mine = widget.message.isMine;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final maxBubbleWidth = mine
              ? width * 0.83
              : (width - 40) * 0.92;

          final dragProgress = (_dragOffset.abs() / _replyThreshold)
              .clamp(0.0, 1.0)
              .toDouble();

          return Stack(
            clipBehavior: Clip.none,
            alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
            children: [
              if (_dragOffset.abs() > 1)
                Positioned(
                  left: _dragOffset > 0 ? 5 : null,
                  right: _dragOffset < 0 ? 5 : null,
                  child: Opacity(
                    opacity: dragProgress,
                    child: Transform.scale(
                      scale: 0.65 + dragProgress * 0.35,
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Ui.light,
                          border: Border.all(color: Ui.soft),
                        ),
                        child: Icon(
                          Icons.reply_rounded,
                          color: Ui.primary,
                          size: 20,
                          textDirection: TextDirection.ltr,
                        ),
                      ),
                    ),
                  ),
                ),
              Transform.translate(
                offset: Offset(_dragOffset, 0),
                child: Row(
                  textDirection: TextDirection.ltr,
                  mainAxisAlignment: mine
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!mine) ...[
                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: widget.onUserTap,
                        child: _UserAvatar(
                          user: widget.message.sender,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
                    Flexible(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTapUp: _onTapUp,
                        onLongPress: _openMenu,
                        onHorizontalDragStart: _onDragStart,
                        onHorizontalDragUpdate: _onDragUpdate,
                        onHorizontalDragEnd: _onDragEnd,
                        onHorizontalDragCancel: _returnBubble,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          textDirection: TextDirection.ltr,
                          crossAxisAlignment: mine
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                _buildBubble(maxBubbleWidth),
                                _buildHeartPop(),
                              ],
                            ),
                            _buildReactionBadge(),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _UserAvatar extends StatelessWidget {
  const _UserAvatar({
    required this.user,
    required this.size,
  });

  final _ChatUser user;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: user.avatarColor,
        border: Border.all(
          color: Ui.white,
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x15B93760),
            blurRadius: 8,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Icon(
        Icons.person_outline_rounded,
        color: user.iconColor,
        size: size * 0.60,
      ),
    );
  }
}

class _VoiceBubbleContent extends StatelessWidget {
  const _VoiceBubbleContent({
    required this.duration,
    required this.mine,
    required this.playback,
    required this.active,
    required this.playing,
    required this.onTap,
  });

  final int duration;
  final bool mine;
  final AnimationController playback;
  final bool active;
  final bool playing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 200,
      child: Row(
        textDirection: TextDirection.ltr,
        children: [
          Semantics(
            button: true,
            label: playing ? 'توقف پخش' : 'پخش پیام صوتی',
            child: Material(
              color: mine ? const Color(0x35FFFFFF) : Ui.light,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onTap,
                child: SizedBox(
                  width: 38,
                  height: 38,
                  child: Icon(
                    playing
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    color: mine ? Ui.white : Ui.primary,
                    size: 27,
                    textDirection: TextDirection.ltr,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: AnimatedBuilder(
              animation: playback,
              builder: (context, child) {
                final progress = active ? playback.value : 0.0;
                final elapsed = (duration * progress).floor();

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  textDirection: TextDirection.ltr,
                  children: [
                    SizedBox(
                      height: 27,
                      width: double.infinity,
                      child: CustomPaint(
                        painter: _WaveformPainter(
                          progress: progress,
                          mine: mine,
                        ),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _durationText(
                        active && progress > 0 ? elapsed : duration,
                      ),
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Ui.note.copyWith(
                        color: mine
                            ? const Color(0xF0FFFFFF)
                            : Ui.muted,
                        fontSize: 10.5,
                        height: 1.25,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({
    required this.progress,
    required this.mine,
  });

  final double progress;
  final bool mine;

  static const List<double> _bars = <double>[
    0.22,
    0.34,
    0.48,
    0.30,
    0.64,
    0.87,
    0.54,
    0.39,
    0.72,
    0.98,
    0.68,
    0.34,
    0.22,
    0.54,
    0.81,
    0.64,
    0.92,
    0.47,
    0.31,
    0.43,
    0.76,
    0.52,
    0.36,
    0.63,
    0.38,
    0.28,
    0.49,
    0.76,
    0.53,
    0.31,
    0.21,
    0.33,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final count = (size.width / 4.2).floor().clamp(5, _bars.length).toInt();
    final spacing = size.width / count;

    final paint = Paint()
      ..strokeWidth = (spacing * 0.52).clamp(1.2, 2.8).toDouble()
      ..strokeCap = StrokeCap.round;

    for (int index = 0; index < count; index++) {
      final x = spacing * (index + 0.5);
      final sourceIndex = (index * _bars.length / count).floor();
      final height = _bars[sourceIndex] * size.height * 0.9;
      final played = (index + 0.5) / count <= progress;

      paint.color = mine
          ? played
              ? const Color(0xFFFFFFFF)
              : const Color(0x85FFFFFF)
          : played
              ? Ui.primary
              : Ui.rose;

      canvas.drawLine(
        Offset(x, (size.height - height) / 2),
        Offset(x, (size.height + height) / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return progress != oldDelegate.progress || mine != oldDelegate.mine;
  }
}

class _RecordingPill extends StatelessWidget {
  const _RecordingPill({
    required this.animation,
    required this.watch,
    required this.cancelling,
  });

  final AnimationController animation;
  final Stopwatch watch;
  final bool cancelling;

  @override
  Widget build(BuildContext context) {
    const recordingRed = Color(0xFFD83D59);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: BoxDecoration(
        color: cancelling ? const Color(0xFFFFEFF2) : Ui.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: cancelling ? Ui.rose : Ui.stroke,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x20B93760),
            blurRadius: 18,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              final pulse =
                  1 - (animation.value * 2 - 1).abs();

              return Transform.scale(
                scale: 0.8 + pulse * 0.25,
                child: Opacity(
                  opacity: 0.55 + pulse * 0.45,
                  child: child,
                ),
              );
            },
            child: Container(
              width: 11,
              height: 11,
              decoration: const BoxDecoration(
                color: recordingRed,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x42D83D59),
                    blurRadius: 7,
                    spreadRadius: 2,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 9),
          AnimatedBuilder(
            animation: animation,
            builder: (context, child) {
              return Text(
                _durationText(watch.elapsed.inSeconds),
                textDirection: TextDirection.ltr,
                style: Ui.label.copyWith(
                  fontSize: 12,
                  color: recordingRed,
                ),
              );
            },
          ),
          const SizedBox(width: 11),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 130),
              child: Text(
                cancelling
                    ? 'رها کن تا لغو شود'
                    : 'در حال ضبط… رها کن تا ارسال شود، بکش تا لغو شود',
                key: ValueKey<bool>(cancelling),
                textAlign: TextAlign.right,
                style: Ui.note.copyWith(
                  color: cancelling ? recordingRed : Ui.ink,
                  fontSize: 11.5,
                  fontWeight:
                      cancelling ? FontWeight.w700 : FontWeight.w500,
                  height: 1.65,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TypingDots extends StatelessWidget {
  const _TypingDots({
    required this.animation,
  });

  final AnimationController animation;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          children: List<Widget>.generate(3, (index) {
            final phase = (animation.value * 5.5 + index * 0.22) % 1;
            final pulse = 1 - (phase * 2 - 1).abs();

            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Transform.translate(
                offset: Offset(0, -2.5 * pulse),
                child: Opacity(
                  opacity: 0.4 + pulse * 0.6,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Ui.ruby,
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

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 11,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: color ?? Ui.ruby,
                size: 22,
                textDirection: TextDirection.ltr,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: Ui.body.copyWith(
                    color: color ?? Ui.ink,
                    fontWeight: FontWeight.w600,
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

class _MessageMenuPosition extends SingleChildLayoutDelegate {
  const _MessageMenuPosition({
    required this.anchor,
    required this.padding,
    required this.isMine,
  });

  final Rect anchor;
  final EdgeInsets padding;
  final bool isMine;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) {
    final availableWidth =
        (constraints.maxWidth - padding.horizontal).clamp(0.0, 310.0).toDouble();

    final availableHeight = (constraints.maxHeight - padding.vertical)
        .clamp(0.0, constraints.maxHeight)
        .toDouble();

    return BoxConstraints(
      minWidth: availableWidth,
      maxWidth: availableWidth,
      maxHeight: availableHeight,
    );
  }

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final naturalX = isMine
        ? anchor.right - childSize.width
        : anchor.left;

    final minX = padding.left;
    final maxX = size.width - padding.right - childSize.width;

    final x = naturalX
        .clamp(minX, maxX < minX ? minX : maxX)
        .toDouble();

    final above = anchor.top - childSize.height - 8;
    final below = anchor.bottom + 8;

    final minY = padding.top;
    final maxY = size.height - padding.bottom - childSize.height;

    double y;

    if (above >= minY) {
      y = above;
    } else if (below <= maxY) {
      y = below;
    } else {
      y = anchor.center.dy - childSize.height / 2;
    }

    y = y.clamp(minY, maxY < minY ? minY : maxY).toDouble();

    return Offset(x, y);
  }

  @override
  bool shouldRelayout(covariant _MessageMenuPosition oldDelegate) {
    return anchor != oldDelegate.anchor ||
        padding != oldDelegate.padding ||
        isMine != oldDelegate.isMine;
  }
}

class _EmptyChat extends StatelessWidget {
  const _EmptyChat();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
          horizontal: 28,
          vertical: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Ui.light,
                border: Border.all(color: Ui.soft),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x12D94876),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Icon(
                Icons.chat_bubble_outline_rounded,
                color: Ui.ruby,
                size: 38,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'هنوز پیامی نیست',
              textAlign: TextAlign.center,
              style: Ui.heading,
            ),
            const SizedBox(height: 7),
            Text(
              'اولین پیام رو بنویس و گفت‌وگو رو شروع کن.',
              textAlign: TextAlign.center,
              style: Ui.note.copyWith(height: 1.8),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatBackgroundPainter extends CustomPainter {
  const _ChatBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;

    if (width <= 0 || height <= 0) return;

    final linePaint = Paint()
      ..color = const Color(0x29E6A5BA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.35
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final dotPaint = Paint()
      ..color = const Color(0x24E9AABC)
      ..style = PaintingStyle.fill;

    void heart(double x, double y, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale, scale);

      final path = Path()
        ..moveTo(0, 7)
        ..cubicTo(-2, 5, -8, 1, -8, -3)
        ..cubicTo(-8, -8, -2, -9, 0, -5)
        ..cubicTo(2, -9, 8, -8, 8, -3)
        ..cubicTo(8, 1, 2, 5, 0, 7)
        ..close();

      canvas.drawPath(path, linePaint);
      canvas.restore();
    }

    void location(double x, double y, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale, scale);

      final path = Path()
        ..moveTo(0, 10)
        ..cubicTo(-2, 7, -7, 1, -7, -3)
        ..cubicTo(-7, -12, 7, -12, 7, -3)
        ..cubicTo(7, 1, 2, 7, 0, 10)
        ..close();

      canvas.drawPath(path, linePaint);
      canvas.drawCircle(const Offset(0, -3), 2.4, linePaint);

      canvas.restore();
    }

    void cup(double x, double y, double scale) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale, scale);

      final path = Path()
        ..moveTo(-9, -5)
        ..lineTo(7, -5)
        ..quadraticBezierTo(7, 5, 0, 6)
        ..quadraticBezierTo(-8, 6, -9, -5)
        ..moveTo(7, -3)
        ..cubicTo(14, -5, 14, 3, 6, 3)
        ..moveTo(-11, 8)
        ..quadraticBezierTo(0, 11, 11, 8);

      canvas.drawPath(path, linePaint);
      canvas.restore();
    }

    void sparkle(double x, double y, double radius) {
      final path = Path()
        ..moveTo(x, y - radius)
        ..quadraticBezierTo(x, y, x + radius, y)
        ..quadraticBezierTo(x, y, x, y + radius)
        ..quadraticBezierTo(x, y, x - radius, y)
        ..quadraticBezierTo(x, y, x, y - radius)
        ..close();

      canvas.drawPath(path, dotPaint);
    }

    void dots(
      double x,
      double y,
      int rows,
      int columns,
      double spacing,
    ) {
      for (int row = 0; row < rows; row++) {
        for (int column = 0; column < columns; column++) {
          final radius = (row + column) % 3 == 0 ? 1.1 : 0.75;

          canvas.drawCircle(
            Offset(
              x + column * spacing,
              y + row * spacing,
            ),
            radius,
            dotPaint,
          );
        }
      }
    }

    heart(width * 0.18, 39, 0.8);
    heart(width * 0.84, height * 0.22, 0.85);
    heart(width * 0.08, height * 0.47, 1.0);
    heart(width * 0.92, height * 0.66, 1.08);
    heart(width * 0.17, height * 0.83, 0.76);

    location(width * 0.91, height * 0.34, 1.0);
    location(width * 0.08, height * 0.72, 0.78);

    cup(width * 0.11, height * 0.33, 1.05);
    cup(width * 0.89, height * 0.81, 0.86);

    sparkle(width * 0.69, 30, 5);
    sparkle(width * 0.72, 24, 2.8);
    sparkle(width * 0.24, height * 0.58, 4.5);
    sparkle(width * 0.85, height * 0.53, 3.5);
    sparkle(width * 0.37, height * 0.90, 4);

    dots(3, 5, 5, 7, 6);
    dots(width - 34, height * 0.42, 7, 6, 6);
    dots(1, height * 0.61, 7, 6, 6);
    dots(width - 43, height * 0.87, 6, 7, 6);

    final smallCircles = <Offset>[
      Offset(width * 0.08, height * 0.19),
      Offset(width * 0.94, height * 0.27),
      Offset(width * 0.17, height * 0.38),
      Offset(width * 0.84, height * 0.45),
      Offset(width * 0.11, height * 0.54),
      Offset(width * 0.78, height * 0.72),
      Offset(width * 0.21, height * 0.78),
      Offset(width * 0.94, height * 0.92),
    ];

    for (int index = 0; index < smallCircles.length; index++) {
      canvas.drawCircle(
        smallCircles[index],
        index.isEven ? 2.5 : 1.8,
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChatBackgroundPainter oldDelegate) {
    return false;
  }
}
