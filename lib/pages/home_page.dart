import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/heart_art.dart';
import '../widgets/section_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.onOpen});
  final ValueChanged<Section> onOpen;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  static const _tips = [
    ('۵ راه ساده برای تقویت رابطه شما', 'برای صمیمیت بیشتر، از شنیدن شروع کن.',
      'با دقت گوش بده، تشکر کن، وقت دونفره بگذار، احساساتت را بگو و به قولت عمل کن.'),
    ('یک سؤال برای آخر روز', 'از لحظه‌های خوب روزش بپرس.',
      'به‌جای «روزت چطور بود؟» بپرس «امروز چه چیزی لبخند به لبت آورد؟»'),
    ('دلخوری را چطور بگوییم؟', 'از احساس خودت حرف بزن.',
      'به‌جای سرزنش بگو «وقتی برنامه عوض شد، ناراحت شدم. می‌شه دفعهٔ بعد زودتر بهم بگی؟»'),
  ];
  static const _details = [
    'پیشنهاد هدیه', 'ایده برای قرار', 'کمک به گفت‌وگو', 'روزهای مهم', 'ترجیحات شما',
  ];
  final _saved = <int>{};
  int _tip = 0;
  bool _all = false;
  bool _more = false;

  void _chat() => widget.onOpen(Section.chat);

  @override
  Widget build(BuildContext context) {
    return ListView(
      primary: false,
      padding: EdgeInsets.zero,
      children: [
        _Intro(onChat: _chat),
        Padding(
          padding: Ui.sides,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Ui.gap,
              Panel(
                padding: Ui.compact,
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    Container(
                      padding: Ui.sides,
                      height: 46,
                      decoration: Ui.panel(gradient: Ui.tile, mini: true),
                      child: const Icon(Icons.favorite_border_rounded,
                          color: Ui.primary, size: 29),
                    ),
                    Ui.across,
                    const Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('همراه رابطه شما', style: Ui.title),
                        Text('برای شروع گفت‌وگو و پاسخ به پیام‌ها', style: Ui.note),
                      ],
                    )),
                    Ui.across,
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 108),
                      child: Pill('چت کن', onTap: _chat, arrow: true),
                    ),
                  ],
                ),
              ),
              Ui.space,
              Panel(
                padding: Ui.compact,
                child: Column(children: [
                  _Heading('دسترسی سریع', _all ? 'بستن' : 'مشاهده همه',
                      () => setState(() => _all = !_all)),
                  SectionRow(quick: true, onOpen: widget.onOpen),
                  if (_all)
                    for (final section in Section.values)
                      ListTile(
                        title: Text(section.label, style: Ui.title),
                        subtitle: Text(_details[section.index], style: Ui.note),
                        trailing: const Icon(Icons.chevron_left),
                        onTap: () => widget.onOpen(section),
                      ),
                ]),
              ),
              Ui.space,
              DecoratedBox(
                decoration: Ui.panel(gradient: Ui.banner),
                child: ClipRRect(
                  borderRadius: Ui.round,
                  child: Stack(children: [
                    const Positioned.fill(child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: .46,
                      child: CustomPaint(painter: HeartArt(couple: true)),
                    )),
                    Padding(
                      padding: Ui.inset,
                      child: Row(children: [
                        Expanded(flex: 3, child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('همسان خود را پیدا کن', style: Ui.heading),
                            const Text('ارتباطات معنادار را کشف کن یا نکات دوستیابی بگیر.',
                                style: Ui.body),
                            Ui.gap,
                            Pill('شروع', onTap: _chat, arrow: true),
                          ],
                        )),
                        const Spacer(flex: 2),
                      ]),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: Ui.xl),
              Padding(
                padding: Ui.sides,
                child: _Heading('نکات رابطه', _more ? 'نمایش کمتر' : 'مشاهده بیشتر',
                    () => setState(() => _more = !_more)),
              ),
              _tipCard(),
              Ui.space,
            ],
          ),
        ),
      ],
    );
  }

  Widget _tipCard() {
    final tip = _tips[_tip];
    final saved = _saved.contains(_tip);
    return Panel(
      padding: Ui.sides,
      child: Column(children: [
        Ui.gap,
        Row(children: [
          Container(
            width: 82, height: 62,
            decoration: Ui.panel(gradient: Ui.tile, mini: true),
            child: const CustomPaint(painter: HeartArt()),
          ),
          Ui.across,
          Expanded(child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(tip.$1, style: Ui.title), Text(tip.$2, style: Ui.note)],
          )),
          IconButton(
            tooltip: saved ? 'حذف نشان' : 'نشان کردن',
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border, color: Ui.primary),
            onPressed: () => setState(() {
              if (!_saved.add(_tip)) _saved.remove(_tip);
            }),
          ),
        ]),
        if (_more) Padding(padding: Ui.compact, child: Text(tip.$3, style: Ui.body)),
        _Dots(_tip, (index) => setState(() => _tip = index)),
      ]),
    );
  }
}

