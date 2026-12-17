import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/section_page.dart';

typedef _Occasion = ({String person, String kind, DateTime date});

DateTime _today() {
  final now = DateTime.now();
  return DateTime.utc(now.year, now.month, now.day);
}

String _persian(int number) => number.toString().replaceAllMapped(
  RegExp('[0-9]'), (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match[0]!)],
);

DateTime? _parseDate(String input) {
  const digits = '۰۱۲۳۴۵۶۷۸۹٠١٢٣٤٥٦٧٨٩';
  final normalized = input.trim().replaceAllMapped(
    RegExp('[۰-۹٠-٩]'), (match) => '${digits.indexOf(match[0]!) % 10}',
  );
  final parts = RegExp(r'^(\d{4})[/-](\d{1,2})[/-](\d{1,2})$').firstMatch(normalized);
  if (parts == null) return null;
  final year = int.parse(parts[1]!);
  final month = int.parse(parts[2]!);
  final day = int.parse(parts[3]!);
  if (year < 1400 || year > 1499 || month < 1 || month > 12) return null;
  bool leap(int value) => const {1, 5, 9, 13, 17, 22, 26, 30}.contains(value % 33);
  final limit = month <= 6 ? 31 : (month == 12 && !leap(year) ? 29 : 30);
  if (day < 1 || day > limit) return null;
  var offset = day - 1 + (month <= 6 ? (month - 1) * 31 : 186 + (month - 7) * 30);
  for (var current = 1400; current < year; current++) {
    offset += leap(current) ? 366 : 365;
  }
  return DateTime.utc(2021, 3, 21).add(Duration(days: offset));
}

class OccasionsPage extends StatefulWidget {
  const OccasionsPage({super.key, required this.onHome});
  final VoidCallback onHome;

  @override
  State<OccasionsPage> createState() => _OccasionsPageState();
}

class _OccasionsPageState extends State<OccasionsPage> {
  final _events = <_Occasion>[
    (person: 'سارا', kind: 'تولد', date: _today().add(const Duration(days: 3))),
    (person: 'نازنین', kind: 'سالگرد آشنایی', date: _today().add(const Duration(days: 12))),
    (person: 'مریم', kind: 'جشن فارغ‌التحصیلی', date: _today().add(const Duration(days: 26))),
  ];
  final _person = TextEditingController();
  final _kind = TextEditingController();
  final _date = TextEditingController();
  bool _editing = false;

  @override
  void dispose() {
    _person.dispose();
    _kind.dispose();
    _date.dispose();
    super.dispose();
  }

  void _save() {
    final person = _person.text.trim();
    final kind = _kind.text.trim();
    final date = _parseDate(_date.text);
    if (person.isEmpty || kind.isEmpty) {
      notice(context, 'نام شخص و نوع مناسبت را بنویس');
      return;
    }
    if (date == null || date.isBefore(_today())) {
      notice(context, 'یک تاریخ شمسی معتبر برای امروز یا بعد از آن بنویس');
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() {
      _events.add((person: person, kind: kind, date: date));
      _events.sort((first, second) => first.date.compareTo(second.date));
      _editing = false;
    });
    _person.clear();
    _kind.clear();
    _date.clear();
    notice(context, 'مناسبت اضافه شد');
  }

  Widget _form() {
    return Panel(child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text('مناسبت تازه', style: Ui.title),
        Ui.space,
        TextField(controller: _person, textInputAction: TextInputAction.next,
            contextMenuBuilder: fieldMenu,
            decoration: const InputDecoration(labelText: 'نام شخص')),
        Ui.space,
        TextField(controller: _kind, textInputAction: TextInputAction.next,
            contextMenuBuilder: fieldMenu,
            decoration: const InputDecoration(labelText: 'نوع مناسبت')),
        Ui.space,
        TextField(controller: _date, onSubmitted: (value) => _save(),
            contextMenuBuilder: fieldMenu,
            decoration: const InputDecoration(
              labelText: 'تاریخ شمسی', hintText: 'مثلاً ۱۴۰۶/۰۲/۲۱',
            )),
        Ui.space,
        Pill('ثبت مناسبت', onTap: _save),
        TextButton(onPressed: () => setState(() => _editing = false),
            child: const Text('انصراف', style: Ui.action)),
      ],
    ));
  }

  Widget _event(_Occasion event) {
    final days = event.date.difference(_today()).inDays;
    return Panel(child: Row(children: [
      const Icon(Icons.event_outlined, color: Ui.primary, size: 30),
      Ui.across,
      Expanded(child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(event.person, style: Ui.title), Text(event.kind, style: Ui.note)],
      )),
      Ui.across,
      Flexible(child: Text(
        days == 0 ? 'امروز' : days < 0 ? 'گذشته' : '${_persian(days)} روز مانده',
        style: Ui.action,
      )),
    ]));
  }

  @override
  Widget build(BuildContext context) {
    return SectionPage(
      section: Section.occasions,
      onHome: widget.onHome,
      children: [
        if (_editing) _form()
        else Pill('افزودن مناسبت', onTap: () => setState(() => _editing = true)),
        for (final event in _events) _event(event),
      ],
    );
  }
}
