import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme.dart';

// Shared pet («پت مشترک»). Local demo state only; PetState.toMap/fromMap is
// the shape the backend will persist later. Permanent death after 3-4
// uncared days connects with the backend (no demo death).

String fa(Object v) => '$v'.replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
    );

enum EarKind { floppy, pointy, folded, round }

class Breed {
  const Breed(this.name, this.cat, this.locked, this.fur, this.fur2,
      this.cream, this.ear, this.eye,
      {this.fluff = .5, this.muzzle = .5, this.size = 1, this.pattern = 0,
      this.photoPath});
  final String name;
  final bool cat, locked;
  final Color fur, fur2, cream, eye;
  final EarKind ear;
  final double fluff, muzzle, size;
  final int pattern; // 0 plain, 1 patches, 2 stripes, 3 points, 4 mask
  final String? photoPath; // real breed photos connect here later
}

const _breeds = <Breed>[
  // Dogs, mixed order, premium interspersed.
  Breed('گلدن رتریور', false, false, Color(0xFFE3B26B), Color(0xFFC98F45),
      Color(0xFFF7E3BC), EarKind.floppy, Color(0xFF4A2E1B),
      fluff: .65, muzzle: .7),
  Breed('چاوچاو خرسی', false, true, Color(0xFFF3E2C7), Color(0xFFDEC49B),
      Color(0xFFFFF6E6), EarKind.round, Color(0xFF3A2A20),
      fluff: 1, muzzle: .25, size: .95),
  Breed('هاسکی', false, false, Color(0xFF8A939E), Color(0xFF5C6670),
      Color(0xFFF4F6F8), EarKind.pointy, Color(0xFF4FA3D9),
      fluff: .6, muzzle: .65, pattern: 4),
  Breed('کورگی', false, false, Color(0xFFD98E4A), Color(0xFFB96F32),
      Color(0xFFFFF3E2), EarKind.pointy, Color(0xFF4A2E1B),
      fluff: .45, muzzle: .55, size: .82, pattern: 1),
  Breed('ساموید', false, true, Color(0xFFFFFFFF), Color(0xFFE9E4DA),
      Color(0xFFFFFFFF), EarKind.pointy, Color(0xFF2E2622),
      fluff: 1, muzzle: .45),
  Breed('پامرانین', false, false, Color(0xFFE89B4E), Color(0xFFCE7C33),
      Color(0xFFFBE3C2), EarKind.pointy, Color(0xFF3A2415),
      fluff: .95, muzzle: .3, size: .78),
  Breed('شیتزو', false, false, Color(0xFFE8D9BE), Color(0xFF9A7B5A),
      Color(0xFFFFFBF2), EarKind.floppy, Color(0xFF3A2A20),
      fluff: .9, muzzle: .2, size: .8, pattern: 1),
  Breed('پودل', false, false, Color(0xFFF6EFE3), Color(0xFFE2D3B8),
      Color(0xFFFFFFFF), EarKind.floppy, Color(0xFF3A2A20),
      fluff: .85, muzzle: .5, size: .85),
  // Cats, mixed order, premium interspersed.
  Breed('پرشین', true, false, Color(0xFFF7F3EC), Color(0xFFE4DCCB),
      Color(0xFFFFFFFF), EarKind.round, Color(0xFFC96A2B),
      fluff: 1, muzzle: .12),
  Breed('بریتیش گلدن', true, true, Color(0xFFE8B96F), Color(0xFFCE9A4C),
      Color(0xFFFBEED3), EarKind.round, Color(0xFF2E9E6B),
      fluff: .95, muzzle: .25),
  Breed('اسکاتیش فولد', true, false, Color(0xFF9AA3AD), Color(0xFF7C868F),
      Color(0xFFD8DEE4), EarKind.folded, Color(0xFFD98A2B),
      fluff: .7, muzzle: .2, size: .9),
  Breed('بریتیش', true, false, Color(0xFF8E99A6), Color(0xFF6E7A88),
      Color(0xFFC9D2DC), EarKind.round, Color(0xFFD97B2B),
      fluff: .75, muzzle: .25),
  Breed('رگدال چشم‌آبی', true, true, Color(0xFFF3E9DC), Color(0xFFB9A58E),
      Color(0xFFFFFFFF), EarKind.pointy, Color(0xFF3E7BD9),
      fluff: .95, muzzle: .3, pattern: 3),
  Breed('سیامی', true, false, Color(0xFFF0E4D2), Color(0xFF6B4A35),
      Color(0xFFFFF8EC), EarKind.pointy, Color(0xFF3E7BD9),
      fluff: .3, muzzle: .45, size: .9, pattern: 3),
  Breed('مین‌کون', true, false, Color(0xFF9A7A5C), Color(0xFF6E5238),
      Color(0xFFE8D8C2), EarKind.pointy, Color(0xFF8A6B2B),
      fluff: .9, muzzle: .5, size: 1.12, pattern: 2),
  Breed('بنگال', true, false, Color(0xFFD9A45C), Color(0xFF8A5A28),
      Color(0xFFF7E8CC), EarKind.round, Color(0xFF5C8A3A),
      fluff: .3, muzzle: .4, pattern: 2),
];

class Food {
  const Food(this.name, this.price, this.fill, this.color, {this.locked = false});
  final String name;
  final int price;
  final double fill;
  final Color color;
  final bool locked;
}

const _foods = <Food>[
  Food('غذای خشک', 10, 30, Color(0xFFB07A45)),
  Food('تشویقی', 15, 18, Color(0xFFD9A45C)),
  Food('مرغ پخته', 20, 45, Color(0xFFF0D9B5)),
  Food('ماهی', 25, 55, Color(0xFFB9CBD9)),
  Food('استیک', 35, 75, Color(0xFF9A4A3A)),
  Food('غذای ویژه', 0, 100, Color(0xFFE8C87A), locked: true),
];

class Cloth {
  const Cloth(this.name, this.slot, this.price, this.colors,
      {this.locked = false});
  final String name, slot;
  final int price;
  final List<Color> colors;
  final bool locked;
}

const _clothes = <Cloth>[
  Cloth('هودی', 'body', 85, [
    Color(0xFF8FA98F), Color(0xFFF0E4CE), Color(0xFF8FA8C9), Color(0xFF4A4A55)
  ]),
  Cloth('کاپشن جین', 'body', 120, [
    Color(0xFF5C7FA6), Color(0xFF3E5A7A), Color(0xFF9AB4CC)
  ]),
  Cloth('پاپیون', 'neck', 40, [
    Color(0xFFC96A6A), Color(0xFF3E5A8A), Color(0xFF2E2E35), Color(0xFFD9B45C)
  ]),
  Cloth('کلاه بافت', 'head', 65, [
    Color(0xFFE8DCC8), Color(0xFF8FA98F), Color(0xFFA8C4DE), Color(0xFFB08968)
  ]),
  Cloth('عینک آفتابی', 'eyes', 75, [
    Color(0xFF2E2E35), Color(0xFF8A5A3A), Color(0xFFF0E4CE), Color(0xFF5C7FA6)
  ]),
  Cloth('کفش', 'paws', 90, [
    Color(0xFFFFFFFF), Color(0xFFE8C4C4), Color(0xFFA8C4DE), Color(0xFF9AA3AD)
  ]),
  Cloth('لباس مجلسی', 'body', 350, [
    Color(0xFFF7EEDD), Color(0xFFD9B45C), Color(0xFFE8B4C4)
  ], locked: true),
  Cloth('تاج', 'head', 300, [Color(0xFFD9B45C)], locked: true),
  Cloth('قلاده طلایی', 'neck', 250, [Color(0xFFD9B45C)], locked: true),
];

class PetState {
  PetState();
  String breed = '';
  String name = '';
  double hunger = 72, energy = 68, happy = 80;
  int hearts = 240, carePoints = 0, careToday = 3;
  Map<String, Object?> toMap() => {
        'breed': breed, 'name': name, 'hunger': hunger, 'energy': energy,
        'happy': happy, 'hearts': hearts, 'carePoints': carePoints,
      };
  factory PetState.fromMap(Map<String, Object?> m) => PetState()
    ..breed = m['breed'] as String? ?? ''
    ..name = m['name'] as String? ?? ''
    ..hunger = (m['hunger'] as num? ?? 72).toDouble()
    ..energy = (m['energy'] as num? ?? 68).toDouble()
    ..happy = (m['happy'] as num? ?? 80).toDouble()
    ..hearts = m['hearts'] as int? ?? 240
    ..carePoints = m['carePoints'] as int? ?? 0;
}