class _Intro extends StatefulWidget {
  const _Intro({required this.onChat});
  final VoidCallback onChat;

  @override
  State<_Intro> createState() => _IntroState();
}

class _IntroState extends State<_Intro> {
  static const _lines = [
    'دستیار رابطه شما، برای شما شادتر',
    'همراه مردان برای شروع گفت‌وگو و ارتباط بهتر',
    'پاسخی پیدا کن که شبیه خودت باشد.',
  ];
  int _slide = 0;
  bool _unread = true;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: Ui.heroGradient, borderRadius: Ui.heroRadius),
      child: SafeArea(
        bottom: false,
        child: Stack(children: [
          const Positioned.fill(child: FractionallySizedBox(
            widthFactor: .54, heightFactor: .84,
            alignment: Alignment.centerRight,
            child: CustomPaint(painter: HeartArt()),
          )),
          Column(children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: Ui.sides,
                child: IconButton.filled(
                  tooltip: 'اعلان‌ها',
                  style: IconButton.styleFrom(backgroundColor: Ui.white, foregroundColor: Ui.ink),
                  onPressed: () {
                    setState(() => _unread = false);
                    notice(context, 'به «بهتر با هم» خوش آمدی');
                  },
                  icon: Badge(
                    isLabelVisible: _unread, backgroundColor: Ui.ruby,
                    child: const Icon(Icons.notifications_none_rounded),
                  ),
                ),
              ),
            ),
            Padding(
              padding: Ui.inset,
              child: Row(textDirection: TextDirection.ltr, children: [
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const FittedBox(fit: BoxFit.scaleDown, child: Row(children: [
                      Icon(Icons.favorite, color: Ui.primary, size: 21),
                      Ui.across,
                      Text('بهتر با هم', style: Ui.hero),
                    ])),
                    Ui.gap,
                    Text(_lines[_slide], style: Ui.body, textAlign: TextAlign.left),
                    const SizedBox(height: Ui.xl),
                    Pill('شروع کنید', onTap: widget.onChat, arrow: true),
                  ],
                )),
                const Spacer(),
              ]),
            ),
            _Dots(_slide, (index) => setState(() => _slide = index), light: true),
          ]),
        ]),
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title, this.link, this.onTap);
  final String title, link;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Expanded(child: Text(title, style: Ui.heading)),
      Flexible(child: TextButton.icon(
        onPressed: onTap,
        icon: const Icon(Icons.west_rounded, size: 16),
        label: Text(link, style: Ui.action),
      )),
    ]);
  }
}

class _Dots extends StatelessWidget {
  const _Dots(this.index, this.onTap, {this.light = false});
  final int index;
  final ValueChanged<int> onTap;
  final bool light;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.ltr,
      children: [
        for (var dot = 0; dot < 3; dot++)
          Semantics(
            button: true, selected: dot == index, label: 'صفحهٔ ${'۱۲۳'[dot]}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(dot),
              child: SizedBox.square(
                dimension: Ui.xl,
                child: Center(child: Container(
                  width: Ui.sm, height: Ui.sm,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: dot == index ? Ui.primary : (light ? Ui.white : Ui.soft),
                  ),
                )),
              ),
            ),
          ),
      ],
    );
  }
}
