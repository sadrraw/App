import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';
import '../widgets/section_page.dart';

class PartnerChatPage extends StatefulWidget {
  const PartnerChatPage({super.key, required this.onHome});

  final VoidCallback onHome;

  @override
  State<PartnerChatPage> createState() => _PartnerChatPageState();
}

class _PartnerChatPageState extends State<PartnerChatPage> {
  final _messageController = TextEditingController();
  final _messageScrollController = ScrollController();

  final List<String> _messages = [];

  String _inviteCode = '';
  bool _connected = false;

  @override
  void initState() {
    super.initState();
    _inviteCode = _newInviteCode();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _messageScrollController.dispose();
    super.dispose();
  }

  String _newInviteCode() {
    final value = DateTime.now().microsecondsSinceEpoch % 1000000;
    return value.toString().padLeft(6, '0');
  }

  void _regenerateInviteCode() {
    setState(() => _inviteCode = _newInviteCode());
    _showInviteCodeDialog();
  }

  void _openInviteSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _InviteSheet(
          inviteCode: _inviteCode,
          onConnected: (code) {
            if (!mounted) return;
            setState(() => _connected = true);
            Navigator.of(sheetContext).pop();
            notice(context, 'پارتنر به‌صورت نمایشی متصل شد');
          },
        );
      },
    );
  }

  Future<void> _copyText(
    String text, {
    required String message,
  }) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    notice(context, message);
  }

  Future<void> _showInviteCodeDialog() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: Ui.small,
          ),
          title: const Text('کد دعوت جدید', style: Ui.heading),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'کد قبلی دیگر معتبر نیست.',
                style: Ui.body,
                textAlign: TextAlign.center,
              ),
              Ui.space,
              Directionality(
                textDirection: TextDirection.ltr,
                child: SelectableText(
                  _inviteCode,
                  style: Ui.heading.copyWith(
                    color: Ui.primary,
                    letterSpacing: 2,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await _copyText(
                  _inviteCode,
                  message: 'کد دعوت کپی شد',
                );
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
              },
              child: const Text('کپی کد', style: Ui.action),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('بستن', style: Ui.action),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deletePartner() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: const RoundedRectangleBorder(
            borderRadius: Ui.small,
          ),
          title: const Text('حذف پارتنر', style: Ui.heading),
          content: const Text(
            'با حذف پارتنر، اتصال نمایشی و پیام‌های همین دستگاه پاک می‌شود.',
            style: Ui.body,
            textAlign: TextAlign.right,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('انصراف', style: Ui.action),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text(
                'حذف پارتنر',
                style: TextStyle(
                  color: Ui.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _connected = false;
      _messages.clear();
      _inviteCode = _newInviteCode();
    });
    notice(context, 'پارتنر حذف شد و کد دعوت جدید ساخته شد');
  }

  void _sendMessage() {
    final message = _messageController.text.trim();
    if (message.isEmpty || !_connected) return;

    _messageController.clear();
    setState(() => _messages.add(message));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_messageScrollController.hasClients) return;
      _messageScrollController.animateTo(
        _messageScrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 260),
        curve: Curves.easeOut,
      );
    });
  }

  void _showHeaderMenu() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.all(Ui.sm),
            decoration: Ui.panel(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!_connected)
                  ListTile(
                    leading: const Icon(
                      Icons.person_add_alt_1_rounded,
                      color: Ui.primary,
                    ),
                    title: const Text(
                      'افزودن پارتنر',
                      style: Ui.title,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _openInviteSheet();
                    },
                  ),
                if (_connected)
                  ListTile(
                    leading: const Icon(
                      Icons.refresh_rounded,
                      color: Ui.primary,
                    ),
                    title: const Text(
                      'ساخت کد دعوت جدید',
                      style: Ui.title,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _regenerateInviteCode();
                    },
                  ),
                if (_connected)
                  ListTile(
                    leading: const Icon(
                      Icons.person_remove_outlined,
                      color: Ui.primary,
                    ),
                    title: const Text(
                      'حذف پارتنر',
                      style: Ui.title,
                    ),
                    onTap: () {
                      Navigator.of(sheetContext).pop();
                      _deletePartner();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _ChatHeader(
              connected: _connected,
              onMenu: _showHeaderMenu,
            ),
            Expanded(
              child: _connected
                  ? _ConnectedChat(
                      messages: _messages,
                      controller: _messageScrollController,
                    )
                  : _EmptyPartnerState(onAdd: _openInviteSheet),
            ),
            if (_connected)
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

class _ChatHeader extends StatelessWidget {
  const _ChatHeader({
    required this.connected,
    required this.onMenu,
  });

  final bool connected;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Ui.md, Ui.sm, Ui.sm, Ui.xs),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: Ui.panel(
              gradient: Ui.botTile,
              mini: true,
            ),
            child: const Icon(
              Icons.favorite_outline_rounded,
              color: Ui.wine,
              size: 25,
            ),
          ),
          Ui.across,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('چت با پارتنر', style: Ui.title),
                Text(
                  connected
                      ? 'متصل در نسخه نمایشی'
                      : 'هنوز پارتنری اضافه نشده',
                  style: Ui.note,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'گزینه‌های چت',
            onPressed: onMenu,
            icon: const Icon(
              Icons.more_vert_rounded,
              color: Ui.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPartnerState extends StatelessWidget {
  const _EmptyPartnerState({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: Ui.inset,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.forum_outlined,
              color: Ui.rose,
              size: 54,
            ),
            Ui.space,
            const Text(
              'برای شروع، پارتنرت را اضافه کن.',
              style: Ui.body,
              textAlign: TextAlign.center,
            ),
            Ui.space,
            Pill(
              'افزودن پارتنر',
              onTap: onAdd,
            ),
          ],
        ),
      ),
    );
  }
}