class PetPage extends StatefulWidget {
  const PetPage({super.key, required this.onBack});
  final VoidCallback onBack;
  @override
  State<PetPage> createState() => _PetPageState();
}

enum _Mode { select, naming, main }
enum _Action { none, eating, playing, sleeping }
enum _Panel { none, food, clothes }

class _Particle {
  _Particle(this.x, this.y, this.born, this.text);
  final double x, y;
  final double born;
  final String text;
}

class _PetPageState extends State<PetPage>
    with SingleTickerProviderStateMixin {
  final PetState _s = PetState();
  _Mode _mode = _Mode.select;
  bool _catTab = false;
  Breed? _breed;
  final _nameCtl = TextEditingController();
  late final AnimationController _tick;
  double _t = 0;
  _Action _action = _Action.none;
  _Panel _panel = _Panel.none;
  bool _strokeMode = false;
  double _orbit = 0, _jump = 0, _wiggle = 0;
  double _actionStart = 0, _fromHunger = 0, _fromHappy = 0, _fromEnergy = 0;
  Food? _food;
  final List<_Particle> _particles = [];
  double _lastStrokeHeart = -99, _lastTap = -99;
  int _tapStreak = 0;
  double _shake = 0;
  // clothes: owned keys 'name|colorValue', worn slot -> (cloth, color)
  final Set<String> _owned = {};
  final Map<String, (Cloth, Color)> _worn = {};
  Cloth? _preview;
  Color? _previewColor;
  (Cloth, Color)? _previewPrev;
  bool _previewHadPrev = false;

  Breed get breed => _breed ?? _breeds.first;
  double get _growth =>
      _s.carePoints >= 14 ? 1 : (_s.carePoints >= 6 ? .88 : .74);
  String get _age => _s.carePoints >= 14
      ? '۱ ساله'
      : (_s.carePoints >= 6 ? '۸ ماهه' : '۳ ماهه');

  @override
  void initState() {
    super.initState();
    _tick = AnimationController(
        vsync: this, duration: const Duration(seconds: 120))
      ..addListener(_onTick)
      ..repeat();
  }

  @override
  void dispose() {
    _tick.dispose();
    _nameCtl.dispose();
    super.dispose();
  }

  void _onTick() {
    final now = _tick.value * 120;
    final dt = (now - _t).clamp(0, .1);
    _t = now;
    if (_mode == _Mode.main) {
      // Slow demo decay: a few points per minute.
      if (_action != _Action.eating) {
        _s.hunger = (_s.hunger - dt * .05).clamp(0, 100);
      }
      if (_action != _Action.sleeping) {
        _s.energy = (_s.energy - dt * .035).clamp(0, 100);
      }
      _s.happy = (_s.happy - dt * .03).clamp(0, 100);
      _updateAction();
    }
    _particles.removeWhere((p) => _t - p.born > 1.6);
    if (mounted) setState(() {});
  }

  void _earn(int n, {double x = .5, double y = .42}) {
    _s.hearts += n;
    _particles.add(_Particle(x, y, _t, '+${fa(n)} ❤'));
  }

  void _care(int points) {
    _s.carePoints += points;
    _s.careToday = min(5, _s.careToday + 1);
  }

  void _updateAction() {
    final p = ((_t - _actionStart) / 3.2).clamp(0.0, 1.0);
    switch (_action) {
      case _Action.eating:
        _s.hunger =
            (_fromHunger + (_food?.fill ?? 0) * p).clamp(0, 100).toDouble();
        if (p >= 1) {
          _action = _Action.none;
          _s.happy = min(100, _s.happy + 6);
          _earn(5);
          _care(2);
        }
      case _Action.playing:
        _s.happy = (_fromHappy + 22 * p).clamp(0, 100).toDouble();
        _s.energy = (_fromEnergy - 8 * p).clamp(0, 100).toDouble();
        if (p >= 1) {
          _action = _Action.none;
          _earn(5);
          _care(2);
        }
      case _Action.sleeping:
        final sp = ((_t - _actionStart) / 14).clamp(0.0, 1.0);
        _s.energy = (_fromEnergy + (100 - _fromEnergy) * sp).clamp(0, 100);
        if (_s.energy >= 100) _wake(auto: true);
      case _Action.none:
        break;
    }
  }

  void _wake({bool auto = false}) {
    if (_action != _Action.sleeping) return;
    final gained = (_s.energy - _fromEnergy).clamp(0, 100);
    _action = _Action.none;
    if (gained > 4) {
      _earn(max(1, (gained / 10).round()));
      _care(1);
    }
  }

  void _startEat(Food f) {
    if (f.locked) return _premium(f.name);
    if (_action == _Action.eating || _action == _Action.sleeping) return;
    if (_s.hunger > 90) {
      // Full: sniffs and turns away, no hearts spent.
      _wiggle = _t;
      setState(() => _panel = _Panel.none);
      return;
    }
    if (_s.hearts < f.price) {
      setState(() => _shake = _t);
      return;
    }
    _s.hearts -= f.price;
    _food = f;
    _fromHunger = _s.hunger;
    _actionStart = _t;
    setState(() {
      _action = _Action.eating;
      _panel = _Panel.none;
    });
  }

  void _startPlay() {
    if (_action == _Action.sleeping) return;
    _fromHappy = _s.happy;
    _fromEnergy = _s.energy;
    _actionStart = _t;
    setState(() {
      _action = _Action.playing;
      _panel = _Panel.none;
      _strokeMode = false;
    });
  }

  void _startSleep() {
    if (_action == _Action.sleeping) return;
    _fromEnergy = _s.energy;
    _actionStart = _t;
    setState(() {
      _action = _Action.sleeping;
      _panel = _Panel.none;
      _strokeMode = false;
    });
  }

  void _tapAnimal() {
    if (_action == _Action.sleeping) return;
    _jump = _t;
    _tapStreak = (_t - _lastTap < .7) ? _tapStreak + 1 : 1;
    _lastTap = _t;
    _s.happy = min(100, _s.happy + 1.5);
    _particles.add(_Particle(.5, .4, _t, '❤'));
    if (_tapStreak >= 4) {
      _tapStreak = 0;
      if (_t - _lastStrokeHeart > 20) {
        _lastStrokeHeart = _t;
        _earn(2);
      }
    }
    setState(() {});
  }

  void _strokeAnimal() {
    if (_action == _Action.sleeping) return;
    _wiggle = _t;
    _s.happy = min(100, _s.happy + .25);
    if (_t - _lastStrokeHeart > 25 && _strokeMode) {
      _lastStrokeHeart = _t;
      _earn(2, x: .55, y: .38);
      _care(1);
    }
  }

  void _premium(String name) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => _Sheet(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.lock_rounded, color: Color(0xFFC9A24B), size: 40),
          const SizedBox(height: 10),
          Text(name, style: Ui.heading),
          const SizedBox(height: 6),
          const Text('این مورد ویژه است و با خرید باز می‌شود.',
              style: Ui.note, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFC9A24B),
                  padding: const EdgeInsets.symmetric(vertical: 14)),
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    const SnackBar(content: Text('خرید به‌زودی فعال می‌شود')));
              },
              child: const Text('خرید ویژه', style: Ui.button),
            ),
          ),
        ]),
      ),
    );
  }

  Future<void> _rename() async {
    final ctl = TextEditingController(text: _s.name);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('عوض کردن اسم', style: Ui.heading),
        content: TextField(
            controller: ctl,
            autofocus: true,
            decoration: const InputDecoration(hintText: 'اسم جدید')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('لغو')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('ثبت')),
        ],
      ),
    );
    if (ok == true && ctl.text.trim().isNotEmpty) {
      setState(() => _s.name = ctl.text.trim());
    }
  }

  Future<void> _changePet() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('تغییر پت', style: Ui.heading),
        content: const Text('پت فعلی کنار گذاشته می‌شود. ادامه می‌دهی؟',
            style: Ui.body),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('لغو')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('تغییر پت')),
        ],
      ),
    );
    if (ok == true) {
      setState(() {
        _mode = _Mode.select;
        _breed = null;
        _action = _Action.none;
        _panel = _Panel.none;
        _worn.clear();
        _preview = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return switch (_mode) {
      _Mode.select => _selection(),
      _Mode.naming => _naming(),
      _Mode.main => _main(),
    };
  }

  Widget _backBtn(VoidCallback onTap) => Semantics(
        label: 'برگشت',
        button: true,
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.chevron_right,
                textDirection: TextDirection.ltr, color: Ui.ink, size: 28),
          ),
        ),
      );

  Widget _selection() {
    final list = _breeds.where((b) => b.cat == _catTab).toList();
    return ColoredBox(
      color: const Color(0xFFF7F1E8),
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 4),
            child: Row(children: [
              _backBtn(widget.onBack),
              const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('پت خودت را انتخاب کن', style: Ui.heading),
                      Text('با هم یک هم‌قدم کوچولو انتخاب کنید',
                          style: Ui.note),
                    ]),
              ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                  color: const Color(0xFFEDE4D6),
                  borderRadius: BorderRadius.circular(28)),
              child: Row(children: [
                _tab('سگ', Icons.pets, !_catTab,
                    () => setState(() => _catTab = false)),
                _tab('گربه', Icons.pets_outlined, _catTab,
                    () => setState(() => _catTab = true)),
              ]),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: .92),
              itemCount: list.length,
              itemBuilder: (_, i) => _breedCard(list[i]),
            ),
          ),
          if (_breed != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 22),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: Ui.primary,
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26))),
                  onPressed: () => setState(() => _mode = _Mode.naming),
                  child: const Text('انتخاب این پت 🐾', style: Ui.button),
                ),
              ),
            ),
        ]),
      ),
    );
  }

  Widget _tab(String label, IconData icon, bool active, VoidCallback onTap) =>
      Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 11),
            decoration: BoxDecoration(
                color: active ? const Color(0xFF3A3436) : Colors.transparent,
                borderRadius: BorderRadius.circular(24)),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon,
                  size: 18, color: active ? Colors.white : Ui.ink),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: active ? Colors.white : Ui.ink)),
            ]),
          ),
        ),
      );

  Widget _breedCard(Breed b) {
    final selected = _breed == b;
    return Semantics(
      label: b.name,
      button: true,
      child: InkWell(
        onTap: () {
          if (b.locked) return _premium(b.name);
          setState(() => _breed = b);
        },
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: selected
                    ? const Color(0xFFB08968)
                    : const Color(0xFFE8DCCB),
                width: selected ? 2.4 : 1),
            boxShadow: Ui.shadow,
          ),
          child: Column(children: [
            Expanded(
              child: Stack(fit: StackFit.expand, children: [
                ClipRRect(
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(19)),
                  child: ColoredBox(
                    color: const Color(0xFFF3EAD9),
                    child: CustomPaint(
                        painter: _AnimalPainter(
                            breed: b, t: _t, pose: _Pose.sit, mini: true)),
                  ),
                ),
                if (b.locked) ...[
                  const ColoredBox(color: Color(0x33000000)),
                  const Center(
                    child: CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xE6F7E8C9),
                      child: Icon(Icons.lock_rounded,
                          color: Color(0xFFB08A2E), size: 26),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(
                          color: const Color(0xFFE8C87A),
                          borderRadius: BorderRadius.circular(12)),
                      child: const Text('ویژه ✦',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF6B5210))),
                    ),
                  ),
                ],
                if (selected)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFFB08968),
                      child: Icon(Icons.check, color: Colors.white, size: 17),
                    ),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Text(b.name,
                  style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Ui.ink)),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _naming() {
    return Stack(fit: StackFit.expand, children: [
      RepaintBoundary(
          child: CustomPaint(painter: _RoomPainter(t: _t, orbit: 0))),
      SafeArea(
        bottom: false,
        child: Column(children: [
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: _Frost(child: _backBtn(
                      () => setState(() => _mode = _Mode.select))))),
          Expanded(
            child: CustomPaint(
              painter: _AnimalPainter(
                  breed: breed, t: _t, pose: _Pose.sit, scale: .8),
              child: const SizedBox.expand(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
            child: _Frost(
              radius: 24,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('اسم ${breed.name} را بگذار', style: Ui.heading),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameCtl,
                    textAlign: TextAlign.center,
                    decoration: InputDecoration(
                      hintText: 'مثلاً بادی',
                      filled: true,
                      fillColor: Colors.white.withValues(alpha: .75),
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                          backgroundColor: Ui.primary,
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18))),
                      onPressed: () {
                        if (_nameCtl.text.trim().isEmpty) return;
                        setState(() {
                          _s.name = _nameCtl.text.trim();
                          _s.breed = breed.name;
                          _mode = _Mode.main;
                        });
                      },
                      child: const Text('شروع مراقبت', style: Ui.button),
                    ),
                  ),
                ]),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }

  _Pose get _pose {
    if (_action == _Action.sleeping) return _Pose.sleep;
    if (_action == _Action.eating) return _Pose.eat;
    if (_action == _Action.playing) return _Pose.play;
    if (_s.hunger < 22) return _Pose.hungry;
    if (_s.energy < 20) return _Pose.tired;
    final cycle = (_t % 26);
    if (cycle > 19 && cycle < 22.5) return _Pose.groom;
    if (cycle > 12 && cycle < 15) return _Pose.rest;
    return _Pose.sit;
  }

  Widget _main() {
    final sleeping = _action == _Action.sleeping;
    return Stack(fit: StackFit.expand, children: [
      // Fixed room + orbit parallax.
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onDoubleTap: () => setState(() => _orbit = 0),
        onHorizontalDragUpdate: (d) => setState(
            () => _orbit = (_orbit + d.delta.dx / 160).clamp(-1, 1)),
        onHorizontalDragEnd: (_) => setState(() => _orbit = 0),
        child: RepaintBoundary(
          child: CustomPaint(
            painter: _RoomPainter(
                t: _t,
                orbit: _orbit,
                dim: sleeping,
                bowl: _action == _Action.eating || _s.hunger < 22,
                bowlFood: _action == _Action.eating
                    ? (_food?.color ?? const Color(0xFFB07A45))
                    : null,
                foodLevel: _action == _Action.eating
                    ? 1 - ((_t - _actionStart) / 3.2).clamp(0, 1)
                    : 0,
                ball: _action == _Action.playing,
                ballT: ((_t - _actionStart) / 3.2).clamp(0, 1),
                bed: sleeping),
          ),
        ),
      ),
      // Animal.
      Positioned.fill(
        top: 150,
        bottom: _panel == _Panel.none ? 118 : 238,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tapAnimal,
          onPanUpdate: (_) => _strokeAnimal(),
          child: RepaintBoundary(
            child: CustomPaint(
              painter: _AnimalPainter(
                breed: breed,
                t: _t,
                pose: _pose,
                scale: _growth,
                orbit: _orbit,
                jumpT: _t - _jump,
                wiggleT: _t - _wiggle,
                worn: {
                  ..._worn,
                  if (_preview != null && _previewColor != null)
                    _preview!.slot: (_preview!, _previewColor!),
                },
              ),
            ),
          ),
        ),
      ),
      // Floating hearts.
      for (final p in _particles)
        Positioned(
          left: MediaQuery.sizeOf(context).width * p.x - 24,
          top: MediaQuery.sizeOf(context).height *
                  (p.y - (_t - p.born) * .09) -
              12,
          child: Opacity(
            opacity: (1 - (_t - p.born) / 1.6).clamp(0, 1),
            child: Text(p.text,
                style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Ui.primary)),
          ),
        ),
      SafeArea(
        bottom: false,
        child: Column(children: [
          _topPill(),
          Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                  padding: const EdgeInsetsDirectional.only(start: 14, top: 8),
                  child: _statusCard())),
          const Spacer(),
          if (sleeping)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _Frost(
                radius: 26,
                child: InkWell(
                  onTap: () => setState(() => _wake()),
                  borderRadius: BorderRadius.circular(26),
                  child: const Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 30, vertical: 13),
                    child: Text('بیدار کردن ☀',
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Ui.ink)),
                  ),
                ),
              ),
            ),
          if (_panel == _Panel.food) _foodRow(),
          if (_panel == _Panel.clothes) _clothesPanel(),
          _actionRow(),
          const SizedBox(height: 14),
        ]),
      ),
    ]);
  }

  Widget _topPill() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      child: _Frost(
        radius: 34,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
          child: Row(children: [
            _backBtn(widget.onBack),
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                  color: Color(0xFFF3EAD9), shape: BoxShape.circle),
              child: CustomPaint(
                  painter: _AnimalPainter(
                      breed: breed, t: _t, pose: _Pose.sit, mini: true)),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: InkWell(
                onTap: _rename,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(_s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              color: Ui.ink)),
                      Text('${breed.name} • $_age',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Ui.note),
                    ]),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
              decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .65),
                  borderRadius: BorderRadius.circular(20)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.favorite,
                    size: 17, color: Color(0xFFE5484D)),
                const SizedBox(width: 5),
                Text(fa(_s.hearts),
                    key: const Key('hearts'),
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Ui.ink)),
              ]),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_horiz, color: Ui.ink),
              onSelected: (v) {
                if (v == 'rename') _rename();
                if (v == 'change') _changePet();
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'rename', child: Text('عوض کردن اسم')),
                PopupMenuItem(value: 'change', child: Text('تغییر پت')),
              ],
            ),
          ]),
        ),
      ),
    );
  }

  Widget _bar(int i, IconData icon, double v, Color color) {
    final low = v < 22;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(
          radius: 13,
          backgroundColor: (low ? const Color(0xFFFBD9D9) : color)
              .withValues(alpha: .35),
          child: Icon(icon,
              size: 15, color: low ? const Color(0xFFD93A3A) : Ui.ink),
        ),
        const SizedBox(width: 7),
        SizedBox(
          width: 68,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (v / 100).clamp(0, 1),
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: .55),
              valueColor: AlwaysStoppedAnimation(
                  low ? const Color(0xFFE5484D) : color),
            ),
          ),
        ),
        const SizedBox(width: 7),
        SizedBox(
          width: 42,
          child: Text('${fa(v.round())}٪',
              key: Key('bar$i'),
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Ui.ink)),
        ),
      ]),
    );
  }

  Widget _statusCard() {
    return _Frost(
      radius: 20,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          _bar(0, Icons.restaurant_rounded, _s.hunger,
              const Color(0xFFF2A65A)),
          _bar(1, Icons.bolt_rounded, _s.energy, const Color(0xFF7FBF7F)),
          _bar(2, Icons.favorite_rounded, _s.happy, const Color(0xFFF28BA8)),
          const SizedBox(height: 5),
          Row(mainAxisSize: MainAxisSize.min, children: [
            const CircleAvatar(
                radius: 11,
                backgroundColor: Color(0xFFF4CDD8),
                child: Icon(Icons.person, size: 14, color: Ui.wine)),
            const SizedBox(width: 3),
            const CircleAvatar(
                radius: 11,
                backgroundColor: Color(0xFFD9E8F4),
                child: Icon(Icons.person, size: 14, color: Color(0xFF3E5A8A))),
            const SizedBox(width: 7),
            Text('مراقبت امروز ${fa(_s.careToday)} از ${fa(5)}',
                style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Ui.ink)),
          ]),
        ]),
      ),
    );
  }

  Widget _actionBtn(String label, IconData icon, bool active,
      VoidCallback onTap) {
    return Semantics(
      label: label,
      button: true,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: active
                  ? const Color(0xFF8FA98F)
                  : Colors.white.withValues(alpha: .62),
              border: Border.all(color: Colors.white.withValues(alpha: .8)),
              boxShadow: Ui.shadow,
            ),
            child: Icon(icon,
                size: 25, color: active ? Colors.white : Ui.ink),
          ),
          const SizedBox(height: 3),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: Ui.ink,
                  shadows: [Shadow(color: Colors.white, blurRadius: 6)])),
        ]),
      ),
    );
  }

  Widget _actionRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        _actionBtn('غذا', Icons.pets_rounded, _panel == _Panel.food, () {
          if (_action == _Action.sleeping) return;
          setState(() => _panel =
              _panel == _Panel.food ? _Panel.none : _Panel.food);
        }),
        _actionBtn('بازی', Icons.sports_tennis_rounded,
            _action == _Action.playing, _startPlay),
        _actionBtn('نوازش', Icons.volunteer_activism_rounded, _strokeMode,
            () {
          if (_action == _Action.sleeping) return;
          setState(() {
            _strokeMode = !_strokeMode;
            _panel = _Panel.none;
          });
        }),
        _actionBtn('خواب', Icons.nightlight_round,
            _action == _Action.sleeping, _startSleep),
        _actionBtn('لباس', Icons.checkroom_rounded,
            _panel == _Panel.clothes, () {
          if (_action == _Action.sleeping) return;
          setState(() => _panel =
              _panel == _Panel.clothes ? _Panel.none : _Panel.clothes);
        }),
      ]),
    );
  }

  Widget _foodRow() {
    final shakeX = _t - _shake < .45
        ? sin((_t - _shake) * 40) * 5 * (1 - (_t - _shake) / .45)
        : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Transform.translate(
        offset: Offset(shakeX, 0),
        child: SizedBox(
          height: 104,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _foods.length,
            separatorBuilder: (_, i) => const SizedBox(width: 9),
            itemBuilder: (_, i) {
              final f = _foods[i];
              return InkWell(
                onTap: () => _startEat(f),
                borderRadius: BorderRadius.circular(18),
                child: _Frost(
                  radius: 18,
                  child: SizedBox(
                    width: 86,
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Stack(alignment: Alignment.center, children: [
                            Container(
                              width: 52,
                              height: 34,
                              decoration: BoxDecoration(
                                  color: f.color,
                                  borderRadius: const BorderRadius.vertical(
                                      bottom: Radius.circular(20),
                                      top: Radius.circular(8))),
                            ),
                            if (f.locked)
                              const Icon(Icons.lock_rounded,
                                  color: Color(0xFFB08A2E), size: 24),
                          ]),
                          const SizedBox(height: 5),
                          Text(f.name,
                              style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Ui.ink)),
                          if (!f.locked)
                            Text('❤ ${fa(f.price)}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFE5484D))),
                        ]),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _ownKey(Cloth c, Color col) => '${c.name}|${col.toARGB32()}';

  void _previewCloth(Cloth c, Color col) {
    if (c.locked) return _premium(c.name);
    setState(() {
      if (_preview == null) {
        _previewPrev = _worn[c.slot];
        _previewHadPrev = _worn.containsKey(c.slot);
      } else if (_preview!.slot != c.slot) {
        // commit previous preview slot as-is, remember new slot
        _previewPrev = _worn[c.slot];
        _previewHadPrev = _worn.containsKey(c.slot);
      }
      _preview = c;
      _previewColor = col;
    });
  }

  void _cancelPreview() {
    setState(() {
      if (_preview != null) {
        if (_previewHadPrev && _previewPrev != null) {
          _worn[_preview!.slot] = _previewPrev!;
        } else {
          _worn.remove(_preview!.slot);
        }
      }
      _preview = null;
      _previewColor = null;
      _panel = _Panel.none;
    });
  }

  void _buyWear() {
    final c = _preview, col = _previewColor;
    if (c == null || col == null) return;
    final key = _ownKey(c, col);
    if (!_owned.contains(key)) {
      if (_s.hearts < c.price) {
        setState(() => _shake = _t);
        return;
      }
      _s.hearts -= c.price;
      _owned.add(key);
    }
    setState(() {
      _worn[c.slot] = (c, col);
      _preview = null;
      _previewColor = null;
      _panel = _Panel.none;
    });
  }

  Widget _clothesPanel() {
    final shakeX = _t - _shake < .45
        ? sin((_t - _shake) * 40) * 5 * (1 - (_t - _shake) / .45)
        : 0.0;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Transform.translate(
        offset: Offset(shakeX, 0),
        child: _Frost(
          radius: 22,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                height: 112,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _clothes.length,
                  separatorBuilder: (_, i) => const SizedBox(width: 9),
                  itemBuilder: (_, i) => _clothCard(_clothes[i]),
                ),
              ),
              const SizedBox(height: 9),
              Row(children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _cancelPreview,
                    style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    child: const Text('لغو',
                        style: TextStyle(
                            fontWeight: FontWeight.w800, color: Ui.ink)),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _preview == null ? null : _buyWear,
                    style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF5F7D6B),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16))),
                    child: Text(
                        _preview == null
                            ? 'پوشیدن'
                            : (_owned.contains(
                                    _ownKey(_preview!, _previewColor!))
                                ? 'پوشیدن'
                                : 'خرید و پوشیدن ❤ ${fa(_preview!.price)}'),
                        style: Ui.button),
                  ),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _clothCard(Cloth c) {
    final active = _preview == c;
    final wornHere = _worn[c.slot]?.$1 == c;
    return Container(
      width: 92,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: active ? .92 : .6),
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
            color: active ? const Color(0xFF8FA98F) : Colors.white,
            width: active ? 2.2 : 1),
      ),
      child: InkWell(
        onTap: () => _previewCloth(c, c.colors.first),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
        InkWell(
          onTap: () => _previewCloth(c, c.colors.first),
          child: Stack(alignment: Alignment.center, children: [
            Icon(
              switch (c.slot) {
                'body' => Icons.checkroom_rounded,
                'neck' => Icons.diamond_outlined,
                'head' => Icons.face_retouching_natural,
                'eyes' => Icons.visibility_outlined,
                _ => Icons.pets,
              },
              size: 34,
              color: c.locked
                  ? const Color(0xFFC9A24B)
                  : (_previewColor != null && active
                      ? _previewColor
                      : const Color(0xFF8A7A68)),
            ),
            if (c.locked)
              const Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(Icons.lock_rounded,
                      size: 17, color: Color(0xFFB08A2E))),
            if (wornHere)
              const Positioned(
                  left: 0,
                  top: 0,
                  child: Icon(Icons.check_circle,
                      size: 17, color: Color(0xFF5F7D6B))),
          ]),
        ),
        const SizedBox(height: 3),
        Text(c.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 12, fontWeight: FontWeight.w700, color: Ui.ink)),
        Text('❤ ${fa(c.price)}',
            style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w700,
                color: Color(0xFFE5484D))),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final col in c.colors.take(4))
              InkWell(
                onTap: () => _previewCloth(c, col),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 15,
                  height: 15,
                  margin: const EdgeInsets.symmetric(horizontal: 1.5),
                  decoration: BoxDecoration(
                    color: col,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: active && _previewColor == col
                            ? Ui.ink
                            : Colors.white,
                        width: 1.6),
                  ),
                ),
              ),
          ],
        ),
        ]),
      ),
    );
  }
}

