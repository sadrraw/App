import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  static const _situations = [
    'شروع گفت‌وگو', 'جواب به پیام', 'آشتی بعد از دعوا', 'پیشنهاد قرار',
  ];
  static const _tones = ['دوستانه', 'جدی', 'بامزه'];
  static const _replies = [
    [
      'سلام، امروز یه آهنگ شنیدم که یاد تو افتادم. دوست داری برات بفرستم؟',
      'سلام، از آشنایی باهات خوشحال شدم. دوست دارم بیشتر از علایقت بدونم.',
      'یه سؤال مهم برای شروع آشنایی: چای با کیک یا قهوه با شکلات؟',
    ],
    [
      'خوشحال شدم برام نوشتی. دوست داری بیشتر ازش بگی؟',
      'ممنون که نظرت رو گفتی. می‌خوام کمی فکر کنم و بعد با دقت جواب بدم.',
      'پیامت رسید و لبخندم هم همین‌طور! بقیهٔ ماجرا چی شد؟',
    ],
    [
      'بابت لحنم متأسفم. هر وقت آماده بودی، دوست دارم حرفت رو بشنوم.',
      'اشتباه کردم که وسط حرفت پریدم. می‌خوام این بار کامل گوش بدم.',
      'فکر کنم گوش‌هام دیروز مرخصی بودن. ببخش که خوب گوش ندادم. دوباره حرف بزنیم؟',
    ],
    [
      'اگه پنجشنبه آزادی، دوست داری با هم یه قهوه بخوریم؟',
      'دوست دارم حضوری بیشتر صحبت کنیم. چه زمانی برات مناسبه؟',
      'یه کافه پیدا کردم که می‌گه بهترین کیک شهر رو داره. بریم داوری کنیم؟',
    ],
  ];
  final _text = TextEditingController();
  int _choice = 0;
  int _result = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _suggest() {
    FocusScope.of(context).unfocus();
    if (_text.text.trim().isEmpty) {
      notice(context, 'اول متن گفت‌وگو را بچسبان');
      return;
    }
    setState(() => _result = _choice);
    notice(context, 'سه پاسخ نمونه آماده شد');
  }

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      section: Section.chat,
      onHome: widget.onHome,
      children: [
        Panel(child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('گفت‌وگوی شما', style: Ui.heading),
            Ui.gap,
            TextField(
              controller: _text, minLines: 4, maxLines: 7, contextMenuBuilder: fieldMenu,
              style: Ui.body,
              decoration: const InputDecoration(hintText: 'متن گفت‌وگو را اینجا بچسبان'),
            ),
            Ui.space,
            Wrap(spacing: Ui.sm, runSpacing: Ui.xs, children: [
              for (var index = 0; index < _situations.length; index++)
                ChoiceChip(
                  label: Text(_situations[index]),
                  labelStyle: _choice == index ? Ui.action : Ui.label,
                  selected: _choice == index, selectedColor: Ui.pink,
                  showCheckmark: false,
                  onSelected: (selected) => setState(() => _choice = index),
                ),
            ]),
            Ui.space,
            Pill('پیشنهاد پاسخ بده', onTap: _suggest),
          ],
        )),
        Text('پاسخ‌های نمونه برای ${_situations[_result]}', style: Ui.title),
        for (var index = 0; index < _tones.length; index++)
          _Reply(tone: _tones[index], text: _replies[_result][index]),
      ],
    );
  }
}

class _Reply extends StatefulWidget {
  const _Reply({required this.tone, required this.text});
  final String tone, text;

  @override
  State<_Reply> createState() => _ReplyState();
}

class _ReplyState extends State<_Reply> {
  final _area = GlobalKey<SelectionAreaState>();

  void _copy() {
    final region = _area.currentState!.selectableRegion;
    region.selectAll();
    for (final item in region.contextMenuButtonItems) {
      final copy = item.onPressed;
      if (item.type == ContextMenuButtonType.copy && copy != null) {
        copy();
        region.clearSelection();
        notice(context, 'کپی شد');
        return;
      }
    }
    notice(context, 'متن را برای کپی انتخاب کن');
  }

  @override
  Widget build(BuildContext context) {
    return Panel(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [
          Expanded(child: Text(widget.tone, style: Ui.title)),
          TextButton.icon(
            onPressed: _copy,
            icon: const Icon(Icons.copy_rounded, size: 17),
            label: const Text('کپی', style: Ui.action),
          ),
        ]),
        SelectionArea(
          key: _area,
          contextMenuBuilder: (context, state) =>
              persianMenu(state.contextMenuAnchors, state.contextMenuButtonItems),
          child: Text(widget.text, style: Ui.body),
        ),
      ],
    ));
  }
}