class _ConnectedChat extends StatelessWidget {
  const _ConnectedChat({
    required this.messages,
    required this.controller,
  });

  final List<String> messages;
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) {
      return const SizedBox.expand();
    }

    return ListView.builder(
      controller: controller,
      padding: const EdgeInsets.fromLTRB(
        Ui.md,
        Ui.sm,
        Ui.md,
        Ui.md,
      ),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return Align(
          alignment: AlignmentDirectional.centerEnd,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 320),
            margin: const EdgeInsets.only(bottom: Ui.sm),
            padding: const EdgeInsets.symmetric(
              horizontal: Ui.md,
              vertical: Ui.sm,
            ),
            decoration: const BoxDecoration(
              gradient: Ui.accent,
              borderRadius: BorderRadiusDirectional.only(
                topStart: Radius.circular(18),
                topEnd: Radius.circular(5),
                bottomStart: Radius.circular(18),
                bottomEnd: Radius.circular(18),
              ),
              boxShadow: Ui.glow,
            ),
            child: Text(
              messages[index],
              style: Ui.body.copyWith(color: Ui.white),
            ),
          ),
        );
      },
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

class _InviteSheet extends StatefulWidget {
  const _InviteSheet({
    required this.inviteCode,
    required this.onConnected,
  });

  final String inviteCode;
  final ValueChanged<String> onConnected;

  @override
  State<_InviteSheet> createState() => _InviteSheetState();
}

class _InviteSheetState extends State<_InviteSheet> {
  final _partnerCodeController = TextEditingController();

  @override
  void dispose() {
    _partnerCodeController.dispose();
    super.dispose();
  }

  Future<void> _copy(String value, String message) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    notice(context, message);
  }

  void _connect() {
    final code = _partnerCodeController.text.trim();

    if (code.isEmpty) {
      notice(context, 'کد دعوت پارتنرت را وارد کن');
      return;
    }

    widget.onConnected(code);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: Material(
          color: Ui.white,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(20),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              Ui.lg,
              Ui.lg,
              Ui.lg,
              Ui.xl,
            ),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: const ShapeDecoration(
                        color: Ui.soft,
                        shape: StadiumBorder(),
                      ),
                    ),
                  ),
                  Ui.space,
                  const Text(
                    'افزودن پارتنر',
                    style: Ui.heading,
                    textAlign: TextAlign.center,
                  ),
                  Ui.space,
                  const Text(
                    'کد دعوت من',
                    style: Ui.title,
                  ),
                  Ui.gap,
                  Panel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: Ui.md,
                      vertical: Ui.sm,
                    ),
                    gradient: Ui.tile,
                    child: Row(
                      children: [
                        Expanded(
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: SelectableText(
                              widget.inviteCode,
                              style: Ui.heading.copyWith(
                                color: Ui.primary,
                                letterSpacing: 2,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'کپی کد دعوت',
                          onPressed: () => _copy(
                            widget.inviteCode,
                            'کد دعوت کپی شد',
                          ),
                          icon: const Icon(
                            Icons.copy_rounded,
                            color: Ui.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Ui.gap,
                  OutlinedButton.icon(
                    onPressed: () => _copy(
                      'کد دعوت من برای اتصال نمایشی: ${widget.inviteCode}',
                      'متن دعوت نمایشی کپی شد',
                    ),
                    icon: const Icon(Icons.link_rounded),
                    label: const Text('کپی متن دعوت نمایشی'),
                  ),
                  Ui.space,
                  TextField(
                    controller: _partnerCodeController,
                    contextMenuBuilder: fieldMenu,
                    textDirection: TextDirection.ltr,
                    decoration: const InputDecoration(
                      labelText: 'کد دعوت پارتنر',
                      hintText: 'مثلاً ۱۲۳۴۵۶',
                    ),
                  ),
                  Ui.space,
                  const Text(
                    'در نسخه واقعی، هر دو نفر باید اتصال را تأیید کنند.',
                    style: Ui.note,
                    textAlign: TextAlign.center,
                  ),
                  Ui.space,
                  Pill(
                    'اتصال به پارتنر',
                    onTap: _connect,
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