class _Frost extends StatelessWidget {
  const _Frost({required this.child, this.radius = 28});
  final Widget child;
  final double radius;
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: .52),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withValues(alpha: .75)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _Sheet extends StatelessWidget {
  const _Sheet({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 22),
      child: _Frost(
        radius: 26,
        child: Padding(padding: const EdgeInsets.all(22), child: child),
      ),
    );
  }
}

enum _Pose { sit, eat, play, sleep, hungry, tired, groom, rest }

/// The fixed living room. Only light and props change, never the room.
/// Light follows the phone clock; no clock is ever shown.
class _RoomPainter extends CustomPainter {
  _RoomPainter({
    required this.t,
    required this.orbit,
    this.dim = false,
    this.bowl = false,
    this.bowlFood,
    this.foodLevel = 0,
    this.ball = false,
    this.ballT = 0,
    this.bed = false,
  });
  final double t, orbit, foodLevel, ballT;
  final bool dim, bowl, ball, bed;
  final Color? bowlFood;

  @override
  void paint(Canvas c, Size s) {
    final hour = DateTime.now().hour + DateTime.now().minute / 60;
    // 0 night .. 1 day, smooth bands.
    double day;
    if (hour < 5.5 || hour > 20) {
      day = 0;
    } else if (hour < 8) {
      day = (hour - 5.5) / 2.5;
    } else if (hour < 17) {
      day = 1;
    } else {
      day = 1 - (hour - 17) / 3;
    }
    if (dim) day *= .35;
    final warm = (hour > 16.5 && hour < 20) ? .5 : 0.0;
    Color mix(Color a, Color b, double k) => Color.lerp(a, b, k)!;
    final wallTop = mix(const Color(0xFF4A4238), const Color(0xFFF3E7D3), day);
    final wallBot = mix(const Color(0xFF5C5044), const Color(0xFFEAD9BE), day);
    final floor = mix(const Color(0xFF6B5138), const Color(0xFFC9A06B), day);
    final ox = orbit * 26;
    final horizon = s.height * .58;

    c.drawRect(
        Offset.zero & s,
        Paint()
          ..shader = ui.Gradient.linear(Offset(0, 0), Offset(0, horizon),
              [wallTop, wallBot]));
    // Floor with planks.
    c.drawRect(Rect.fromLTRB(0, horizon, s.width, s.height),
        Paint()..color = floor);
    final plank = Paint()
      ..color = Colors.black.withValues(alpha: .10)
      ..strokeWidth = 1.4;
    for (var i = 0; i < 7; i++) {
      final y = horizon + (s.height - horizon) * pow(i / 7, 1.5);
      c.drawLine(Offset(0, y), Offset(s.width, y), plank);
    }
    for (var i = -4; i <= 4; i++) {
      c.drawLine(Offset(s.width / 2 + i * 34 + ox * .4, horizon),
          Offset(s.width / 2 + i * 120 + ox, s.height), plank);
    }
    // Window with sky by hour.
    final win = Rect.fromLTWH(s.width * .58 + ox * .5, s.height * .07,
        s.width * .34, s.height * .38);
    final sky = mix(const Color(0xFF1E2A44), const Color(0xFFBFE0F2), day);
    c.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(14)),
        Paint()..color = sky);
    if (day < .45) {
      final star = Paint()..color = Colors.white.withValues(alpha: .8);
      final rnd = Random(7);
      for (var i = 0; i < 26; i++) {
        c.drawCircle(
            Offset(win.left + rnd.nextDouble() * win.width,
                win.top + rnd.nextDouble() * win.height * .8),
            1.3,
            star);
      }
      c.drawCircle(Offset(win.right - 34, win.top + 36), 15,
          Paint()..color = const Color(0xFFF4ECD8));
      c.drawCircle(Offset(win.right - 27, win.top + 31), 13,
          Paint()..color = sky);
    } else {
      c.drawCircle(
          Offset(win.left + 42, win.top + 46),
          21,
          Paint()
            ..color = const Color(0xFFFFD98A).withValues(alpha: .55 + warm));
      c.drawCircle(Offset(win.left + 42, win.top + 46), 14,
          Paint()..color = const Color(0xFFFFE9B0));
      final hill = Paint()..color = const Color(0xFF9DBE8E);
      c.drawOval(
          Rect.fromLTWH(win.left - 20, win.bottom - 52, win.width * .8, 70),
          hill);
      c.drawOval(
          Rect.fromLTWH(win.center.dx - 10, win.bottom - 40, win.width * .8, 60),
          Paint()..color = const Color(0xFF86AC76));
    }
    final frame = Paint()
      ..color = mix(const Color(0xFF7A6A55), const Color(0xFFFFFBF2), day)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 7;
    c.drawRRect(RRect.fromRectAndRadius(win, const Radius.circular(14)), frame);
    c.drawLine(Offset(win.center.dx, win.top), Offset(win.center.dx, win.bottom),
        frame..strokeWidth = 4);
    // Curtains.
    final curtain = Paint()
      ..color = mix(const Color(0xFF8A7A68), const Color(0xFFF7EFE0), day);
    for (final side in [0, 1]) {
      final x = side == 0 ? win.left - 16 : win.right - 14;
      final path = Path()
        ..moveTo(x, win.top - 12)
        ..quadraticBezierTo(x + 26, win.center.dy, x + 8, win.bottom + 16)
        ..lineTo(x + 30, win.bottom + 16)
        ..quadraticBezierTo(x + 34, win.center.dy, x + 30, win.top - 12)
        ..close();
      c.drawPath(path, curtain);
    }
    // Picture frame left.
    final pic = Rect.fromLTWH(26 + ox * .6, s.height * .13, 74, 92);
    c.drawRRect(RRect.fromRectAndRadius(pic, const Radius.circular(8)),
        Paint()..color = const Color(0xFFB08968));
    c.drawRect(pic.deflate(7),
        Paint()..color = mix(const Color(0xFF6B5D4F), const Color(0xFFF7EFE0), day));
    c.drawCircle(pic.center + const Offset(0, -8), 15,
        Paint()..color = const Color(0xFFC9A06B));
    c.drawOval(
        Rect.fromCenter(
            center: pic.center + const Offset(0, 22), width: 44, height: 30),
        Paint()..color = const Color(0xFFA8B89A));
    // Sofa.
    final sofaY = horizon - s.height * .13;
    final sofa = Paint()
      ..color = mix(const Color(0xFF7A6E60), const Color(0xFFD9C6AC), day);
    final sofaDark = Paint()
      ..color = mix(const Color(0xFF665A4C), const Color(0xFFC4AC8C), day);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(-30 + ox * .7, sofaY, s.width * .62, s.height * .15),
            const Radius.circular(26)),
        sofa);
    c.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(-16 + ox * .7, sofaY + s.height * .085,
                s.width * .58, s.height * .075),
            const Radius.circular(20)),
        sofaDark);
    for (var i = 0; i < 2; i++) {
      c.drawRRect(
          RRect.fromRectAndRadius(
              Rect.fromLTWH(24 + i * s.width * .24 + ox * .7, sofaY + 14,
                  s.width * .2, s.height * .075),
              const Radius.circular(16)),
          Paint()
            ..color = i == 0
                ? mix(const Color(0xFF9A8A76), const Color(0xFFEAD9BE), day)
                : mix(const Color(0xFF7E8A72), const Color(0xFFB7C4A8), day));
    }
    // Plant.
    final px = s.width * .9 + ox * .8, py = horizon + 6;
    c.drawPath(
        Path()
          ..moveTo(px - 20, py)
          ..lineTo(px + 20, py)
          ..lineTo(px + 14, py + 40)
          ..lineTo(px - 14, py + 40)
          ..close(),
        Paint()..color = const Color(0xFFB07A5A));
    final leaf = Paint()
      ..color = mix(const Color(0xFF3E5A3E), const Color(0xFF5F8A5A), day);
    for (var i = 0; i < 7; i++) {
      final a = -pi / 2 + (i - 3) * .38 + sin(t * .7 + i) * .03;
      final tip = Offset(px + cos(a) * 58, py - 6 + sin(a) * 62);
      c.drawOval(
          Rect.fromCenter(center: tip, width: 17, height: 42),
          leaf);
    }
    // Lamp (glows at night).
    final lx = s.width * .08 + ox * .6;
    c.drawRect(Rect.fromLTWH(lx - 2, horizon - 96, 4, 96),
        Paint()..color = const Color(0xFF8A7A68));
    c.drawPath(
        Path()
          ..moveTo(lx - 26, horizon - 96)
          ..lineTo(lx + 26, horizon - 96)
          ..lineTo(lx + 17, horizon - 138)
          ..lineTo(lx - 17, horizon - 138)
          ..close(),
        Paint()
          ..color = mix(const Color(0xFFFFD98A), const Color(0xFFF7EFE0), day));
    if (day < .6) {
      c.drawCircle(
          Offset(lx, horizon - 112),
          74,
          Paint()
            ..shader = ui.Gradient.radial(Offset(lx, horizon - 112), 74, [
              const Color(0x55FFD98A),
              const Color(0x00FFD98A),
            ]));
    }
    // Rug.
    c.drawOval(
        Rect.fromCenter(
            center: Offset(s.width / 2 + ox, s.height * .82),
            width: s.width * 1.05,
            height: s.height * .3),
        Paint()
          ..color = mix(const Color(0xFF8A7A68), const Color(0xFFEFE0C8), day));
    c.drawOval(
        Rect.fromCenter(
            center: Offset(s.width / 2 + ox, s.height * .82),
            width: s.width * .88,
            height: s.height * .24),
        Paint()
          ..color = mix(const Color(0xFF7A6A58), const Color(0xFFE4D2B2), day));
    // Window light wash.
    if (day > .1) {
      c.drawRect(
          Offset.zero & s,
          Paint()
            ..color = Color.fromRGBO(255, warm > 0 ? 190 : 240, 200,
                .10 * day + warm * .08));
    }
    // Props.
    if (bed) _bed(c, s, ox);
    if (bowl) _bowl(c, s, ox);
    if (ball) _ball(c, s, ox);
  }

  void _bed(Canvas c, Size s, double ox) {
    final center = Offset(s.width / 2 + ox, s.height * .8);
    c.drawOval(Rect.fromCenter(center: center, width: s.width * .72, height: 92),
        Paint()..color = const Color(0xFFCBB79A));
    c.drawOval(
        Rect.fromCenter(
            center: center + const Offset(0, -8),
            width: s.width * .6,
            height: 72),
        Paint()..color = const Color(0xFFE4D2B2));
  }

  void _bowl(Canvas c, Size s, double ox) {
    final center = Offset(s.width / 2 + ox, s.height * .845);
    if (bowlFood != null && foodLevel > 0) {
      c.drawOval(
          Rect.fromCenter(
              center: center + const Offset(0, -12),
              width: 92 * foodLevel + 20,
              height: 20),
          Paint()..color = bowlFood!);
      final dot = Paint()..color = Colors.black.withValues(alpha: .18);
      final rnd = Random(3);
      for (var i = 0; i < 14; i++) {
        c.drawCircle(
            center +
                Offset((rnd.nextDouble() - .5) * 76 * foodLevel,
                    -14 + (rnd.nextDouble() - .5) * 9),
            3,
            dot);
      }
    }
    c.drawPath(
        Path()
          ..moveTo(center.dx - 56, center.dy - 14)
          ..quadraticBezierTo(
              center.dx, center.dy + 34, center.dx + 56, center.dy - 14)
          ..lineTo(center.dx + 44, center.dy - 20)
          ..quadraticBezierTo(
              center.dx, center.dy + 16, center.dx - 44, center.dy - 20)
          ..close(),
        Paint()..color = const Color(0xFF9AA3AD));
    c.drawOval(Rect.fromCenter(center: center + const Offset(0, 22), width: 74, height: 12),
        Paint()..color = const Color(0xFF7C868F));
  }

  void _ball(Canvas c, Size s, double ox) {
    final k = sin(ballT * pi * 3).abs();
    final x = s.width * (.24 + .52 * (ballT * 2 % 1)) + ox;
    final y = s.height * .84 - k * 66;
    c.drawOval(
        Rect.fromCenter(
            center: Offset(x, s.height * .865), width: 44 - k * 14, height: 9),
        Paint()..color = Colors.black.withValues(alpha: .16));
    c.drawCircle(Offset(x, y), 21, Paint()..color = const Color(0xFFD9E84A));
    c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: 21), -.6, 1.8,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4);
    c.drawArc(Rect.fromCircle(center: Offset(x, y), radius: 21), 2.4, 1.8,
        false,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3.4);
  }

  @override
  bool shouldRepaint(_RoomPainter o) => true;
}

/// Detailed code-drawn animal, distinct per breed, alive at idle.
class _AnimalPainter extends CustomPainter {
  _AnimalPainter({
    required this.breed,
    required this.t,
    required this.pose,
    this.mini = false,
    this.scale = 1,
    this.orbit = 0,
    this.jumpT = 99,
    this.wiggleT = 99,
    this.worn = const {},
  });
  final Breed breed;
  final double t, scale, orbit, jumpT, wiggleT;
  final _Pose pose;
  final bool mini;
  final Map<String, (Cloth, Color)> worn;

  @override
  void paint(Canvas c, Size s) {
    final b = breed;
    final u = min(s.width, s.height) / 300 * scale * b.size;
    final breathe = sin(t * 2.1) * 2.2;
    final blink = (t % 3.7) > 3.52 || pose == _Pose.sleep;
    final wag = pose == _Pose.sleep
        ? 0.0
        : sin(t * (pose == _Pose.play || pose == _Pose.eat ? 11 : 4.5)) *
            (b.cat ? .25 : .6);
    var bounce = 0.0;
    if (jumpT < .55) bounce = -sin(jumpT / .55 * pi) * 34;
    if (pose == _Pose.play) bounce = -sin(t * 7).abs() * 26;
    final wig = wiggleT < .8 ? sin(wiggleT * 22) * 4 * (1 - wiggleT / .8) : 0.0;
    final cx = s.width / 2 + orbit * 18 + wig;
    final ground = mini ? s.height * .96 : s.height * .94;
    final sleep = pose == _Pose.sleep;
    final headDrop = switch (pose) {
      _Pose.eat => 52.0,
      _Pose.hungry => 20.0,
      _Pose.tired => 12.0,
      _Pose.sleep => 34.0,
      _Pose.groom => 16.0,
      _ => 0.0,
    };
    final bodyW = (sleep ? 205 : 148) * u * (1 + b.fluff * .22);
    final bodyH = (sleep ? 96 : 150) * u;
    final bodyC = Offset(cx, ground - bodyH / 2 + bounce);
    final headR = (58 + b.fluff * 13) * u;
    final headC = Offset(
        cx + (sleep ? -bodyW * .3 : orbit * 10),
        bodyC.dy - bodyH * .52 - headR * .52 + headDrop * u + breathe + bounce);

    Paint p(Color col) => Paint()..color = col;
    Color shade(Color col, double k) =>
        Color.lerp(col, Colors.black, k)!;

    // Shadow.
    c.drawOval(
        Rect.fromCenter(
            center: Offset(cx, ground + 4),
            width: bodyW * 1.06,
            height: 26 * u),
        p(Colors.black.withValues(alpha: .17)));
    // Tail.
    final tailBase = Offset(cx + bodyW * .42, ground - 26 * u + bounce);
    final tailTip = Offset(
        tailBase.dx + (b.cat ? 34 : 52) * u,
        tailBase.dy - (b.cat ? 74 : 44) * u + wag * 26 * u);
    c.drawPath(
        Path()
          ..moveTo(tailBase.dx, tailBase.dy)
          ..quadraticBezierTo(tailBase.dx + 44 * u,
              tailBase.dy - 8 * u + wag * 18 * u, tailTip.dx, tailTip.dy),
        Paint()
          ..color = b.pattern == 3 ? b.fur2 : b.fur
          ..style = PaintingStyle.stroke
          ..strokeWidth = (15 + b.fluff * 15) * u
          ..strokeCap = StrokeCap.round);
    if (b.pattern == 2) {
      for (var i = 1; i < 4; i++) {
        final k = i / 4;
        c.drawCircle(Offset.lerp(tailBase, tailTip, k)!, 8 * u, p(b.fur2));
      }
    }
    // Body.
    final bodyRect = Rect.fromCenter(center: bodyC, width: bodyW, height: bodyH);
    c.drawOval(bodyRect, p(b.fur));
    // Fur fluff scallops.
    if (b.fluff > .55) {
      for (var i = 0; i < 14; i++) {
        final a = i / 14 * pi * 2;
        c.drawCircle(
            Offset(bodyC.dx + cos(a) * bodyW * .47,
                bodyC.dy + sin(a) * bodyH * .47),
            (9 + b.fluff * 7) * u,
            p(b.fur));
      }
      c.drawOval(bodyRect.deflate(6 * u), p(b.fur));
    }
    if (b.pattern == 1) {
      c.drawOval(
          Rect.fromCenter(
              center: bodyC + Offset(-bodyW * .22, -bodyH * .1),
              width: bodyW * .42,
              height: bodyH * .5),
          p(b.fur2));
    }
    if (b.pattern == 2) {
      for (var i = -2; i <= 2; i++) {
        c.drawArc(
            Rect.fromCenter(
                center: bodyC + Offset(i * bodyW * .16, 0),
                width: bodyW * .2,
                height: bodyH * .92),
            -1.2,
            2.4,
            false,
            Paint()
              ..color = b.fur2.withValues(alpha: .65)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6 * u);
      }
    }
    // Chest.
    c.drawOval(
        Rect.fromCenter(
            center: bodyC + Offset(0, bodyH * .1),
            width: bodyW * .52,
            height: bodyH * .72),
        p(b.cream.withValues(alpha: .92)));
    // Body clothes.
    final bodyCloth = worn['body'];
    if (bodyCloth != null) {
      final col = bodyCloth.$2;
      c.drawOval(
          Rect.fromCenter(
              center: bodyC + Offset(0, bodyH * .04),
              width: bodyW * .94,
              height: bodyH * .86),
          p(col));
      c.drawOval(
          Rect.fromCenter(
              center: bodyC + Offset(0, -bodyH * .3),
              width: bodyW * .5,
              height: bodyH * .3),
          p(shade(col, .14)));
      if (bodyCloth.$1.name == 'کاپشن جین') {
        c.drawLine(Offset(cx, bodyC.dy - bodyH * .34),
            Offset(cx, bodyC.dy + bodyH * .42),
            Paint()
              ..color = shade(col, .3)
              ..strokeWidth = 3.4 * u);
        for (var i = 0; i < 3; i++) {
          c.drawCircle(
              Offset(cx, bodyC.dy - bodyH * .2 + i * bodyH * .24),
              4.4 * u,
              p(const Color(0xFFD9C9A8)));
        }
      }
      if (bodyCloth.$1.name == 'لباس مجلسی') {
        for (var i = 0; i < 9; i++) {
          final a = pi * (0.15 + i * .09);
          c.drawCircle(
              Offset(cx + cos(a) * bodyW * .5,
                  bodyC.dy + sin(a) * bodyH * .48),
              15 * u,
              p(col.withValues(alpha: .75)));
        }
      }
    }
    // Front legs + paws (groom: one paw raised to face).
    for (final side in [-1, 1]) {
      final raised = pose == _Pose.groom && side == 1;
      final pawC = raised
          ? headC + Offset(headR * .72, headR * .42)
          : Offset(cx + side * bodyW * .21, ground - 12 * u + bounce);
      final legTop = Offset(cx + side * bodyW * .2,
          bodyC.dy + bodyH * .16 + bounce * .4);
      c.drawLine(
          legTop,
          pawC,
          Paint()
            ..color = b.pattern == 3 ? b.fur2 : b.fur
            ..strokeWidth = 27 * u
            ..strokeCap = StrokeCap.round);
      c.drawOval(
          Rect.fromCenter(center: pawC, width: 40 * u, height: 24 * u),
          p(b.cream));
      for (var i = -1; i <= 1; i++) {
        c.drawLine(pawC + Offset(i * 10 * u, -6 * u),
            pawC + Offset(i * 10 * u, 5 * u),
            Paint()
              ..color = shade(b.fur, .25)
              ..strokeWidth = 1.8 * u);
      }
      final shoe = worn['paws'];
      if (shoe != null && !raised) {
        c.drawOval(
            Rect.fromCenter(
                center: pawC + Offset(0, -3 * u),
                width: 46 * u,
                height: 27 * u),
            p(shoe.$2));
        c.drawRect(
            Rect.fromCenter(
                center: pawC + Offset(0, 8 * u), width: 46 * u, height: 7 * u),
            p(shade(shoe.$2, .2)));
      }
    }
    // Ears (behind head).
    final droop = pose == _Pose.hungry || pose == _Pose.tired || sleep;
    for (final side in [-1, 1]) {
      final earBase =
          headC + Offset(side * headR * .84, -headR * .55);
      final earCol = b.pattern == 3 || b.pattern == 4 ? b.fur2 : b.fur;
      switch (b.ear) {
        case EarKind.floppy:
          c.save();
          c.translate(earBase.dx, earBase.dy);
          c.rotate(side * (droop ? .28 : .1) + sin(t * 2.4 + side) * .05);
          c.drawOval(
              Rect.fromCenter(
                  center: Offset(side * 10 * u, headR * .42),
                  width: headR * .62,
                  height: headR * 1.12),
              p(shade(earCol, .08)));
          c.restore();
        case EarKind.pointy:
          final tip = earBase +
              Offset(side * headR * .18, -headR * (droop ? .42 : .78));
          c.drawPath(
              Path()
                ..moveTo(earBase.dx - headR * .34, earBase.dy + headR * .18)
                ..lineTo(tip.dx, tip.dy)
                ..lineTo(earBase.dx + headR * .34, earBase.dy + headR * .18)
                ..close(),
              p(earCol));
          c.drawPath(
              Path()
                ..moveTo(earBase.dx - headR * .18, earBase.dy + headR * .12)
                ..lineTo(tip.dx, tip.dy + headR * .2)
                ..lineTo(earBase.dx + headR * .18, earBase.dy + headR * .12)
                ..close(),
              p(const Color(0xFFF2B8C6)));
        case EarKind.folded:
          c.drawOval(
              Rect.fromCenter(
                  center: earBase + Offset(side * 4 * u, headR * .08),
                  width: headR * .58,
                  height: headR * .4),
              p(earCol));
        case EarKind.round:
          c.drawCircle(earBase, headR * .34, p(earCol));
          c.drawCircle(earBase, headR * .18, p(const Color(0xFFF2B8C6)));
      }
    }
    // Head.
    c.drawCircle(headC, headR, p(b.fur));
    if (b.fluff > .55) {
      for (var i = 0; i < 12; i++) {
        final a = i / 12 * pi * 2;
        c.drawCircle(
            Offset(headC.dx + cos(a) * headR * .94,
                headC.dy + sin(a) * headR * .94),
            headR * .2,
            p(b.fur));
      }
      c.drawCircle(headC, headR * .97, p(b.fur));
    }
    if (b.pattern == 4) {
      // Husky mask.
      c.drawArc(Rect.fromCircle(center: headC, radius: headR * .96), pi * 1.05,
          pi * .9, true, p(b.fur2));
      c.drawOval(
          Rect.fromCenter(
              center: headC + Offset(0, headR * .18),
              width: headR * 1.25,
              height: headR * 1.35),
          p(b.cream));
    }
    if (b.pattern == 1) {
      c.drawOval(
          Rect.fromCenter(
              center: headC + Offset(-headR * .45, -headR * .3),
              width: headR * .85,
              height: headR * .8),
          p(b.fur2.withValues(alpha: .8)));
    }
    if (b.pattern == 2) {
      for (var i = -1; i <= 1; i++) {
        c.drawLine(headC + Offset(i * headR * .3, -headR * .92),
            headC + Offset(i * headR * .24, -headR * .5),
            Paint()
              ..color = b.fur2
              ..strokeWidth = 5 * u
              ..strokeCap = StrokeCap.round);
      }
    }
    // Muzzle.
    final muzzleW = headR * (0.62 + b.muzzle * .62);
    final muzzleC = headC + Offset(orbit * 6, headR * .42);
    c.drawOval(
        Rect.fromCenter(
            center: muzzleC, width: muzzleW, height: headR * .78),
        p(b.pattern == 3 ? b.fur2.withValues(alpha: .55) : b.cream));
    // Nose + mouth.
    final chew = pose == _Pose.eat ? sin(t * 13) * 3.4 * u : 0.0;
    final noseC = muzzleC + Offset(0, -headR * .16 + chew * .4);
    c.drawOval(
        Rect.fromCenter(
            center: noseC,
            width: headR * (b.cat ? .3 : .42),
            height: headR * .28),
        p(b.cat ? const Color(0xFFE58AA5) : const Color(0xFF33261F)));
    c.drawCircle(noseC + Offset(-headR * .08, -headR * .05), headR * .06,
        p(Colors.white.withValues(alpha: .55)));
    final mouth = Paint()
      ..color = const Color(0xFF6B4A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * u
      ..strokeCap = StrokeCap.round;
    if (pose == _Pose.eat) {
      c.drawOval(
          Rect.fromCenter(
              center: muzzleC + Offset(0, headR * .2 + chew),
              width: headR * .34,
              height: headR * .26),
          p(const Color(0xFF8A4A4A)));
    } else if (pose == _Pose.hungry || pose == _Pose.tired) {
      c.drawArc(
          Rect.fromCenter(
              center: muzzleC + Offset(0, headR * .34),
              width: headR * .44,
              height: headR * .3),
          pi * 1.15,
          pi * .7,
          false,
          mouth);
    } else {
      c.drawArc(
          Rect.fromCenter(
              center: muzzleC + Offset(-headR * .14, headR * .02),
              width: headR * .34,
              height: headR * .3),
          .15,
          pi * .75,
          false,
          mouth);
      c.drawArc(
          Rect.fromCenter(
              center: muzzleC + Offset(headR * .14, headR * .02),
              width: headR * .34,
              height: headR * .3),
          pi * .1,
          pi * .75,
          false,
          mouth);
      if (!b.cat && (pose == _Pose.play || pose == _Pose.sit)) {
        // Happy tongue.
        c.drawOval(
            Rect.fromCenter(
                center: muzzleC + Offset(0, headR * .34),
                width: headR * .3,
                height: headR * .4),
            p(const Color(0xFFF28BA8)));
        c.drawLine(muzzleC + Offset(0, headR * .2),
            muzzleC + Offset(0, headR * .48),
            Paint()
              ..color = const Color(0xFFD96B8A)
              ..strokeWidth = 2 * u);
      }
    }
    // Eyes.
    final gaze = sin(t * .55) * headR * .07 + orbit * headR * .12;
    for (final side in [-1, 1]) {
      final eyeC =
          headC + Offset(side * headR * .38 + gaze, -headR * .14);
      if (blink || pose == _Pose.groom) {
        c.drawArc(
            Rect.fromCenter(
                center: eyeC, width: headR * .34, height: headR * .22),
            .15,
            pi * .8,
            false,
            Paint()
              ..color = const Color(0xFF33261F)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.4 * u
              ..strokeCap = StrokeCap.round);
      } else {
        final sad = pose == _Pose.hungry || pose == _Pose.tired;
        c.drawOval(
            Rect.fromCenter(
                center: eyeC,
                width: headR * .3,
                height: headR * (sad ? .34 : .4)),
            p(Colors.white));
        c.drawCircle(eyeC, headR * .145, p(b.eye));
        c.drawCircle(eyeC, headR * .075, p(const Color(0xFF241A14)));
        c.drawCircle(eyeC + Offset(-headR * .05, -headR * .06),
            headR * .045, p(Colors.white));
        if (sad) {
          c.drawLine(
              eyeC + Offset(-side * headR * .16, -headR * .3),
              eyeC + Offset(side * headR * .16, -headR * .18),
              Paint()
                ..color = shade(b.fur, .35)
                ..strokeWidth = 3.6 * u
                ..strokeCap = StrokeCap.round);
        }
      }
    }
    // Whiskers for cats.
    if (b.cat) {
      final w = Paint()
        ..color = Colors.white.withValues(alpha: .75)
        ..strokeWidth = 1.7 * u
        ..strokeCap = StrokeCap.round;
      for (final side in [-1, 1]) {
        for (var i = 0; i < 3; i++) {
          final y = muzzleC.dy - headR * .05 + i * headR * .13;
          c.drawLine(Offset(muzzleC.dx + side * muzzleW * .3, y),
              Offset(muzzleC.dx + side * muzzleW * .95, y + (i - 1) * 5 * u),
              w);
        }
      }
    }
    // Neck clothes: bowtie / golden collar.
    final neck = worn['neck'];
    if (neck != null) {
      final nc = Offset(cx, bodyC.dy - bodyH * .42 + bounce);
      if (neck.$1.name == 'پاپیون') {
        for (final side in [-1, 1]) {
          c.drawPath(
              Path()
                ..moveTo(nc.dx, nc.dy)
                ..lineTo(nc.dx + side * 34 * u, nc.dy - 17 * u)
                ..lineTo(nc.dx + side * 34 * u, nc.dy + 17 * u)
                ..close(),
              p(neck.$2));
        }
        c.drawCircle(nc, 9 * u, p(shade(neck.$2, .2)));
      } else {
        c.drawArc(
            Rect.fromCenter(center: nc, width: bodyW * .62, height: 54 * u),
            .25,
            pi * .5,
            false,
            Paint()
              ..color = neck.$2
              ..style = PaintingStyle.stroke
              ..strokeWidth = 11 * u);
        c.drawCircle(nc + Offset(0, 27 * u), 9 * u, p(neck.$2));
      }
    }
    // Head clothes: knit hat / crown.
    final headCloth = worn['head'];
    if (headCloth != null) {
      if (headCloth.$1.name == 'تاج') {
        final base = headC + Offset(0, -headR * .86);
        c.drawPath(
            Path()
              ..moveTo(base.dx - 34 * u, base.dy + 16 * u)
              ..lineTo(base.dx - 34 * u, base.dy - 18 * u)
              ..lineTo(base.dx - 16 * u, base.dy + 2 * u)
              ..lineTo(base.dx, base.dy - 28 * u)
              ..lineTo(base.dx + 16 * u, base.dy + 2 * u)
              ..lineTo(base.dx + 34 * u, base.dy - 18 * u)
              ..lineTo(base.dx + 34 * u, base.dy + 16 * u)
              ..close(),
            p(headCloth.$2));
        for (final dx in [-20.0, 0.0, 20.0]) {
          c.drawCircle(base + Offset(dx * u, 6 * u), 5 * u,
              p(const Color(0xFFE5484D)));
        }
      } else {
        c.drawArc(Rect.fromCircle(center: headC, radius: headR * 1.0), pi,
            pi, true, p(headCloth.$2));
        c.drawRRect(
            RRect.fromRectAndRadius(
                Rect.fromCenter(
                    center: headC + Offset(0, -headR * .52),
                    width: headR * 1.9,
                    height: headR * .34),
                Radius.circular(12 * u)),
            p(shade(headCloth.$2, .12)));
        c.drawCircle(headC + Offset(0, -headR * 1.12), headR * .22,
            p(Colors.white));
      }
    }
    // Sunglasses.
    final glasses = worn['eyes'];
    if (glasses != null) {
      for (final side in [-1, 1]) {
        c.drawOval(
            Rect.fromCenter(
                center: headC + Offset(side * headR * .38, -headR * .14),
                width: headR * .58,
                height: headR * .48),
            p(glasses.$2.withValues(alpha: .92)));
        c.drawLine(
            headC + Offset(side * headR * .62, -headR * .24),
            headC + Offset(side * headR * .98, -headR * .34),
            Paint()
              ..color = glasses.$2
              ..strokeWidth = 5 * u);
      }
      c.drawLine(headC + Offset(-headR * .12, -headR * .2),
          headC + Offset(headR * .12, -headR * .2),
          Paint()
            ..color = glasses.$2
            ..strokeWidth = 5 * u);
    }
    // Sleeping blanket + Zzz.
    if (sleep) {
      c.drawOval(
          Rect.fromCenter(
              center: bodyC + Offset(bodyW * .08, bodyH * .16),
              width: bodyW * .96,
              height: bodyH * .8),
          p(const Color(0xFFA8B8A0).withValues(alpha: .92)));
      final tp = TextPainter(
        text: const TextSpan(
            text: 'Z z z',
            style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: Color(0xFF8A9AB5))),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(c, headC + Offset(headR * .7, -headR * 1.25 + sin(t * 1.6) * 4));
    }
  }

  @override
  bool shouldRepaint(_AnimalPainter o) => true;
}
