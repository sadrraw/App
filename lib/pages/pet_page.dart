// «پت مشترک» — the living shared pet page of «لاویک».
//
// The two extra SDK imports (ImageFilter, HapticFeedback) are required because
// material.dart does not export them; no third-party package is used.
import 'dart:async';
import 'dart:convert' show base64Decode;
import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;

import '../theme.dart';
import 'pet_photo_assets.dart';

// ───────────────────────────── helpers ─────────────────────────────

String _fa(num v) {
  const d = '۰۱۲۳۴۵۶۷۸۹';
  return v.round().toString().split('').map((c) {
    final i = int.tryParse(c);
    return i == null ? c : d[i];
  }).join();
}

extension _ColorX on Color {
  Color o(double a) => withAlpha((a.clamp(0.0, 1.0) * 255).round());
  Color mix(Color other, double t) => Color.lerp(this, other, t)!;
}

double _clamp(double v, double a, double b) => v < a ? a : (v > b ? b : v);
double _mix(double a, double b, double t) => a + (b - a) * t;
double _ease(double t) => t * t * (3 - 2 * t);

const Color _white = Color(0xFFFFFFFF);
const Color _black = Color(0xFF000000);
const Color _goldA = Color(0xFFE8C766);
const Color _goldB = Color(0xFFC9A227);
const Color _goldInk = Color(0xFF5A4310);
const Color _hungerColor = Color(0xFFF59E4C);
const Color _energyColor = Color(0xFF5B8DEF);
const Color _happyColor = Color(0xFFE66B91);

Paint _fill(Color c) => Paint()..color = c;
Paint _line(Color c, double w) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeCap = StrokeCap.round
  ..strokeJoin = StrokeJoin.round;

void _oval(Canvas c, double x, double y, double rx, double ry, Paint p) =>
    c.drawOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2), p);

void _blurOval(Canvas c, double x, double y, double rx, double ry, Color color, double blur) =>
    _oval(c, x, y, rx, ry, Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur));

Path _heartPath(Offset o, double s) => Path()
  ..moveTo(o.dx, o.dy + s * .42)
  ..cubicTo(o.dx - s * .75, o.dy - s * .08, o.dx - s * .42, o.dy - s * .62, o.dx, o.dy - s * .2)
  ..cubicTo(o.dx + s * .42, o.dy - s * .62, o.dx + s * .75, o.dy - s * .08, o.dx, o.dy + s * .42)
  ..close();

/// Real sounds connect here later (no audio assets or plugins in the demo).
class PetSound {
  const PetSound();
  void happy() {}
  void eat() {}
  void play() {}
  void sleep() {}
  void buy() {}
  void wake() {}
}

void _haptic(int level) {
  try {
    final f = level == 0
        ? HapticFeedback.selectionClick()
        : level == 1
            ? HapticFeedback.lightImpact()
            : HapticFeedback.mediumImpact();
    f.catchError((Object _) {});
  } catch (_) {}
}

// ───────────────────────────── catalogue ─────────────────────────────

enum Species { dog, cat }

enum _Ears { floppy, round, pointed, big, tiny, folded, curly, cat, catBig, tufted }

enum _Tail { feather, curl, stub, plume, pom, thin, bushy, thick }

enum _Mark { golden, chow, husky, corgi, samoyed, pom, shihtzu, poodle, persian, britGold, fold, british, ragdoll, siamese, maine, bengal }

class Breed {
  const Breed({
    required this.id,
    required this.name,
    required this.species,
    required this.mark,
    required this.base,
    required this.light,
    required this.dark,
    required this.eye,
    required this.ears,
    required this.tail,
    this.locked = false,
    this.fluff = .25,
    this.muzzle = .5,
    this.leg = 1,
    this.body = 1,
    this.long = 1,
    this.size = 1,
    this.earSize = 1,
    this.eyeSize = 1,
    this.photoPath,
  });
  final String id, name;
  final Species species;
  final _Mark mark;
  final Color base, light, dark, eye;
  final _Ears ears;
  final _Tail tail;
  final bool locked;
  final double fluff, muzzle, leg, body, long, size, earSize, eyeSize;

  /// Future photo asset per breed; unused while the animal is code-drawn.
  final String? photoPath;
  bool get isCat => species == Species.cat;
}

const List<Breed> _breeds = [
  Breed(id: 'golden', name: 'گلدن رتریور', species: Species.dog, mark: _Mark.golden, base: Color(0xFFD9A45B), light: Color(0xFFF2DFC0), dark: Color(0xFFB97F35), eye: Color(0xFF4A2A14), ears: _Ears.floppy, tail: _Tail.feather, fluff: .3, muzzle: .55),
  Breed(id: 'chow', name: 'چاوچاو خرسی', species: Species.dog, mark: _Mark.chow, base: Color(0xFFF4E8D4), light: Color(0xFFFFF8EC), dark: Color(0xFFC29F70), eye: Color(0xFF2B1B12), ears: _Ears.round, tail: _Tail.curl, locked: true, fluff: 1, muzzle: .2, leg: .72, body: 1.25, size: 1.02, earSize: .8),
  Breed(id: 'husky', name: 'هاسکی', species: Species.dog, mark: _Mark.husky, base: Color(0xFF8A93A3), light: Color(0xFFF5F7FA), dark: Color(0xFF4C5464), eye: Color(0xFF6EC1E4), ears: _Ears.pointed, tail: _Tail.curl, fluff: .35, muzzle: .75, leg: 1.18, body: .94),
  Breed(id: 'corgi', name: 'کورگی', species: Species.dog, mark: _Mark.corgi, base: Color(0xFFD98E4A), light: Color(0xFFFFF9F0), dark: Color(0xFFAC6528), eye: Color(0xFF2E1B10), ears: _Ears.big, tail: _Tail.stub, fluff: .2, muzzle: .6, leg: .4, body: 1.08, long: 1.4, earSize: 1.45),
  Breed(id: 'samoyed', name: 'ساموید', species: Species.dog, mark: _Mark.samoyed, base: Color(0xFFFFFFFF), light: Color(0xFFFFFFFF), dark: Color(0xFFD3D9E6), eye: Color(0xFF2A1E1A), ears: _Ears.pointed, tail: _Tail.plume, locked: true, fluff: 1, muzzle: .5, body: 1.14, size: 1.03, earSize: .86),
  Breed(id: 'pom', name: 'پامرانین', species: Species.dog, mark: _Mark.pom, base: Color(0xFFE09A4E), light: Color(0xFFFBE3C2), dark: Color(0xFFB86F2A), eye: Color(0xFF22130B), ears: _Ears.pointed, tail: _Tail.plume, fluff: .92, muzzle: .25, leg: .55, body: 1.22, size: .8, earSize: .62),
  Breed(id: 'shihtzu', name: 'شیتزو', species: Species.dog, mark: _Mark.shihtzu, base: Color(0xFFEFE0C8), light: Color(0xFFFFF7E9), dark: Color(0xFFC8A075), eye: Color(0xFF1D100A), ears: _Ears.floppy, tail: _Tail.plume, fluff: .65, muzzle: .05, leg: .55, body: 1.08, size: .85, eyeSize: 1.2),
  Breed(id: 'poodle', name: 'پودل', species: Species.dog, mark: _Mark.poodle, base: Color(0xFFF1E3CC), light: Color(0xFFFCF6EC), dark: Color(0xFFD3BC98), eye: Color(0xFF2A1A10), ears: _Ears.curly, tail: _Tail.pom, fluff: .55, muzzle: .9, leg: 1.28, body: .8, size: .93),
  Breed(id: 'persian', name: 'پرشین', species: Species.cat, mark: _Mark.persian, base: Color(0xFFF7F3EC), light: Color(0xFFFFFFFF), dark: Color(0xFFC6BAA8), eye: Color(0xFFC97B2D), ears: _Ears.tiny, tail: _Tail.bushy, fluff: 1, muzzle: 0, leg: .68, body: 1.2, size: .96, earSize: .65),
  Breed(id: 'britgold', name: 'بریتیش گلدن', species: Species.cat, mark: _Mark.britGold, base: Color(0xFFD9A94E), light: Color(0xFFF8E6BE), dark: Color(0xFFAA7A28), eye: Color(0xFF2E9E6B), ears: _Ears.cat, tail: _Tail.bushy, locked: true, fluff: .9, muzzle: .15, leg: .75, body: 1.16, eyeSize: 1.36),
  Breed(id: 'fold', name: 'اسکاتیش فولد', species: Species.cat, mark: _Mark.fold, base: Color(0xFF9AA3AD), light: Color(0xFFD5DAE0), dark: Color(0xFF6F7883), eye: Color(0xFFD99A2B), ears: _Ears.folded, tail: _Tail.thick, fluff: .35, muzzle: .1, leg: .8, size: .95, eyeSize: 1.18),
  Breed(id: 'british', name: 'بریتیش', species: Species.cat, mark: _Mark.british, base: Color(0xFF7E8CA3), light: Color(0xFFB4BFD0), dark: Color(0xFF586479), eye: Color(0xFFD9822B), ears: _Ears.cat, tail: _Tail.thick, fluff: .14, muzzle: .1, leg: .78, body: 1.18, earSize: .78),
  Breed(id: 'ragdoll', name: 'رگدال چشم‌آبی', species: Species.cat, mark: _Mark.ragdoll, base: Color(0xFFF3E9DA), light: Color(0xFFFFFCF6), dark: Color(0xFFB98A5E), eye: Color(0xFF3E7CD9), ears: _Ears.cat, tail: _Tail.bushy, locked: true, fluff: .85, muzzle: .15, body: 1.14, size: 1.08, eyeSize: 1.2),
  Breed(id: 'siamese', name: 'سیامی', species: Species.cat, mark: _Mark.siamese, base: Color(0xFFEFE3D0), light: Color(0xFFFBF5EA), dark: Color(0xFF5A4030), eye: Color(0xFF3F86D6), ears: _Ears.catBig, tail: _Tail.thin, fluff: .04, muzzle: .35, leg: 1.2, body: .74, size: .92, earSize: 1.35),
  Breed(id: 'maine', name: 'مین‌کون', species: Species.cat, mark: _Mark.maine, base: Color(0xFF9A7350), light: Color(0xFFE5D2B8), dark: Color(0xFF53381F), eye: Color(0xFFA8A83A), ears: _Ears.tufted, tail: _Tail.bushy, fluff: .75, muzzle: .5, leg: 1.05, body: 1.08, size: 1.15, earSize: 1.12),
  Breed(id: 'bengal', name: 'بنگال', species: Species.cat, mark: _Mark.bengal, base: Color(0xFFD9A85C), light: Color(0xFFFBEFD8), dark: Color(0xFF5B3A1C), eye: Color(0xFF86A83A), ears: _Ears.cat, tail: _Tail.thick, fluff: .06, muzzle: .35, leg: 1.12, body: .9, earSize: .82),
];

Breed _breedById(String id) => _breeds.firstWhere((b) => b.id == id, orElse: () => _breeds.first);

enum _Slot { body, neck, head, eyes, paws }

class _Cloth {
  const _Cloth(this.id, this.name, this.slot, this.price, this.colors, {this.locked = false});
  final String id, name;
  final _Slot slot;
  final int price;
  final List<Color> colors;
  final bool locked;
}

const List<String> _colorLabels = ['رنگ اول', 'رنگ دوم', 'رنگ سوم', 'رنگ چهارم', 'رنگ پنجم'];

const List<_Cloth> _clothes = [
  _Cloth('hoodie', 'هودی', _Slot.body, 85, [Color(0xFF7D8B4E), Color(0xFFEBDDC0), Color(0xFF4F7FC4), Color(0xFF34333A), Color(0xFFEDB4C2)]),
  _Cloth('jacket', 'کاپشن جین', _Slot.body, 120, [Color(0xFF4E6E96), Color(0xFF8FB0D4), Color(0xFF35363D)]),
  _Cloth('dress', 'لباس مجلسی', _Slot.body, 0, [Color(0xFFE9CF8E), Color(0xFFEFA8BF), Color(0xFFFBF7F0)], locked: true),
  _Cloth('bow', 'پاپیون', _Slot.neck, 40, [Color(0xFFC8323C), Color(0xFF27345C), Color(0xFF26242A), Color(0xFFD4AC3A)]),
  _Cloth('collar', 'قلاده طلایی', _Slot.neck, 0, [Color(0xFFD9B13B), Color(0xFFD99A8B)], locked: true),
  _Cloth('beanie', 'کلاه بافت', _Slot.head, 65, [Color(0xFFE8D9BC), Color(0xFF6F8F62), Color(0xFF5481BE), Color(0xFF8B5E42)]),
  _Cloth('crown', 'تاج', _Slot.head, 0, [Color(0xFFE2B93B), Color(0xFFC4CBD6)], locked: true),
  _Cloth('glasses', 'عینک آفتابی', _Slot.eyes, 75, [Color(0xFF1F1D22), Color(0xFF6A4128), Color(0xFFE3CFA8), Color(0xFF2F5FA8)]),
  _Cloth('shoes', 'کفش', _Slot.paws, 90, [Color(0xFFF7F5F2), Color(0xFFEFB6C6), Color(0xFF4F7FC4), Color(0xFF8C8C93)]),
];

_Cloth _clothById(String id) => _clothes.firstWhere((c) => c.id == id);

enum _FoodKind { kibble, treat, chicken, fish, steak, special }

class _Food {
  const _Food(this.kind, this.name, this.price, this.hunger, this.happy, {this.locked = false});
  final _FoodKind kind;
  final String name;
  final int price, hunger, happy;
  final bool locked;
}

const List<_Food> _foods = [
  _Food(_FoodKind.kibble, 'غذای خشک', 10, 22, 2),
  _Food(_FoodKind.treat, 'تشویقی', 15, 14, 8),
  _Food(_FoodKind.chicken, 'مرغ پخته', 20, 38, 5),
  _Food(_FoodKind.fish, 'ماهی', 25, 45, 6),
  _Food(_FoodKind.steak, 'استیک', 35, 60, 10),
  _Food(_FoodKind.special, 'غذای ویژه', 0, 0, 0, locked: true),
];

// ───────────────────────────── state model ─────────────────────────────

/// The single source of truth for the shared pet.
/// Backend later: sync this map between the two partners (shared state),
/// apply real decay from lastSeenAt, verify premium ownership server-side,
/// and run the 3–4 day death check on lastCareAt.
class PetState {
  PetState({required this.breedId, required this.species, required this.name, this.hearts = 240})
      : createdAt = DateTime.now(),
        lastSeenAt = DateTime.now();

  String breedId, species, name;
  int growthStage = 0; // 0 baby, 1 young, 2 adult
  int ageWeeks = 3;
  int careActionCount = 0;
  double hunger = 78, energy = 65, happiness = 82;
  int hearts;
  Set<String> ownedItems = <String>{}; // "itemId:colourIndex"
  Map<String, String> wornBySlot = <String, String>{}; // slot → "itemId:colourIndex"
  int sharedCareToday = 3, sharedCareGoal = 5;
  Map<String, DateTime> lastCareAt = <String, DateTime>{};
  DateTime lastSeenAt, createdAt;

  Breed get breed => _breedById(breedId);

  void addStats({double hunger = 0, double energy = 0, double happiness = 0}) {
    this.hunger = _clamp(this.hunger + hunger, 0, 100);
    this.energy = _clamp(this.energy + energy, 0, 100);
    this.happiness = _clamp(this.happiness + happiness, 0, 100);
  }

  bool spend(int amount) {
    if (amount < 0 || hearts < amount) return false;
    hearts -= amount;
    return true;
  }

  /// Records a completed care action. Returns true when the pet grew a stage.
  bool care(String type) {
    // Backend: the 3–4 day neglect/death check reads these timestamps.
    // The demo never kills the pet; at zero it only looks sad and recovers.
    lastCareAt[type] = DateTime.now();
    careActionCount++;
    final stage = math.min(2, careActionCount ~/ 8);
    final grew = stage > growthStage;
    if (grew) growthStage = stage;
    if (growthStage == 0) {
      ageWeeks = 3 + careActionCount ~/ 3;
    } else if (growthStage == 1) {
      ageWeeks = 9 + (careActionCount - 8) ~/ 2;
    } else {
      ageWeeks = 35 + math.max(0, careActionCount - 16) * 2;
    }
    return grew;
  }

  String get ageText {
    if (growthStage == 0) return '${_fa(ageWeeks)} هفته';
    final months = (ageWeeks / 4.345).floor();
    if (months >= 12) return '${_fa(months ~/ 12)} ساله';
    return '${_fa(math.max(1, months))} ماهه';
  }

  Map<String, dynamic> toMap() => {
        'breedId': breedId,
        'species': species,
        'name': name,
        'growthStage': growthStage,
        'ageWeeks': ageWeeks,
        'careActionCount': careActionCount,
        'hunger': hunger,
        'energy': energy,
        'happiness': happiness,
        'hearts': hearts,
        'ownedItems': ownedItems.toList(),
        'wornBySlot': Map<String, String>.of(wornBySlot),
        'sharedCareToday': sharedCareToday,
        'sharedCareGoal': sharedCareGoal,
        'lastCareAt': lastCareAt.map((k, v) => MapEntry(k, v.toIso8601String())),
        'lastSeenAt': lastSeenAt.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
      };

  static PetState fromMap(Map<String, dynamic> m) {
    final s = PetState(breedId: m['breedId'] as String, species: m['species'] as String, name: m['name'] as String, hearts: m['hearts'] as int);
    s.growthStage = m['growthStage'] as int;
    s.ageWeeks = m['ageWeeks'] as int;
    s.careActionCount = m['careActionCount'] as int;
    s.hunger = (m['hunger'] as num).toDouble();
    s.energy = (m['energy'] as num).toDouble();
    s.happiness = (m['happiness'] as num).toDouble();
    s.ownedItems = Set<String>.from(m['ownedItems'] as List);
    s.wornBySlot = Map<String, String>.from(m['wornBySlot'] as Map);
    s.sharedCareToday = m['sharedCareToday'] as int;
    s.sharedCareGoal = m['sharedCareGoal'] as int;
    s.lastCareAt = (m['lastCareAt'] as Map).map((k, v) => MapEntry(k as String, DateTime.parse(v as String)));
    s.lastSeenAt = DateTime.parse(m['lastSeenAt'] as String);
    s.createdAt = DateTime.parse(m['createdAt'] as String);
    return s;
  }
}

// ───────────────────────────── day / night ─────────────────────────────

class _Light {
  const _Light(this.skyTop, this.skyBottom, this.tint, this.wash, this.washA, this.lamp, this.night, this.shadow);
  final Color skyTop, skyBottom, tint, wash;
  final double washA, lamp, night, shadow;

  static _Light lerp(_Light a, _Light b, double t) => _Light(
        a.skyTop.mix(b.skyTop, t),
        a.skyBottom.mix(b.skyBottom, t),
        a.tint.mix(b.tint, t),
        a.wash.mix(b.wash, t),
        _mix(a.washA, b.washA, t),
        _mix(a.lamp, b.lamp, t),
        _mix(a.night, b.night, t),
        _mix(a.shadow, b.shadow, t),
      );

  static const dawn = _Light(Color(0xFFAFC3DD), Color(0xFFF6DFB4), Color(0xFFDDDDE8), Color(0xFFF6DDA6), .20, .45, 0, 1.3);
  static const morning = _Light(Color(0xFF9CCBEF), Color(0xFFE6F4FB), Color(0xFFFFFDF8), Color(0xFFFFF4D6), .28, .12, 0, 1);
  static const midday = _Light(Color(0xFF86BEEE), Color(0xFFDDF0FC), Color(0xFFFBFDFF), Color(0xFFF4F9FF), .30, .05, 0, .8);
  static const evening = _Light(Color(0xFF9DB7DA), Color(0xFFFFD596), Color(0xFFFFEBD2), Color(0xFFFFC46B), .34, .3, 0, 1.7);
  static const dusk = _Light(Color(0xFF26345F), Color(0xFF7A6590), Color(0xFFBFA18C), Color(0xFFE8A45C), .10, .9, .7, 1.2);
  static const midnight = _Light(Color(0xFF0E1533), Color(0xFF27355F), Color(0xFF8D96B8), Color(0xFF9DB4E8), .08, .8, 1, .9);
  static const sleepy = _Light(Color(0xFF2B2F57), Color(0xFF6B5270), Color(0xFFA88C86), Color(0xFFE0A065), .07, .75, .8, 1);

  static _Light at(DateTime now) {
    final h = now.hour + now.minute / 60.0;
    const keys = <(double, _Light)>[
      (0, midnight), (4.5, midnight), (5.5, dawn), (6.5, dawn), (7.5, morning), (10.5, morning), (11.5, midday),
      (15.5, midday), (16.5, evening), (18.5, evening), (19.5, dusk), (21.5, dusk), (22.5, midnight), (24, midnight),
    ];
    for (var i = 0; i < keys.length - 1; i++) {
      if (h >= keys[i].$1 && h <= keys[i + 1].$1) {
        return lerp(keys[i].$2, keys[i + 1].$2, _ease((h - keys[i].$1) / (keys[i + 1].$1 - keys[i].$1)));
      }
    }
    return midnight;
  }
}

// ───────────────────────────── pose ─────────────────────────────

class _Pose {
  double stand = 0, lie = 0, curl = 0, headDown = 0, headTurn = 0, headTilt = 0;
  double earDroop = 0, eyeOpen = 1, happyEyes = 0, pupil = 1, mouth = 0, tongue = 0;
  double bow = 0, scratch = 0, lick = 0, lean = 0, headLow = 0;

  void approach(_Pose t, double k) {
    stand = _mix(stand, t.stand, k);
    lie = _mix(lie, t.lie, k);
    curl = _mix(curl, t.curl, k);
    headDown = _mix(headDown, t.headDown, k);
    headTurn = _mix(headTurn, t.headTurn, k);
    headTilt = _mix(headTilt, t.headTilt, k);
    earDroop = _mix(earDroop, t.earDroop, k);
    eyeOpen = _mix(eyeOpen, t.eyeOpen, k);
    happyEyes = _mix(happyEyes, t.happyEyes, k);
    pupil = _mix(pupil, t.pupil, k);
    mouth = _mix(mouth, t.mouth, k);
    tongue = _mix(tongue, t.tongue, k);
    bow = _mix(bow, t.bow, k);
    scratch = _mix(scratch, t.scratch, k);
    lick = _mix(lick, t.lick, k);
    lean = _mix(lean, t.lean, k);
    headLow = _mix(headLow, t.headLow, k);
  }
}

/// Fast-changing animation values (not blended).
class _Anim {
  double breath = 0, blink = 0, earL = 0, earR = 0, tail = 0, walk = 0, walkAmp = 0;
  double gazeX = 0, gazeY = 0, chew = 0, paw = 0, sway = 0;
  double facing = 1;
}

// ───────────────────────────── animal painter ─────────────────────────────

final List<Offset> _furSeeds = () {
  final r = math.Random(7);
  return List.generate(220, (_) {
    final a = r.nextDouble() * math.pi * 2, d = math.sqrt(r.nextDouble());
    return Offset(math.cos(a) * d, math.sin(a) * d);
  });
}();

/// Parametric animal. Origin = ground point between the paws; units ≈ px of a
/// medium adult. The same painter renders cards, avatar and the living pet.
class _PetArt {
  _PetArt(this.c, this.b, this.g, this.p, this.a, this.worn);
  final Canvas c;
  final Breed b;
  final double g; // growth .55 → 1
  final _Pose p;
  final _Anim a;
  final Map<_Slot, (String, int)> worn;

  double get young => _clamp((1 - g) / .45, 0, 1);
  double get headR => (b.isCat ? 66.0 : 68.0) * (1 + young * .2) * (b.mark == _Mark.pom ? 1.04 : 1);
  double get bw => b.body * (1 + young * .1);
  double get leg => b.leg * (1 - young * .18);
  Color get shade => b.dark.mix(const Color(0xFF3A2418), b.mark == _Mark.samoyed ? 0 : .12);

  Color? _wornColor(_Slot s) {
    final w = worn[s];
    return w == null ? null : _clothById(w.$1).colors[w.$2];
  }

  // Fluffy silhouette: scalloped outline for fluffy coats, smooth for short ones.
  Path blob(double x, double y, double rx, double ry, [double fluff = -1]) {
    final f = fluff < 0 ? b.fluff : fluff;
    if (f < .18) return Path()..addOval(Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2));
    final n = math.max(12, ((rx + ry) / 9).round());
    final bump = f * 7.5;
    final path = Path();
    for (var i = 0; i <= n; i++) {
      final t = i / n * math.pi * 2;
      final px = x + math.cos(t) * rx * .97, py = y + math.sin(t) * ry * .97;
      if (i == 0) {
        path.moveTo(px, py);
      } else {
        final m = (i - .5) / n * math.pi * 2;
        path.quadraticBezierTo(x + math.cos(m) * (rx + bump), y + math.sin(m) * (ry + bump), px, py);
      }
    }
    return path..close();
  }

  void furMass(double x, double y, double rx, double ry, Color col, {double fluff = -1, int strokes = 46, bool shadeIt = true}) {
    final path = blob(x, y, rx, ry, fluff);
    final rect = Rect.fromCenter(center: Offset(x, y), width: rx * 2.2, height: ry * 2.2);
    if (shadeIt) {
      c.drawPath(
          path,
          Paint()
            ..shader = RadialGradient(
              center: const Alignment(-.35, -.45),
              radius: .85,
              colors: [col.mix(_white, .22), col, col.mix(shade, .48)],
              stops: const [0, .55, 1],
            ).createShader(rect));
    } else {
      c.drawPath(path, _fill(col));
    }
    // pale coats need a soft edge to stay readable on cream backgrounds
    if (shadeIt && col.computeLuminance() > .62) c.drawPath(path, _line(const Color(0xFF9A7F66).o(.26), 1.3));
    final curly = b.mark == _Mark.poodle;
    final len = curly ? 0.0 : 5 + b.fluff * 10 + (b.mark == _Mark.shihtzu ? 8 : 0);
    final hi = _line(col.mix(_white, .6).o(.5), 1.5);
    final lo = _line(col.mix(shade, .6).o(.34), 1.4);
    final start = (x.abs() * 3 + y.abs()).round() % 70;
    final count = curly ? strokes + 24 : strokes;
    for (var i = 0; i < count; i++) {
      final s = _furSeeds[(start + i) % _furSeeds.length];
      final px = x + s.dx * rx * .94, py = y + s.dy * ry * .94;
      final paint = (s.dx + s.dy < -.1) ? hi : (i.isEven ? lo : hi);
      if (curly) {
        c.drawArc(Rect.fromCircle(center: Offset(px, py), radius: 4.2), s.dx * 5, 4.4, false, paint);
      } else {
        c.drawLine(Offset(px, py), Offset(px + s.dx * len * .7, py + len * (.55 + s.dy * .35)), paint);
      }
    }
    if (curly) {
      final n = ((rx + ry) / 7).round();
      for (var i = 0; i < n; i++) {
        final t = i / n * math.pi * 2;
        final o = Offset(x + math.cos(t) * rx * .94, y + math.sin(t) * ry * .94);
        c.drawCircle(o, 6, _fill(col.mix(shade, t > 0 && t < math.pi ? .18 : 0)));
        c.drawArc(Rect.fromCircle(center: o, radius: 3.5), t, 4.2, false, lo);
      }
    }
  }

  void spots(Rect r, int n, {bool stripes = false}) {
    for (var i = 0; i < n; i++) {
      final s = _furSeeds[(i * 13 + 5) % _furSeeds.length];
      final o = Offset(r.center.dx + s.dx * r.width * .44, r.center.dy + s.dy * r.height * .44);
      if (stripes) {
        final side = o.dx < r.center.dx ? -1.0 : 1.0;
        final from = Offset(r.center.dx + side * r.width * .47, o.dy);
        c.drawPath(
            Path()
              ..moveTo(from.dx, from.dy)
              ..quadraticBezierTo(from.dx - side * r.width * .1, o.dy + 8, from.dx - side * r.width * .24, o.dy + 4),
            _line(b.dark.o(.6), 6));
      } else {
        c.drawCircle(o, 6.5, _fill(const Color(0xFFB0763A).o(.75)));
        c.drawArc(Rect.fromCircle(center: o, radius: 7), s.dx * 4, 4.3, false, _line(b.dark.o(.85), 3.4));
      }
    }
  }

  void coatMarks(Rect r) {
    if (b.mark == _Mark.bengal) spots(r, 14);
    if (b.mark == _Mark.maine) spots(r, 8, stripes: true);
  }

  Color get legColor => b.mark == _Mark.corgi || b.mark == _Mark.husky ? b.light : (b.mark == _Mark.siamese ? b.dark : b.base);
  Color get pawColor => b.mark == _Mark.ragdoll ? b.light : (b.mark == _Mark.golden || b.mark == _Mark.bengal ? b.base.mix(b.light, .35) : legColor);

  void limb(Offset from, Offset to, double w, Color col) {
    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo((from.dx + to.dx) / 2 + (from.dx - to.dx) * .08, (from.dy + to.dy) / 2, to.dx, to.dy);
    c.drawPath(path, _line(shade.o(.28), w + 3.5));
    c.drawPath(path, _line(col, w));
    c.drawPath(path.shift(Offset(-w * .17, 0)), _line(col.mix(_white, .28).o(.55), w * .34));
    if (b.fluff > .5) {
      for (var i = 1; i < 5; i++) {
        final o = Offset.lerp(from, to, i / 5)!;
        c.drawCircle(o + Offset(-w * .38, 0), w * .2, _fill(col));
        c.drawCircle(o + Offset(w * .38, 3), w * .2, _fill(col.mix(shade, .12)));
      }
    }
    if (b.mark == _Mark.maine || b.mark == _Mark.bengal) {
      for (var i = 1; i < 4; i++) {
        final o = Offset.lerp(from, to, i / 4.2)!;
        c.drawLine(o + Offset(-w * .4, -1), o + Offset(w * .4, 2), _line(b.dark.o(.55), 3.5));
      }
    }
  }

  void paw(double x, double y, [double s = 1]) {
    final rx = 20.0 * s * (b.isCat ? .9 : 1) * (b.body < .85 ? .88 : 1), ry = 11.5 * s;
    _oval(c, x, y + 1.5, rx + 1, ry, _fill(shade.o(.3)));
    _oval(c, x, y, rx, ry, _fill(pawColor));
    _oval(c, x - rx * .2, y - ry * .25, rx * .55, ry * .4, _fill(_white.o(.25)));
    for (final dx in [-.38, 0.0, .38]) {
      c.drawLine(Offset(x + rx * dx, y + ry * .15), Offset(x + rx * dx * 1.08, y + ry * .8), _line(shade.o(.55), 1.6));
    }
    final shoe = _wornColor(_Slot.paws);
    if (shoe != null) {
      final body = Path()..addRRect(RRect.fromRectAndCorners(Rect.fromCenter(center: Offset(x, y - 2), width: rx * 2.25, height: ry * 2.1), topLeft: const Radius.circular(12), topRight: const Radius.circular(12), bottomLeft: const Radius.circular(7), bottomRight: const Radius.circular(7)));
      c.drawPath(body, _fill(shoe));
      c.drawPath(body, _line(shoe.mix(_black, .3), 1.5));
      c.drawLine(Offset(x - rx * .9, y + ry * .65), Offset(x + rx * .9, y + ry * .65), _line(_white.o(.9), 3.5));
      for (var i = 0; i < 2; i++) {
        c.drawLine(Offset(x - 6, y - 8.0 + i * 5), Offset(x + 6, y - 6.0 + i * 5), _line(shoe.mix(_black, .42), 1.6));
      }
    }
  }

  void tail(Offset root, double dir) {
    c.save();
    c.translate(root.dx, root.dy);
    c.scale(dir, 1);
    c.rotate(a.tail);
    final col = b.mark == _Mark.siamese || b.mark == _Mark.ragdoll ? b.dark : (b.mark == _Mark.husky ? b.base : b.base);
    switch (b.tail) {
      case _Tail.stub:
        furMass(12, -6, 18, 14, b.base, strokes: 12);
      case _Tail.feather:
        final path = Path()
          ..moveTo(0, 0)
          ..quadraticBezierTo(48, 8, 70, -38);
        c.drawPath(path, _line(b.dark, 24));
        c.drawPath(path, _line(b.base, 17));
        for (var i = 1; i < 9; i++) {
          final t = i / 9;
          final o = Offset(2 * (1 - t) * t * 48 + t * t * 70, 2 * (1 - t) * t * 8 - t * t * 38);
          c.drawLine(o, o + Offset(6, 15 - t * 6), _line(b.base.mix(b.light, .5), 5));
        }
      case _Tail.curl:
      case _Tail.plume:
        final big = b.tail == _Tail.plume;
        final path = Path()
          ..moveTo(0, 0)
          ..cubicTo(52, -5, 66, -82, 20, -90);
        c.drawPath(path, _line(b.base.mix(shade, .3), big ? 36 : 28));
        c.drawPath(path, _line(b.base, big ? 30 : 22));
        // tufts along the curve so the tail reads as fur, not as a tube
        for (final m in path.computeMetrics()) {
          for (var i = 2; i <= 8; i++) {
            final at = m.getTangentForOffset(m.length * i / 9)!.position;
            furMass(at.dx, at.dy, big ? 18 : 13, big ? 17 : 12, b.base, fluff: .9, strokes: 7, shadeIt: false);
          }
        }
        furMass(30, -82, big ? 30 : 21, big ? 23 : 16, b.mark == _Mark.husky ? b.light : b.base, strokes: 20);
        furMass(44, -52, big ? 22 : 13, big ? 28 : 18, b.base, strokes: 14);
      case _Tail.pom:
        c.drawLine(Offset.zero, const Offset(40, -50), _line(b.base.mix(shade, .2), 11));
        furMass(45, -60, 21, 21, b.base, strokes: 8);
      case _Tail.thin:
      case _Tail.thick:
      case _Tail.bushy:
        final w = b.tail == _Tail.thin ? 13.0 : (b.tail == _Tail.thick ? 23.0 : 36.0);
        final path = Path()
          ..moveTo(0, 0)
          ..cubicTo(62, 14, 84, -34, 62, -78);
        c.drawPath(path, _line(shade.o(.4), w + 3));
        c.drawPath(path, _line(col, w));
        for (final m in path.computeMetrics()) {
          if (b.mark == _Mark.maine || b.mark == _Mark.bengal) {
            for (var i = 2; i < 9; i += 2) {
              final t = m.getTangentForOffset(m.length * i / 9)!;
              final n = Offset(-t.vector.dy, t.vector.dx) * w * .42;
              c.drawLine(t.position - n, t.position + n, _line(b.dark.o(.8), 6));
            }
          }
          if (b.tail == _Tail.bushy) {
            for (var i = 2; i <= 9; i++) {
              final t = m.getTangentForOffset(m.length * i / 9.2)!;
              furMass(t.position.dx, t.position.dy, w * .55, w * .5, col, fluff: .9, strokes: 8, shadeIt: false);
            }
          }
        }
        final tip = b.mark == _Mark.bengal || b.mark == _Mark.maine ? b.dark : col;
        c.drawCircle(const Offset(62, -78), w * .5, _fill(tip));
    }
    c.restore();
  }

  void paint() {
    final breathe = 1 + a.breath * .02;
    if (p.curl > .5) {
      _paintCurl(breathe);
      return;
    }
    if (p.stand > .5) {
      _paintStand(breathe);
    } else {
      _paintSit(breathe);
    }
  }

  // ── sitting / lying, facing the viewer ──
  void _paintSit(double breathe) {
    final lie = p.lie;
    final cw = 56.0 * bw;
    final top = -_mix(70 + 76 * leg, 46 + 36 * leg, lie);
    final r = headR;
    _blurOval(c, 0, 2, cw * 1.9 * math.min(b.long, 1.25), 15, _black.o(.2), 8);
    tail(Offset(cw * .9, -24), 1);

    // hind body (long breeds show their length behind)
    if (b.long > 1.1) {
      furMass(cw * 1.25, -46 - leg * 8, cw * .95, 42, b.base);
      paw(cw * 1.8, -7);
    }
    for (final s in [-1.0, 1.0]) {
      final hx = s * cw * .94;
      furMass(hx, -36 - leg * 3, 31 * bw, 30 + leg * 11, b.base.mix(shade, .1), strokes: 24);
      coatMarks(Rect.fromCenter(center: Offset(hx, -40), width: 50, height: 56));
      final scratching = s > 0 ? p.scratch : 0.0;
      final foot = Offset.lerp(Offset(s * cw * 1.12, -8), Offset(r * .98, top - r * .2 + math.sin(a.paw * 22) * 7), scratching)!;
      if (scratching > .05) limb(Offset(hx, -38), foot, 24, b.base);
      paw(foot.dx, foot.dy, 1.02);
    }

    // torso
    c.save();
    c.scale(breathe, breathe);
    final ty = (top - 8) / 2, try_ = (-top) / 2 + 2;
    furMass(0, ty, cw, try_, b.base, strokes: 70);
    final torso = blob(0, ty, cw, try_);
    c.save();
    c.clipPath(torso);
    coatMarks(Rect.fromCenter(center: Offset(0, ty), width: cw * 2, height: try_ * 2));
    c.restore();
    if (b.mark != _Mark.siamese) {
      final chest = b.mark == _Mark.poodle ? b.light : b.light.mix(b.base, b.mark == _Mark.british || b.mark == _Mark.fold ? .25 : .05);
      furMass(0, ty - 4, cw * .6, try_ * .74, chest, fluff: math.max(.3, b.fluff), strokes: 34);
    }
    _clothBody(Rect.fromCenter(center: Offset(0, ty), width: cw * 2, height: try_ * 2), torso);
    c.restore();

    // front legs
    final cloth = _wornColor(_Slot.body);
    for (final s in [-1.0, 1.0]) {
      final shoulder = Offset(s * cw * .42, _mix(top * .5, -28, lie));
      var foot = Offset(s * cw * _mix(.43, .5, lie), _mix(-8, 4, lie));
      if (s < 0 && p.lick > .02) {
        foot = Offset.lerp(foot, Offset(-r * .2, top + r * .22 + math.sin(a.paw * 9) * 5), p.lick)!;
      }
      // cats knead with alternating front paws while being stroked
      if (b.isCat && p.happyEyes > .5 && a.paw < 0) {
        foot = foot.translate(0, -math.max(0.0, math.sin(-a.paw * 7 + (s > 0 ? math.pi : 0))) * 9);
      }
      final w = (b.isCat ? 25.0 : 29.0) * (b.body < .85 ? .84 : 1);
      limb(shoulder, foot, w, legColor);
      if (cloth != null) {
        final end = Offset.lerp(shoulder, foot, .52)!;
        c.drawLine(shoulder, end, _line(cloth.mix(_black, .18), w + 9));
        c.drawLine(shoulder, end, _line(cloth, w + 6));
        c.drawCircle(end, 2.5, _fill(cloth.mix(_white, .35)));
      }
      paw(foot.dx, foot.dy, 1 + lie * .14);
    }

    // neck shadow + head
    final restY = top - r * .42 + lie * 8 + p.headLow * 24;
    final eatY = -r * .86 + a.chew * 6;
    final head = Offset(p.headTurn * 9, _mix(restY, eatY, p.headDown) + a.breath * -1.5);
    _blurOval(c, head.dx, head.dy + r * .72, r * .7, r * .24, shade.o(.34 * (1 - p.headDown)), 9);
    _neckwear(Offset(head.dx * .4, head.dy + r * .9), cw, p.headDown);
    _head(head, r);
    if (p.headDown < .5) _neckKnot(Offset(head.dx * .6, head.dy + r * .94));
  }

  // ── standing / walking / running / stretching, side view ──
  void _paintStand(double breathe) {
    final dir = a.facing;
    final rx = 74.0 * b.long * (b.body < .85 ? .95 : 1), ry = 41.0 * bw;
    final lh = 22 + 58 * leg;
    final bob = math.sin(a.walk * 2).abs() * 5 * a.walkAmp;
    final by = -(lh + ry * .62) - bob;
    final bow = p.bow;
    _blurOval(c, 0, 2, rx * 1.3, 14, _black.o(.2), 8);
    final legW = (b.isCat ? 22.0 : 26.0) * (b.body < .85 ? .84 : 1);

    void stepLeg(double x, double phase, bool far, bool front) {
      final swing = math.sin(a.walk + phase) * 17 * a.walkAmp;
      final lift = math.max(0.0, math.cos(a.walk + phase)) * 12 * a.walkAmp;
      var foot = Offset(x + swing * dir, -9 - lift - (far ? 8 : 0));
      final hip = Offset(x, by + ry * .35 + (front ? bow * 34 : 0));
      if (front && bow > 0) foot = Offset(foot.dx + dir * bow * 36, foot.dy);
      limb(hip, foot, legW, far ? legColor.mix(shade, .28) : legColor);
      paw(foot.dx + dir * 4, foot.dy, far ? .86 : .96);
    }

    stepLeg(-dir * rx * .48, math.pi, true, false);
    stepLeg(dir * rx * .7, 0, true, true);
    tail(Offset(-dir * rx * .84, by - ry * .25), -dir);

    c.save();
    c.translate(0, by);
    c.rotate(dir * bow * .26);
    c.scale(breathe, breathe);
    furMass(0, 0, rx, ry, b.base, strokes: 90);
    final torso = blob(0, 0, rx, ry);
    c.save();
    c.clipPath(torso);
    coatMarks(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: ry * 2));
    if (b.mark != _Mark.siamese) furMass(dir * rx * .25, ry * .66, rx * .72, ry * .48, b.light, strokes: 26);
    c.restore();
    _clothBody(Rect.fromCenter(center: Offset(dir * rx * .14, 0), width: rx * 1.6, height: ry * 2.05), torso);
    c.restore();

    stepLeg(-dir * rx * .66, 0, false, false);
    stepLeg(dir * rx * .48, math.pi, false, true);
    // thigh and shoulder masses join the legs to the body
    furMass(-dir * rx * .63, by + ry * .34, rx * .25, ry * .66, b.base, strokes: 14, shadeIt: false);
    furMass(dir * rx * .48, by + ry * .42 + bow * 14, rx * .18, ry * .52, b.base, strokes: 10, shadeIt: false);
    if (worn[_Slot.body] != null) {
      final col = _wornColor(_Slot.body)!;
      _oval(c, dir * rx * .48, by + ry * .42 + bow * 14, rx * .19, ry * .53, _fill(col));
    }

    final r = headR * .86;
    final head = Offset(dir * (rx * .78 + 8), by - ry * .72 - 14 * (b.isCat ? .6 : 1) + bow * 46 + p.headDown * (lh * .7) + p.headLow * 18);
    furMass(dir * rx * .66, (by + head.dy) / 2 + 6, ry * .68, ry * .8, b.base, strokes: 22);
    _neckwear(Offset(head.dx - dir * 6, head.dy + r * .86), 42, p.headDown);
    _head(head, r, turn: p.headTurn * .5 + dir * .42);
    _neckKnot(Offset(head.dx + dir * 6, head.dy + r * .94));
  }

  // ── curled asleep ──
  void _paintCurl(double breathe) {
    final r = headR * .84;
    final rx = 92.0 * math.min(b.long, 1.2) * math.min(bw, 1.14);
    _blurOval(c, 6, 0, rx * 1.35, 20, _black.o(.22), 9);
    c.save();
    c.translate(20, -54);
    c.scale(breathe, 1 + (breathe - 1) * 2);
    furMass(0, 0, rx, 56 * math.min(bw, 1.15), b.base, strokes: 90);
    c.save();
    c.clipPath(blob(0, 0, rx, 56 * math.min(bw, 1.15)));
    coatMarks(Rect.fromCenter(center: Offset.zero, width: rx * 2, height: 112));
    c.restore();
    furMass(rx * .42, 8, rx * .46, 42, b.base.mix(shade, .12), strokes: 24);
    _clothBody(const Rect.fromLTWH(-52, -54, 100, 108), blob(0, 0, rx, 56 * math.min(bw, 1.15)));
    c.restore();
    paw(-58, -10);
    paw(-18, -6, .95);
    _head(Offset(-48, -10 - r * .78 + a.breath * -2), r, turn: -.18, tilt: -.16);
    // tail wraps around the front
    if (b.tail != _Tail.stub) {
      final w = b.tail == _Tail.thin ? 13.0 : (b.fluff > .6 ? 34.0 : 23.0);
      final path = Path()
        ..moveTo(20 + rx * .9, -44)
        ..quadraticBezierTo(20 + rx * 1.05, 14, 14 + a.tail * 24, 4);
      final col = b.mark == _Mark.siamese || b.mark == _Mark.ragdoll ? b.dark : b.base;
      c.drawPath(path, _line(shade.o(.4), w + 3));
      c.drawPath(path, _line(col, w));
      furMass(18 + a.tail * 24, 3, w * .62, w * .48, col, strokes: 10);
    } else {
      furMass(16 + rx, -30, 15, 13, b.base, strokes: 8);
    }
  }

  // ── clothes on the body ──
  void _clothBody(Rect r, Path torso) {
    final w = worn[_Slot.body];
    if (w == null) return;
    final col = _clothById(w.$1).colors[w.$2];
    final dress = w.$1 == 'dress';
    c.save();
    c.clipPath(torso);
    final area = Rect.fromLTRB(r.left - 10, r.top + r.height * .1, r.right + 10, r.top + r.height * (dress ? .96 : .76));
    c.drawRect(area, Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [col.mix(_white, .18), col, col.mix(_black, .18)]).createShader(area));
    final dk = col.mix(_black, .3), lt = col.mix(_white, .45);
    c.drawLine(Offset(area.left, area.bottom - 4), Offset(area.right, area.bottom - 4), _line(dk.o(.8), 8));
    if (w.$1 == 'hoodie') {
      final pocket = Rect.fromCenter(center: Offset(r.center.dx, area.bottom - r.height * .17), width: r.width * .44, height: r.height * .18);
      c.drawRRect(RRect.fromRectAndRadius(pocket, const Radius.circular(10)), _line(dk.o(.6), 2.2));
      for (final s in [-1.0, 1.0]) {
        c.drawLine(Offset(r.center.dx + s * 9, area.top + r.height * .16), Offset(r.center.dx + s * 12, area.top + r.height * .34), _line(lt, 2.6));
      }
    } else if (w.$1 == 'jacket') {
      c.drawLine(Offset(r.center.dx, area.top), Offset(r.center.dx, area.bottom), _line(dk, 4));
      for (var i = 1; i < 5; i++) {
        c.drawCircle(Offset(r.center.dx + 6, area.top + area.height * i / 5), 2.8, _fill(const Color(0xFFD9B874)));
      }
      for (final s in [-1.0, 1.0]) {
        final x = r.center.dx + s * r.width * .24;
        c.drawRect(Rect.fromCenter(center: Offset(x, r.center.dy), width: r.width * .2, height: r.height * .14), _line(lt.o(.7), 1.5));
      }
    } else {
      for (var i = 0; i < 6; i++) {
        final x = area.left + area.width * i / 5;
        c.drawLine(Offset(r.center.dx + (x - r.center.dx) * .3, r.center.dy), Offset(x, area.bottom), _line(dk.o(.35), 4));
      }
      c.drawLine(Offset(area.left, r.center.dy), Offset(area.right, r.center.dy), _line(lt, 7));
    }
    c.restore();
  }

  void _neckwear(Offset n, double cw, double down) {
    final hood = worn[_Slot.body]?.$1 == 'hoodie';
    if (hood && down < .5) {
      final col = _wornColor(_Slot.body)!;
      _oval(c, n.dx, n.dy - 8, cw * .9, 17, _fill(col.mix(_black, .16)));
    }
  }

  void _neckKnot(Offset n) {
    final w = worn[_Slot.neck];
    if (w == null) return;
    final col = _clothById(w.$1).colors[w.$2];
    if (w.$1 == 'bow') {
      for (final s in [-1.0, 1.0]) {
        final wing = Path()
          ..moveTo(n.dx, n.dy)
          ..quadraticBezierTo(n.dx + s * 22, n.dy - 21, n.dx + s * 31, n.dy - 11)
          ..quadraticBezierTo(n.dx + s * 35, n.dy, n.dx + s * 31, n.dy + 11)
          ..quadraticBezierTo(n.dx + s * 22, n.dy + 21, n.dx, n.dy);
        c.drawPath(wing, _fill(col));
        c.drawPath(wing, _line(col.mix(_white, .35), 1.4));
      }
      c.drawCircle(n, 8, _fill(col.mix(_black, .22)));
    } else {
      final band = Path()
        ..moveTo(n.dx - 44, n.dy - 14)
        ..quadraticBezierTo(n.dx, n.dy + 12, n.dx + 44, n.dy - 14);
      c.drawPath(band, _line(col.mix(_black, .2), 11));
      c.drawPath(band, _line(col, 8));
      c.drawPath(band, _line(_white.o(.6), 2));
      c.drawCircle(n + const Offset(0, 8), 9.5, _fill(col));
      c.drawCircle(n + const Offset(-3, 5), 2.6, _fill(_white.o(.85)));
    }
  }

  // ── head ──
  void _ear(double s, double r, bool front) {
    final hang = b.ears == _Ears.floppy || b.ears == _Ears.curly;
    final folded = b.ears == _Ears.folded;
    if (front != (hang || folded)) return;
    final twitch = (s < 0 ? a.earL : a.earR);
    final droop = p.earDroop;
    final es = b.earSize;
    var col = b.base;
    if (b.mark == _Mark.golden || b.mark == _Mark.shihtzu) col = b.dark;
    if (b.mark == _Mark.husky) col = b.dark;
    if (b.mark == _Mark.siamese || b.mark == _Mark.ragdoll) col = b.dark;
    c.save();
    if (hang) {
      c.translate(s * r * .72, -r * .5);
      c.rotate(s * (.2 - droop * .18) + twitch * s);
      final long = b.mark == _Mark.shihtzu ? 1.2 : (b.ears == _Ears.curly ? 1.05 : .98);
      if (b.ears == _Ears.curly) {
        furMass(s * r * .2, r * .55, r * .3, r * .58, b.base.mix(b.dark, .25), strokes: 18);
      } else {
        final path = Path()
          ..moveTo(-s * r * .14, -r * .02)
          ..cubicTo(s * r * .5, -r * .2, s * r * .56, r * .62 * long, s * r * .3, r * .98 * long)
          ..cubicTo(s * r * .06, r * 1.14 * long, -s * r * .2, r * .7, -s * r * .14, -r * .02);
        c.drawPath(path.shift(Offset(-s * 3, 4)), _fill(_black.o(.14)));
        c.drawPath(path, _fill(col));
        for (var i = 0; i < 9; i++) {
          final y = r * (.15 + i * .09);
          c.drawLine(Offset(s * r * (.06 + (i % 3) * .1), y), Offset(s * r * (.09 + (i % 3) * .11), y + r * .18 * long), _line(col.mix(i.isEven ? _white : _black, .2).o(.55), 2));
        }
      }
    } else if (folded) {
      c.translate(s * r * .64, -r * .68);
      c.rotate(s * (.5 + droop * .12) + twitch * s);
      final ear = Path()
        ..moveTo(-r * .3, 0)
        ..quadraticBezierTo(0, -r * .4, r * .3, 0)
        ..quadraticBezierTo(s * r * .12, r * .2, -r * .3, 0);
      c.drawPath(ear, _fill(col.mix(shade, .18)));
      c.drawPath(ear, _line(shade.o(.5), 1.8));
      c.drawLine(Offset(-r * .22, -r * .02), Offset(r * .22, -r * .03), _line(b.light.o(.8), 2.5));
    } else {
      final round = b.ears == _Ears.round;
      final tall = b.ears == _Ears.big ? 1.25 : (b.ears == _Ears.catBig ? 1.1 : (b.isCat ? .9 : .9));
      c.translate(s * r * (round ? .7 : .58), -r * (b.ears == _Ears.tiny ? .66 : .6));
      c.rotate(s * ((b.ears == _Ears.big ? .3 : .34) + droop * .62) + twitch * s);
      final w = r * .34 * math.min(es, 1.2), h = r * .72 * es * tall;
      if (round) {
        furMass(0, -r * .2, r * .27, r * .27, col.mix(b.dark, .25), strokes: 10);
        _oval(c, 0, -r * .17, r * .14, r * .15, _fill(const Color(0xFFE5B9A4)));
      } else {
        final ear = Path()
          ..moveTo(-w, r * .12)
          ..quadraticBezierTo(-w * .7, -h * .7, s * w * .12, -h)
          ..quadraticBezierTo(w * .8, -h * .66, w, r * .12)
          ..close();
        c.drawPath(ear, _fill(col));
        c.drawPath(ear, _line(col.mix(shade, .5).o(.6), 2));
        final inner = Path()
          ..moveTo(-w * .55, 0)
          ..quadraticBezierTo(-w * .36, -h * .5, s * w * .08, -h * .76)
          ..quadraticBezierTo(w * .5, -h * .44, w * .55, 0)
          ..close();
        c.drawPath(inner, _fill(const Color(0xFFE8AFA6).mix(col, b.mark == _Mark.siamese ? .55 : .2)));
        for (var i = -1; i <= 1; i++) {
          c.drawLine(Offset(i * w * .3, 2), Offset(i * w * .12, -h * .3), _line(b.light.o(.85), 1.6));
        }
        if (b.ears == _Ears.tufted) {
          for (var i = -1; i <= 1; i++) {
            c.drawLine(Offset(s * w * .12, -h * .94), Offset(s * w * .12 + i * 6 + s * 5, -h * 1.3), _line(b.dark, 2.2));
          }
        }
      }
    }
    c.restore();
  }

  void _head(Offset o, double r, {double? turn, double tilt = 0}) {
    final tx = _clamp(turn ?? p.headTurn, -1, 1);
    c.save();
    c.translate(o.dx, o.dy);
    c.rotate(p.headTilt + tilt + p.lean);
    final cat = b.isCat;
    final rx = r * (cat ? 1.07 : 1.0), ry = r * (cat ? .9 : .93);

    // ruffs and manes behind the face
    if (b.mark == _Mark.chow) furMass(0, r * .08, r * 1.36, r * 1.2, b.base.mix(b.dark, .14), fluff: 1.5, strokes: 80);
    if (b.mark == _Mark.britGold || b.mark == _Mark.persian || b.mark == _Mark.pom || b.mark == _Mark.samoyed || b.mark == _Mark.ragdoll) {
      furMass(0, r * .2, r * 1.2, r * .98, b.mark == _Mark.ragdoll ? b.light : b.base.mix(b.light, .25), fluff: 1.2, strokes: 50);
    }
    if (b.mark == _Mark.maine) {
      furMass(0, r * .34, r * 1.18, r * .86, b.light.mix(b.base, .45), fluff: 1.5, strokes: 56);
    }
    _ear(-1, r, false);
    _ear(1, r, false);

    final skull = blob(0, 0, rx, ry, b.fluff * .8);
    var face = b.base;
    furMass(0, 0, rx, ry, face, fluff: b.fluff * .8, strokes: 56);
    if (cat) {
      for (final s in [-1.0, 1.0]) {
        final chubby = b.mark == _Mark.british || b.mark == _Mark.fold ? 1.22 : 1.0;
        furMass(s * r * .66, r * .34, r * .4 * chubby, r * .34 * chubby, face, strokes: 12);
      }
    }

    c.save();
    c.clipPath(skull);
    final fx = tx * r * .17;
    switch (b.mark) {
      case _Mark.husky:
        final mask = Path()
          ..moveTo(fx, -r * .34)
          ..cubicTo(fx - r * .12, -r * .66, fx - r * .74, -r * .5, fx - r * .72, -r * .05)
          ..cubicTo(-r * 1.1, r * .2, -r * .8, r, 0, r * 1.1)
          ..cubicTo(r * .8, r, r * 1.1, r * .2, fx + r * .72, -r * .05)
          ..cubicTo(fx + r * .74, -r * .5, fx + r * .12, -r * .66, fx, -r * .34);
        c.drawPath(mask, _fill(b.light));
        c.drawLine(Offset(fx, -r * .95), Offset(fx, -r * .42), _line(b.dark, r * .12));
        for (final s in [-1.0, 1.0]) {
          _oval(c, fx + s * r * .34, -r * .36, r * .13, r * .08, _fill(b.light));
        }
      case _Mark.corgi:
        final blaze = Path()
          ..moveTo(fx - r * .06, -r)
          ..lineTo(fx + r * .06, -r)
          ..quadraticBezierTo(fx + r * .12, -r * .1, fx + r * .66, r * .42)
          ..quadraticBezierTo(r * .4, r * 1.2, 0, r * 1.1)
          ..quadraticBezierTo(-r * .4, r * 1.2, fx - r * .66, r * .42)
          ..quadraticBezierTo(fx - r * .12, -r * .1, fx - r * .06, -r);
        c.drawPath(blaze, _fill(b.light));
      case _Mark.shihtzu:
        for (final s in [-1.0, 1.0]) {
          _blurOval(c, fx + s * r * .55, -r * .12, r * .46, r * .56, b.dark, 4);
        }
        _blurOval(c, fx, -r * .2, r * .15, r * .9, b.light, 3);
      case _Mark.ragdoll:
        for (final s in [-1.0, 1.0]) {
          _blurOval(c, fx + s * r * .6, -r * .2, r * .5, r * .56, b.dark.o(.92), 7);
        }
        final v = Path()
          ..moveTo(fx, -r * .7)
          ..lineTo(fx + r * .42, r * .5)
          ..lineTo(fx - r * .42, r * .5)
          ..close();
        c.drawPath(v, Paint()
          ..color = b.light
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
        _blurOval(c, fx, r * .55, r * .58, r * .42, b.light, 5);
      case _Mark.siamese:
        _blurOval(c, fx, r * .2, r * .58, r * .62, b.dark.o(.95), 11);
      case _Mark.maine:
      case _Mark.bengal:
        final s = _line(b.dark.o(.82), 4);
        for (final k in [-1.0, 1.0]) {
          c.drawPath(
              Path()
                ..moveTo(fx + k * r * .05, -r * .4)
                ..lineTo(fx + k * r * .18, -r * .7)
                ..lineTo(fx + k * r * .3, -r * .4)
                ..lineTo(fx + k * r * .42, -r * .82),
              s);
          c.drawLine(Offset(fx + k * r * .58, r * .06), Offset(k * r * .98, -r * .02), s);
          c.drawLine(Offset(fx + k * r * .56, r * .24), Offset(k * r * .96, r * .3), s);
        }
        c.drawLine(Offset(fx, -r * .42), Offset(fx, -r * .88), s);
        if (b.mark == _Mark.bengal) _blurOval(c, fx, r * .55, r * .5, r * .36, b.light, 4);
      case _Mark.golden:
      case _Mark.pom:
        _blurOval(c, fx, r * .62, r * .66, r * .44, b.light.o(.85), 8);
      case _Mark.britGold:
        _blurOval(c, fx, r * .58, r * .56, r * .4, b.light, 7);
        for (final k in [-1.0, 0.0, 1.0]) {
          c.drawLine(Offset(fx + k * r * .14, -r * .78), Offset(fx + k * r * .1, -r * .46), _line(b.dark.o(.5), 3));
        }
      default:
        _blurOval(c, fx, -r * .45, r * .4, r * .3, _white.o(.18), 8);
    }
    c.restore();

    // eyes
    final flat = cat && b.muzzle < .2;
    final ex = r * (b.mark == _Mark.husky ? .38 : .41);
    final ey = -r * .05 + (b.muzzle < .1 ? r * .06 : 0);
    final er = r * (cat ? .17 : .128) * b.eyeSize * (1 + young * .1);
    final eyeCenters = <Offset>[];
    for (final s in [-1.0, 1.0]) {
      final e = Offset(fx + s * ex, ey);
      eyeCenters.add(e);
      final open = _clamp(p.eyeOpen * (1 - a.blink), 0, 1);
      if (b.mark == _Mark.siamese) _oval(c, e.dx, e.dy, er * 1.35, er * 1.05, _fill(b.dark.mix(_black, .25)));
      final lidColor = b.mark == _Mark.siamese
          ? b.dark
          : (b.mark == _Mark.husky ? b.light : (b.mark == _Mark.shihtzu || b.mark == _Mark.ragdoll ? b.dark : face));
      final closedInk = lidColor.computeLuminance() < .18 ? b.light.o(.9) : const Color(0xFF3B2418);
      if (p.happyEyes > .5 || open < .12) {
        final up = p.happyEyes > .5 ? -1.0 : 1.0;
        c.drawPath(
            Path()
              ..moveTo(e.dx - er, e.dy)
              ..quadraticBezierTo(e.dx, e.dy + up * er * .85, e.dx + er, e.dy),
            _line(closedInk, 3));
        continue;
      }
      final eyeRect = Rect.fromCenter(center: e, width: er * 2.2, height: er * (cat ? 1.96 : 2.0) * open);
      _oval(c, e.dx, e.dy, er * 1.22, er * 1.1 * open + 1, _fill(const Color(0xFF2A1A12).o(.8)));
      c.save();
      c.clipPath(Path()..addOval(eyeRect));
      final g = Offset(a.gazeX * er * .2, a.gazeY * er * .18);
      c.drawCircle(e, er * 1.2, _fill(cat || b.mark == _Mark.husky ? b.eye.mix(_white, .1) : const Color(0xFFF3E8DC)));
      final iris = Offset(e.dx + g.dx, e.dy + g.dy);
      final ir = er * (cat || b.mark == _Mark.husky ? .98 : .98);
      c.drawCircle(iris, ir, Paint()..shader = RadialGradient(colors: [b.eye.mix(_white, .28), b.eye, b.eye.mix(_black, .5)], stops: const [0, .65, 1]).createShader(Rect.fromCircle(center: iris, radius: ir)));
      if (cat) {
        _oval(c, iris.dx, iris.dy, er * _clamp(.3 * p.pupil * p.pupil, .2, .7), er * .76, _fill(const Color(0xFF120A06)));
      } else {
        c.drawCircle(iris, er * _clamp(.56 * p.pupil, .4, .82), _fill(const Color(0xFF140B06)));
      }
      c.drawCircle(iris + Offset(-er * .32, -er * .36), er * .27, _fill(_white.o(.95)));
      c.drawCircle(iris + Offset(er * .3, er * .3), er * .13, _fill(_white.o(.75)));
      c.restore();
      c.drawArc(eyeRect.inflate(1), math.pi * 1.06, math.pi * .88, false, _line(const Color(0xFF2E1D13), 2.6));
      if (open < .85) {
        c.drawLine(Offset(e.dx - er, eyeRect.top), Offset(e.dx + er, eyeRect.top), _line(lidColor, 3.5));
      }
      if (p.earDroop > .5) {
        c.drawLine(Offset(e.dx - s * er * 1.1, e.dy - er * 1.8), Offset(e.dx + s * er * .9, e.dy - er * 1.38), _line(shade.o(.5), 2.4));
      }
    }
    if (b.mark == _Mark.chow) {
      for (final s in [-1.0, 1.0]) {
        c.drawLine(Offset(fx + s * ex - s * er, ey - er * 2), Offset(fx + s * ex + s * er * .8, ey - er * 1.7), _line(b.dark, 3.2));
      }
    }

    // muzzle, nose, mouth
    final mz = b.muzzle;
    final mx = tx * r * (.22 + mz * .16);
    final my = r * (.38 + mz * .08);
    if (!cat) {
      final mw = r * (.44 - mz * .07), mh = r * (.27 + mz * .11);
      _blurOval(c, mx, my + 5, mw, mh, shade.o(.3), 5);
      furMass(mx, my, mw, mh, b.mark == _Mark.golden ? b.light.mix(b.base, .42) : b.light, fluff: b.fluff * .3, strokes: 10);
    } else {
      for (final s in [-1.0, 1.0]) {
        _oval(c, mx + s * r * .12, my + r * .05, r * .17, r * .13, _fill((b.mark == _Mark.siamese ? b.dark : b.light).o(.92)));
      }
    }
    final nose = Offset(mx, my - r * (cat ? .08 : .1) - (flat ? r * .03 : 0));
    final mouthY = nose.dy + r * (cat ? .13 : .18);
    final open = _clamp(p.mouth, 0, 1);
    if (open > .06) {
      final w = r * (cat ? .13 : .23), h = r * (cat ? .26 : .34) * open;
      final mouth = Path()
        ..moveTo(mx - w, mouthY + 2)
        ..quadraticBezierTo(mx, mouthY + 7, mx + w, mouthY + 2)
        ..quadraticBezierTo(mx + w * .6, mouthY + h + 8, mx, mouthY + h + 9)
        ..quadraticBezierTo(mx - w * .6, mouthY + h + 8, mx - w, mouthY + 2);
      c.drawPath(mouth, _fill(const Color(0xFF5B2325)));
    }
    if (p.tongue > .06 && !(cat && p.lick < .3 && open < .2)) {
      final tl = r * (cat ? .1 : .24) * p.tongue;
      final t = Rect.fromLTWH(mx - r * (cat ? .06 : .11), mouthY + 5 + open * 5, r * (cat ? .12 : .22), tl);
      c.drawRRect(RRect.fromRectAndCorners(t, bottomLeft: const Radius.circular(20), bottomRight: const Radius.circular(20), topLeft: const Radius.circular(4), topRight: const Radius.circular(4)), _fill(const Color(0xFFEE8793)));
      c.drawLine(Offset(mx, t.top + 2), Offset(mx, t.bottom - 4), _line(const Color(0xFFC95F70), 1.4));
    }
    final ink = _line(const Color(0xFF3B2418).o(.85), 2.2);
    final smile = b.mark == _Mark.samoyed || b.mark == _Mark.golden || b.mark == _Mark.corgi ? 1.5 : 1.0;
    c.drawLine(nose + const Offset(0, 3), Offset(mx, mouthY), ink);
    for (final s in [-1.0, 1.0]) {
      c.drawPath(
          Path()
            ..moveTo(mx, mouthY)
            ..quadraticBezierTo(mx + s * r * .1, mouthY + r * .1, mx + s * r * (cat ? .17 : .25), mouthY + r * .03 - (smile - 1) * r * .12 + p.earDroop * r * .07),
          ink);
    }
    if (cat) {
      final n = Path()
        ..moveTo(nose.dx - r * .085, nose.dy - r * .035)
        ..quadraticBezierTo(nose.dx, nose.dy - r * .07, nose.dx + r * .085, nose.dy - r * .035)
        ..quadraticBezierTo(nose.dx + r * .02, nose.dy + r * .075, nose.dx, nose.dy + r * .06)
        ..quadraticBezierTo(nose.dx - r * .02, nose.dy + r * .075, nose.dx - r * .085, nose.dy - r * .035);
      c.drawPath(n, _fill(b.mark == _Mark.siamese || b.mark == _Mark.maine ? const Color(0xFF4A2E2A) : const Color(0xFFD57F7D)));
      for (final s in [-1.0, 1.0]) {
        for (var i = -1; i <= 1; i++) {
          final from = Offset(mx + s * r * .24, my + i * r * .07);
          final path = Path()
            ..moveTo(from.dx, from.dy)
            ..quadraticBezierTo(from.dx + s * r * .45, from.dy + i * r * .06 - r * .06, from.dx + s * r * .86, from.dy + i * r * .17);
          c.drawPath(path, _line(const Color(0xFF6A5A50).o(.28), 2.1));
          c.drawPath(path, _line(_white.o(.92), 1.1));
        }
      }
    } else {
      final nw = r * .15;
      final n = Path()
        ..moveTo(nose.dx - nw, nose.dy - nw * .25)
        ..cubicTo(nose.dx - nw * .8, nose.dy - nw * .9, nose.dx + nw * .8, nose.dy - nw * .9, nose.dx + nw, nose.dy - nw * .25)
        ..quadraticBezierTo(nose.dx + nw * .5, nose.dy + nw * .75, nose.dx, nose.dy + nw * .7)
        ..quadraticBezierTo(nose.dx - nw * .5, nose.dy + nw * .75, nose.dx - nw, nose.dy - nw * .25);
      c.drawPath(n, _fill(b.mark == _Mark.chow ? const Color(0xFF3A2C2A) : const Color(0xFF241714)));
      _oval(c, nose.dx - nw * .3, nose.dy - nw * .35, nw * .32, nw * .18, _fill(_white.o(.6)));
    }

    // hair that lies over the face
    if (b.mark == _Mark.shihtzu) {
      for (final s in [-1.0, 1.0]) {
        for (var i = 0; i < 8; i++) {
          final path = Path()
            ..moveTo(mx + s * r * .1, my - r * .02 + i * 1.5)
            ..quadraticBezierTo(mx + s * r * (.45 + i * .04), my + r * .02, mx + s * r * (.5 + i * .06), my + r * (.34 + i * .06));
          c.drawPath(path, _line((i.isEven ? b.light : b.base).o(.95), 3.2));
        }
      }
      furMass(fx * .5, -r * .98, r * .24, r * .27, b.light, fluff: 1, strokes: 14);
      c.drawLine(Offset(fx * .5 - r * .16, -r * .78), Offset(fx * .5 + r * .16, -r * .78), _line(const Color(0xFFD96A84), 5));
    }
    if (b.mark == _Mark.poodle) furMass(fx * .5, -r * .86, r * .52, r * .38, b.light.mix(b.base, .3), strokes: 14);

    _ear(-1, r, true);
    _ear(1, r, true);
    _headwear(r, fx);
    _glasses(eyeCenters, er, r);
    c.restore();
  }

  void _headwear(double r, double fx) {
    final w = worn[_Slot.head];
    if (w == null) return;
    final col = _clothById(w.$1).colors[w.$2];
    final x = fx * .4;
    if (w.$1 == 'beanie') {
      final cap = Path()
        ..moveTo(x - r * .58, -r * .6)
        ..cubicTo(x - r * .56, -r * 1.36, x + r * .56, -r * 1.36, x + r * .58, -r * .6)
        ..close();
      c.drawPath(cap, _fill(col));
      for (var i = -3; i <= 3; i++) {
        c.drawLine(Offset(x + i * r * .13, -r * .72), Offset(x + i * r * .09, -r * 1.1), _line(col.mix(_black, .18), 2.2));
      }
      final band = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(x, -r * .64), width: r * 1.24, height: r * .2), Radius.circular(r * .1));
      c.drawRRect(band, _fill(col.mix(_white, .14)));
      c.drawRRect(band, _line(col.mix(_black, .2), 1.5));
      c.drawCircle(Offset(x, -r * 1.24), r * .15, _fill(col.mix(_white, .35)));
    } else {
      final y = -r * .76;
      final crown = Path()
        ..moveTo(x - r * .42, y)
        ..lineTo(x - r * .5, y - r * .5)
        ..lineTo(x - r * .22, y - r * .24)
        ..lineTo(x, y - r * .62)
        ..lineTo(x + r * .22, y - r * .24)
        ..lineTo(x + r * .5, y - r * .5)
        ..lineTo(x + r * .42, y)
        ..close();
      c.drawPath(crown, _fill(col));
      c.drawPath(crown, _line(col.mix(_black, .28), 2));
      c.drawCircle(Offset(x, y - r * .14), r * .07, _fill(const Color(0xFFD14A6A)));
      for (final s in [-1.0, 1.0]) {
        c.drawCircle(Offset(x + s * r * .24, y - r * .1), r * .045, _fill(const Color(0xFF5B8DEF)));
      }
    }
  }

  void _glasses(List<Offset> eyes, double er, double r) {
    final col = _wornColor(_Slot.eyes);
    if (col == null) return;
    final rr = math.max(er * 1.55, r * .21);
    for (final e in eyes) {
      final lens = RRect.fromRectAndRadius(Rect.fromCenter(center: e, width: rr * 2, height: rr * 1.6), Radius.circular(rr * .65));
      c.drawRRect(lens, _fill(const Color(0xFF15121C).o(.72)));
      c.drawRRect(lens, _line(col, 4.5));
      c.drawLine(e + Offset(-rr * .55, -rr * .1), e + Offset(-rr * .1, -rr * .5), _line(_white.o(.6), 3));
    }
    c.drawLine(eyes[0] + Offset(rr, -3), eyes[1] + Offset(-rr, -3), _line(col, 4));
    c.drawLine(eyes[0] + Offset(-rr, -3), eyes[0] + Offset(-rr - r * .22, -r * .14), _line(col, 4));
    c.drawLine(eyes[1] + Offset(rr, -3), eyes[1] + Offset(rr + r * .22, -r * .14), _line(col, 4));
  }
}

/// Head-and-chest portrait used by breed cards, naming and the top pill.
class _PortraitPainter extends CustomPainter {
  const _PortraitPainter(this.breed, {this.avatar = false, this.lockable = false});
  final Breed breed;
  final bool avatar, lockable;

  @override
  void paint(Canvas canvas, Size size) {
    final pose = _Pose()
      ..mouth = breed.isCat ? 0 : .42
      ..tongue = breed.isCat || breed.mark == _Mark.chow ? 0 : .7;
    final art = _PetArt(canvas, breed, .8, pose, _Anim(), const {});
    final r = art.headR;
    final headY = -(70 + 76 * art.leg) - r * .42;
    final tallEars = breed.ears == _Ears.big || breed.ears == _Ears.catBig || breed.ears == _Ears.tufted;
    final span = r * (avatar ? (tallEars ? 3.1 : 2.6) : (tallEars ? 4.3 : 3.7));
    final s = math.min(size.width, size.height) / span;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    // locked breeds sit higher so the centred gold lock never hides the face
    canvas.translate(size.width / 2, size.height * (avatar ? .57 : (breed.locked && lockable ? .3 : (tallEars ? .53 : .48))));
    canvas.scale(s);
    canvas.translate(0, -headY);
    art.paint();
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PortraitPainter old) => old.breed != breed || old.avatar != avatar;
}

// ───────────────────────────── food & clothes art ─────────────────────────────

void _paintFoodPieces(Canvas c, _FoodKind kind, double level) {
  // Drawn around the origin, roughly 80 wide; `level` 0..1 is what remains.
  if (level <= .02) return;
  int n(int total) => (total * level).ceil();
  switch (kind) {
    case _FoodKind.kibble:
      for (var i = 0; i < n(34); i++) {
        final s = _furSeeds[i + 3];
        final o = Offset(s.dx * 32, s.dy * 9 - (1 - s.dx.abs()) * 9);
        c.drawCircle(o, 4.6, _fill(const Color(0xFF8A5327).mix(const Color(0xFFC08446), (i % 5) / 4)));
        c.drawCircle(o + const Offset(-1.3, -1.3), 1.2, _fill(_white.o(.35)));
      }
    case _FoodKind.treat:
      for (var i = 0; i < n(5); i++) {
        c.save();
        c.translate(const [-22.0, 2.0, 20.0, -8.0, 14.0][i], const [-1.0, -10.0, 0.0, 1.0, -5.0][i]);
        c.rotate(const [-.5, .25, .7, .1, -.8][i]);
        final col = _fill(const Color(0xFFD9A35F));
        c.drawRect(const Rect.fromLTWH(-9, -3.5, 18, 7), col);
        for (final x in [-10.0, 10.0]) {
          c.drawCircle(Offset(x, -3.5), 4.5, col);
          c.drawCircle(Offset(x, 3.5), 4.5, col);
        }
        c.restore();
      }
    case _FoodKind.chicken:
      for (var i = 0; i < n(5); i++) {
        final o = Offset(-28.0 + i * 13, -3.0 - (i % 2) * 6);
        final piece = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 17, height: 21), const Radius.circular(8));
        c.drawRRect(piece, _fill(const Color(0xFFF4DDB4)));
        c.drawRRect(piece, _line(const Color(0xFFC1803C), 2.6));
        c.drawLine(o + const Offset(-4, -3), o + const Offset(4, 1), _line(const Color(0xFFD9B98A), 1.6));
      }
    case _FoodKind.fish:
      for (var i = 0; i < n(3); i++) {
        final o = Offset(const [-20.0, 16.0, -2.0][i], const [0.0, -2.0, -12.0][i]);
        final body = Path()
          ..moveTo(o.dx - 15, o.dy)
          ..quadraticBezierTo(o.dx, o.dy - 13, o.dx + 11, o.dy)
          ..lineTo(o.dx + 20, o.dy - 8)
          ..lineTo(o.dx + 20, o.dy + 8)
          ..lineTo(o.dx + 11, o.dy)
          ..quadraticBezierTo(o.dx, o.dy + 13, o.dx - 15, o.dy);
        c.drawPath(body, _fill(const Color(0xFF8FB4C9)));
        c.drawPath(body, _line(const Color(0xFF557E96), 1.5));
        c.drawCircle(o + const Offset(-8, -2), 1.8, _fill(const Color(0xFF23323D)));
      }
    case _FoodKind.steak:
      for (var i = 0; i < n(3); i++) {
        final o = Offset(-20.0 + i * 20, -3.0 - (i == 1 ? 8 : 0));
        _oval(c, o.dx, o.dy, 15, 11, _fill(const Color(0xFF7A3F27)));
        _oval(c, o.dx, o.dy - 1, 11, 7.5, _fill(const Color(0xFFC86F62)));
        c.drawLine(o + const Offset(-8, -4), o + const Offset(7, 3), _line(const Color(0xFF5A2B1B), 1.8));
      }
    case _FoodKind.special:
      for (var i = 0; i < n(3); i++) {
        final o = Offset(-18.0 + i * 18, -6.0 - (i == 1 ? 6 : 0));
        c.drawPath(_heartPath(o, 20), _fill(const Color(0xFFE2B93B)));
        c.drawCircle(o + const Offset(-4, -4), 2, _fill(_white.o(.8)));
      }
  }
}

void _paintBowl(Canvas c, _FoodKind? kind, double level) {
  _blurOval(c, 0, 24, 62, 9, _black.o(.22), 6);
  _oval(c, 0, 0, 52, 14, _fill(const Color(0xFFB9745A)));
  _oval(c, 0, 1, 45, 10, _fill(const Color(0xFF6F3F31)));
  if (kind != null) {
    c.save();
    c.translate(0, 1);
    c.scale(.95);
    _paintFoodPieces(c, kind, level);
    c.restore();
  }
  final front = Path()
    ..moveTo(-52, 0)
    ..cubicTo(-40, 17, 40, 17, 52, 0)
    ..lineTo(43, 23)
    ..quadraticBezierTo(0, 36, -43, 23)
    ..close();
  c.drawPath(front, Paint()..shader = const LinearGradient(colors: [Color(0xFFEAB197), Color(0xFFD08A6E), Color(0xFFA9634C)]).createShader(const Rect.fromLTWH(-52, 0, 104, 32)));
  c.drawPath(_heartPath(const Offset(0, 19), 13), _fill(_white.o(.75)));
}

class _FoodPainter extends CustomPainter {
  const _FoodPainter(this.kind);
  final _FoodKind kind;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.translate(size.width / 2, size.height * .6);
    canvas.scale(math.min(size.width / 116, size.height / 62));
    _paintBowl(canvas, kind, 1);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FoodPainter old) => old.kind != kind;
}

class _ClothPainter extends CustomPainter {
  const _ClothPainter(this.id, this.color);
  final String id;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = canvas;
    c.save();
    c.translate(size.width / 2, size.height / 2);
    c.scale(math.min(size.width, size.height) / 100);
    final dk = color.mix(_black, .3), lt = color.mix(_white, .4);
    final fill = Paint()..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [color.mix(_white, .2), color, color.mix(_black, .14)]).createShader(const Rect.fromLTWH(-50, -50, 100, 100));
    void shape(Path p) {
      c.drawPath(p, fill);
      c.drawPath(p, _line(dk, 2));
    }

    switch (id) {
      case 'hoodie':
      case 'jacket':
        if (id == 'hoodie') shape(Path()..addOval(const Rect.fromLTWH(-22, -46, 44, 34)));
        shape(Path()
          ..moveTo(-18, -30)
          ..lineTo(18, -30)
          ..lineTo(46, -8)
          ..lineTo(38, 14)
          ..lineTo(26, 6)
          ..lineTo(28, 40)
          ..lineTo(-28, 40)
          ..lineTo(-26, 6)
          ..lineTo(-38, 14)
          ..lineTo(-46, -8)
          ..close());
        c.drawLine(const Offset(-27, 34), const Offset(27, 34), _line(dk, 4));
        if (id == 'hoodie') {
          c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-17, 10, 34, 18), const Radius.circular(6)), _line(dk, 2));
          c.drawLine(const Offset(-7, -24), const Offset(-9, -2), _line(lt, 3));
          c.drawLine(const Offset(7, -24), const Offset(9, -2), _line(lt, 3));
        } else {
          c.drawLine(const Offset(0, -28), const Offset(0, 40), _line(dk, 2.5));
          for (var i = 0; i < 4; i++) {
            c.drawCircle(Offset(5, -16.0 + i * 15), 2.6, _fill(const Color(0xFFD9B874)));
          }
          c.drawRect(const Rect.fromLTWH(-21, -8, 15, 13), _line(lt, 1.6));
          c.drawRect(const Rect.fromLTWH(10, -8, 13, 13), _line(lt, 1.6));
        }
      case 'dress':
        shape(Path()
          ..moveTo(-16, -40)
          ..quadraticBezierTo(0, -28, 16, -40)
          ..lineTo(20, -6)
          ..quadraticBezierTo(32, 16, 44, 40)
          ..quadraticBezierTo(0, 52, -44, 40)
          ..quadraticBezierTo(-32, 16, -20, -6)
          ..close());
        c.drawLine(const Offset(-20, -6), const Offset(20, -6), _line(lt, 6));
        c.drawPath(_heartPath(const Offset(0, -7), 13), _fill(dk));
      case 'bow':
        for (final s in [-1.0, 1.0]) {
          shape(Path()
            ..moveTo(0, 0)
            ..quadraticBezierTo(s * 30, -36, s * 44, -22)
            ..quadraticBezierTo(s * 50, 0, s * 44, 22)
            ..quadraticBezierTo(s * 30, 36, 0, 0));
        }
        c.drawCircle(Offset.zero, 11, _fill(dk));
      case 'collar':
        c.drawOval(const Rect.fromLTWH(-38, -30, 76, 46), _line(dk, 13));
        c.drawOval(const Rect.fromLTWH(-38, -30, 76, 46), _line(color, 9));
        c.drawCircle(const Offset(0, 26), 14, _fill(color));
        c.drawCircle(const Offset(-4, 22), 4, _fill(_white.o(.8)));
      case 'beanie':
        shape(Path()
          ..moveTo(-34, 14)
          ..cubicTo(-34, -40, 34, -40, 34, 14)
          ..close());
        shape(Path()..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(-38, 10, 76, 18), const Radius.circular(8))));
        for (var i = -3; i <= 3; i++) {
          c.drawLine(Offset(i * 9, 12), Offset(i * 9, 26), _line(dk, 1.6));
        }
        c.drawCircle(const Offset(0, -30), 10, _fill(lt));
      case 'crown':
        shape(Path()
          ..moveTo(-36, 24)
          ..lineTo(-42, -22)
          ..lineTo(-18, 0)
          ..lineTo(0, -32)
          ..lineTo(18, 0)
          ..lineTo(42, -22)
          ..lineTo(36, 24)
          ..close());
        c.drawCircle(const Offset(0, 10), 7, _fill(const Color(0xFFD14A6A)));
      case 'glasses':
        for (final s in [-1.0, 1.0]) {
          final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(s * 24, 2), width: 36, height: 30), const Radius.circular(13));
          c.drawRRect(r, _fill(const Color(0xFF221E2B)));
          c.drawRRect(r, _line(color, 5));
          c.drawLine(Offset(s * 24 - 9, 0), Offset(s * 24 - 2, -7), _line(_white.o(.6), 3));
          c.drawLine(Offset(s * 42, -4), Offset(s * 49, -16), _line(color, 4));
        }
        c.drawLine(const Offset(-7, -2), const Offset(7, -2), _line(color, 4));
      case 'shoes':
        for (final s in [-1.0, 1.0]) {
          c.save();
          c.translate(s * 22, s * 6);
          shape(Path()..addRRect(RRect.fromRectAndCorners(const Rect.fromLTWH(-18, -18, 36, 38), topLeft: const Radius.circular(16), topRight: const Radius.circular(16), bottomLeft: const Radius.circular(10), bottomRight: const Radius.circular(10))));
          c.drawLine(const Offset(-16, 14), const Offset(16, 14), _line(_white, 6));
          for (var i = 0; i < 3; i++) {
            c.drawLine(Offset(-7, -8.0 + i * 6), Offset(7, -6.0 + i * 6), _line(dk, 1.8));
          }
          c.restore();
        }
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_ClothPainter old) => old.id != id || old.color != color;
}

// ───────────────────────────── the fixed room ─────────────────────────────

/// Shared scene values; painters read them, the ticker writes them.
class _Stage {
  Size size = Size.zero;
  double feet = 0, unit = 1;
  Offset orbit = Offset.zero;
  _Light light = _Light.morning;

  double get camera => feet - size.height * .72;
}

class _RoomPainter extends CustomPainter {
  _RoomPainter(this.st, Listenable repaint) : super(repaint: repaint);
  final _Stage st;

  @override
  void paint(Canvas c, Size size) {
    final w = size.width, h = size.height, l = st.light, o = st.orbit;
    final floor = h * .575;
    c.save();
    c.clipRect(Offset.zero & size);
    c.translate(0, st.camera);

    // 1 · wall
    final wall = Rect.fromLTRB(-40, -h, w + 40, floor + 12);
    c.drawRect(wall, Paint()..shader = const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF3E7D8), Color(0xFFEAD9C2)], stops: [.5, 1]).createShader(wall));
    for (var i = 0; i < 90; i++) {
      final s = _furSeeds[i];
      c.drawCircle(Offset((s.dx + 1) / 2 * w, (s.dy + 1) / 2 * floor), 1 + (i % 3) * .7, _fill(const Color(0xFFB99C7C).o(.1)));
    }

    _window(c, w, h, floor, o * .35, l);
    _decor(c, w, h, o * .45);
    _floor(c, w, h, floor, o * .55);
    _sofa(c, w, h, floor, o * .55, l);
    _lamp(c, w, h, floor, o * .55);
    _rugAndProps(c, w, h, o * .8, l);
    c.restore();

    // 9 · light pass
    c.drawRect(Offset.zero & size, Paint()
      ..color = l.tint
      ..blendMode = BlendMode.multiply);
    c.save();
    c.translate(0, st.camera);
    final glowAt = Offset(w * .08 + o.dx * .55, floor - h * .135);
    c.drawCircle(glowAt, h * .24, Paint()..shader = RadialGradient(colors: [const Color(0xFFFFC877).o(.55 * l.lamp), const Color(0x00FFC877)]).createShader(Rect.fromCircle(center: glowAt, radius: h * .24)));
    final beam = Path()
      ..moveTo(w * .1, h * .2)
      ..lineTo(w * .5, h * .2)
      ..lineTo(w * .98, h * .82)
      ..lineTo(w * .3, h * .86)
      ..close();
    c.drawPath(beam, Paint()
      ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [l.wash.o(l.washA), l.wash.o(l.washA * .12)]).createShader(Rect.fromLTWH(0, h * .2, w, h * .66))
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 22));
    c.restore();
    c.drawRect(Offset.zero & size, Paint()..shader = RadialGradient(radius: 1.05, colors: [_black.o(0), _black.o(.09)], stops: const [.62, 1]).createShader(Offset.zero & size));
  }

  void _window(Canvas c, double w, double h, double floor, Offset o, _Light l) {
    c.save();
    c.translate(o.dx, o.dy);
    final r = Rect.fromLTWH(w * .09, h * .17, w * .46, h * .31);
    c.drawRRect(RRect.fromRectAndRadius(r.inflate(10), const Radius.circular(8)), _fill(const Color(0xFFFFF9F0)));
    c.save();
    c.clipRect(r);
    c.drawRect(r, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [l.skyTop, l.skyBottom]).createShader(r));
    if (l.night > .05) {
      for (var i = 0; i < 16; i++) {
        final s = _furSeeds[i + 40];
        c.drawCircle(Offset(r.center.dx + s.dx * r.width * .48, r.top + (s.dy + 1) * r.height * .24), i % 4 == 0 ? 1.7 : 1, _fill(_white.o(.85 * l.night)));
      }
      final moon = Offset(r.left + r.width * .76, r.top + r.height * .17);
      _blurOval(c, moon.dx, moon.dy, 17, 17, _white.o(.35 * l.night), 9);
      c.drawCircle(moon, 9, _fill(const Color(0xFFF6F0D8).o(l.night)));
    }
    final roofs = Path()..moveTo(r.left, r.bottom);
    for (var i = 0; i <= 6; i++) {
      final x = r.left + r.width * i / 6, y = r.bottom - r.height * (.3 + (i % 3) * .07);
      roofs
        ..lineTo(x, y)
        ..lineTo(x + r.width / 12, y - r.height * .07)
        ..lineTo(x + r.width / 6, y);
    }
    roofs
      ..lineTo(r.right, r.bottom)
      ..close();
    c.drawPath(roofs, _fill(const Color(0xFFC79F8C).mix(const Color(0xFF1C2340), l.night * .85)));
    for (var i = 0; i < 8; i++) {
      final x = r.left + r.width * i / 7, y = r.bottom - r.height * (.08 + (i % 3) * .05);
      c.drawCircle(Offset(x, y), r.width * .13, _fill(const Color(0xFF8CAF72).mix(const Color(0xFF6F955C), (i % 2).toDouble()).mix(const Color(0xFF152033), l.night * .82)));
      c.drawCircle(Offset(x - 6, y - 8), r.width * .06, _fill(const Color(0xFFB5CF90).o(.55 * (1 - l.night))));
    }
    if (l.night > .2) {
      for (var i = 0; i < 9; i++) {
        final s = _furSeeds[i + 70];
        c.drawCircle(Offset(r.center.dx + s.dx * r.width * .46, r.bottom - r.height * (.12 + (s.dy + 1) * .09)), 1.8, _fill(const Color(0xFFFFD27A).o(l.night)));
      }
    }
    c.drawLine(Offset(r.left + r.width * .12, r.bottom), Offset(r.left + r.width * .62, r.top), _line(_white.o(.1), r.width * .16));
    c.restore();
    final frame = _line(const Color(0xFFFFF9F0), 6);
    c.drawRect(r, frame);
    c.drawLine(Offset(r.center.dx, r.top), Offset(r.center.dx, r.bottom), frame);
    c.drawLine(Offset(r.left, r.top + r.height * .42), Offset(r.right, r.top + r.height * .42), frame);
    final sill = RRect.fromRectAndRadius(Rect.fromLTWH(r.left - 16, r.bottom + 6, r.width + 32, 10), const Radius.circular(4));
    c.drawRRect(sill, _fill(const Color(0xFFF7EBDA)));
    _plant(c, Offset(r.right - r.width * .2, r.bottom + 6), h * .034);

    // rod and curtains
    c.drawLine(Offset(r.left - 44, r.top - 22), Offset(r.right + 44, r.top - 22), _line(const Color(0xFFA98262), 5));
    for (final s in [-1.0, 1.0]) {
      final edge = s < 0 ? r.left - 34 : r.right + 34;
      final inner = edge - s * r.width * .27;
      final tie = r.top + r.height * .7;
      final bottom = floor - h * .012;
      final curtain = Path()
        ..moveTo(edge, r.top - 22)
        ..lineTo(inner, r.top - 22)
        ..quadraticBezierTo(inner - s * 4, r.top + r.height * .4, edge - s * r.width * .09, tie)
        ..quadraticBezierTo(edge - s * r.width * .2, tie + 40, edge - s * r.width * .17, bottom)
        ..lineTo(edge + s * 4, bottom)
        ..close();
      c.drawPath(curtain, _fill(const Color(0xFFE5CFAE)));
      c.save();
      c.clipPath(curtain);
      for (var i = 0; i < 7; i++) {
        final x = edge - s * i * r.width * .045;
        c.drawLine(Offset(x, r.top - 22), Offset(x - s * 2, bottom), _line(i.isEven ? const Color(0xFFC9AB82).o(.5) : _white.o(.35), r.width * .022));
      }
      c.restore();
      c.drawLine(Offset(edge + s * 2, tie), Offset(edge - s * r.width * .11, tie - 3), _line(const Color(0xFFB98F67), 7));
    }
    c.restore();
  }

  void _plant(Canvas c, Offset base, double s) {
    for (var i = 0; i < 11; i++) {
      final a = -math.pi * .95 + i * math.pi * .09;
      final len = s * (1.5 + (i % 3) * .5);
      final tip = base + Offset(math.cos(a) * len, math.sin(a) * len - s * .6);
      c.drawLine(base + Offset(0, -s * .7), tip, _line(const Color(0xFF66804F), 1.4));
      c.save();
      c.translate(tip.dx, tip.dy);
      c.rotate(a);
      _oval(c, 0, 0, s * .55, s * .28, _fill(i.isEven ? const Color(0xFF6F9461) : const Color(0xFF8DAF74)));
      c.drawLine(Offset(-s * .45, 0), Offset(s * .45, 0), _line(const Color(0xFF54724A).o(.6), .8));
      c.restore();
    }
    final pot = Path()
      ..moveTo(base.dx - s * .75, base.dy - s)
      ..lineTo(base.dx + s * .75, base.dy - s)
      ..lineTo(base.dx + s * .52, base.dy)
      ..lineTo(base.dx - s * .52, base.dy)
      ..close();
    c.drawPath(pot, _fill(const Color(0xFFD8B59A)));
    c.drawLine(Offset(base.dx - s * .72, base.dy - s * .82), Offset(base.dx + s * .72, base.dy - s * .82), _line(const Color(0xFFC49A7C), 3));
  }

  void _decor(Canvas c, double w, double h, Offset o) {
    c.save();
    c.translate(o.dx, o.dy);
    // framed leaf picture
    final f = Rect.fromLTWH(w * .73, h * .22, w * .17, h * .1);
    c.drawRect(f.shift(const Offset(3, 5)), _fill(_black.o(.08)));
    c.drawRect(f, _fill(const Color(0xFFB99068)));
    c.drawRect(f.deflate(4), _fill(const Color(0xFFFBF5EA)));
    final stem = Offset(f.center.dx, f.bottom - 10);
    c.drawLine(stem, Offset(f.center.dx, f.top + 12), _line(const Color(0xFF7F9270), 1.6));
    for (var i = 0; i < 3; i++) {
      for (final s in [-1.0, 1.0]) {
        c.save();
        c.translate(f.center.dx + s * 7, f.bottom - 18 - i * f.height * .2);
        c.rotate(-s * .6);
        _oval(c, 0, 0, 7, 3.6, _line(const Color(0xFF7F9270), 1.4));
        c.restore();
      }
    }
    // shelf with books and a plant
    final y = h * .405;
    final x = w * .66;
    c.drawRect(Rect.fromLTWH(x, y + 6, w * .31, 6), _fill(_black.o(.07)));
    const books = [Color(0xFFB9785F), Color(0xFF8A9A78), Color(0xFFD9B26F), Color(0xFF7C8BA1), Color(0xFFC9928E), Color(0xFFE3D4B8)];
    var bx = x + 8;
    for (var i = 0; i < books.length; i++) {
      final bw = w * (.018 + (i % 3) * .004), bh = h * (.038 + (i % 4) * .006);
      c.drawRect(Rect.fromLTWH(bx, y - bh, bw, bh), _fill(books[i]));
      c.drawLine(Offset(bx + 1, y - bh * .75), Offset(bx + bw - 1, y - bh * .75), _line(_white.o(.6), 1.4));
      bx += bw + 1.5;
    }
    _plant(c, Offset(x + w * .25, y), h * .022);
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w * .31, 7), const Radius.circular(3)), _fill(const Color(0xFFB99068)));
    c.restore();
  }

  void _floor(Canvas c, double w, double h, double floor, Offset o) {
    c.save();
    c.translate(o.dx * .5, 0);
    c.drawRect(Rect.fromLTRB(-50, floor, w + 50, h * 2), _fill(const Color(0xFFC89F74)));
    var y = floor;
    var i = 0;
    while (y < h * 1.5) {
      final th = 16.0 + i * 3.2;
      var x = -50.0 - (i * 67 % 140);
      var j = 0;
      while (x < w + 50) {
        final len = 120.0 + ((i * 31 + j * 47) % 90);
        final tone = ((i * 7 + j * 5) % 6) / 6;
        c.drawRect(Rect.fromLTWH(x, y, len, th), _fill(const Color(0xFFC29668).mix(const Color(0xFFD7B489), tone)));
        c.drawLine(Offset(x, y), Offset(x, y + th), _line(const Color(0xFF8F6845).o(.45), 1.2));
        c.drawLine(Offset(x + 14, y + th * .42), Offset(x + len * .7, y + th * .5), _line(const Color(0xFF9B7250).o(.22), 1));
        c.drawLine(Offset(x + len * .35, y + th * .72), Offset(x + len - 10, y + th * .68), _line(_white.o(.14), 1));
        x += len;
        j++;
      }
      c.drawLine(Offset(-50, y + th), Offset(w + 50, y + th), _line(const Color(0xFF8F6845).o(.4), 1.2));
      y += th;
      i++;
    }
    final shadeRect = Rect.fromLTWH(-50, floor, w + 100, h * .12);
    c.drawRect(shadeRect, Paint()..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [const Color(0xFF5A3A22).o(.3), const Color(0x005A3A22)]).createShader(shadeRect));
    _blurOval(c, w * .34, floor + h * .06, w * .22, h * .045, _white.o(.16), 20);
    c.drawRect(Rect.fromLTWH(-50, floor - 8, w + 100, 9), _fill(const Color(0xFFF7EBDA)));
    c.restore();
  }

  void _sofa(Canvas c, double w, double h, double floor, Offset o, _Light l) {
    c.save();
    c.translate(o.dx, o.dy);
    final left = w * .57, right = w * 1.09;
    final base = floor + h * .028;
    _blurOval(c, (left + right) / 2, base + 5, (right - left) * .56 * (1 + l.shadow * .04), 11 * l.shadow, _black.o(.16), 8);
    for (final x in [left + 14, right - 18]) {
      c.drawLine(Offset(x, base - 14), Offset(x + (x < w * .8 ? -3 : 3), base + 3), _line(const Color(0xFF8A5E3C), 7));
    }
    const fabric = Color(0xFFE4D2B8);
    RRect rr(double a, double b, double d, double e, double r) => RRect.fromRectAndRadius(Rect.fromLTRB(a, b, d, e), Radius.circular(r));
    c.drawRRect(rr(left + 10, floor - h * .13, right, floor - h * .02, 22), _fill(fabric.mix(_black, .06)));
    c.drawLine(Offset((left + right) / 2, floor - h * .12), Offset((left + right) / 2, floor - h * .04), _line(const Color(0xFFBFA786), 1.6));
    c.drawRRect(rr(left, floor - h * .045, right, base - 10, 14), _fill(fabric));
    c.drawLine(Offset(left + 8, floor - h * .012), Offset(right, floor - h * .012), _line(const Color(0xFFBFA786).o(.8), 1.6));
    c.drawRRect(rr(left - 9, floor - h * .075, left + 22, base - 9, 15), _fill(fabric.mix(_white, .14)));
    for (var i = 0; i < 2; i++) {
      c.save();
      c.translate(left + w * (.13 + i * .2), floor - h * .068);
      c.rotate(i == 0 ? -.14 : .12);
      final cushion = rr(-w * .07, -h * .037, w * .07, h * .035, 13);
      c.drawRRect(cushion, _fill(i == 0 ? const Color(0xFF9AAA86) : const Color(0xFFF6EAD6)));
      c.drawRRect(cushion.deflate(5), _line(_white.o(.45), 1.3));
      c.restore();
    }
    final throwPath = Path()
      ..moveTo(left + w * .2, floor - h * .046)
      ..lineTo(left + w * .37, floor - h * .046)
      ..lineTo(left + w * .34, base - 4)
      ..quadraticBezierTo(left + w * .28, base - 14, left + w * .23, base)
      ..close();
    c.drawPath(throwPath, _fill(const Color(0xFFCFA98A)));
    for (var i = 1; i < 4; i++) {
      c.drawLine(Offset(left + w * (.2 + i * .038), floor - h * .044), Offset(left + w * (.22 + i * .03), base - 8), _line(i.isOdd ? const Color(0xFFAD8467).o(.6) : _white.o(.35), 3.5));
    }
    c.restore();
  }

  void _lamp(Canvas c, double w, double h, double floor, Offset o) {
    c.save();
    c.translate(o.dx, o.dy);
    final x = w * .08, top = floor - h * .058;
    _blurOval(c, x, floor + h * .022, 34, 7, _black.o(.16), 6);
    for (final s in [-1.0, 1.0]) {
      c.drawLine(Offset(x + s * 18, top), Offset(x + s * 24, floor + h * .02), _line(const Color(0xFF8A5E3C), 5));
    }
    _oval(c, x, top, 33, 8, _fill(const Color(0xFFB99068)));
    _oval(c, x, top - 2, 31, 6, _fill(const Color(0xFFCBA57C)));
    c.drawLine(Offset(x, top - 2), Offset(x, top - h * .055), _line(const Color(0xFF9E7A58), 4));
    _oval(c, x, top - h * .016, 10, h * .016, _fill(const Color(0xFFE9DCCA)));
    final shade = Path()
      ..moveTo(x - 17, top - h * .093)
      ..lineTo(x + 17, top - h * .093)
      ..lineTo(x + 27, top - h * .05)
      ..lineTo(x - 27, top - h * .05)
      ..close();
    c.drawPath(shade, _fill(const Color(0xFFFFEFCF)));
    c.drawPath(shade, _line(const Color(0xFFD9BC92), 1.6));
    c.restore();
  }

  void _rugAndProps(Canvas c, double w, double h, Offset o, _Light l) {
    c.save();
    c.translate(o.dx, o.dy);
    final rw = math.min(w * .94, 520.0);
    final rug = Rect.fromCenter(center: Offset(w / 2, h * .728), width: rw, height: h * .19);
    final shape = RRect.fromRectAndRadius(rug, Radius.circular(rug.height * .42));
    c.drawRRect(shape.shift(const Offset(0, 5)), Paint()
      ..color = _black.o(.14)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    for (var x = rug.left + 40; x < rug.right - 36; x += 9) {
      c.drawLine(Offset(x, rug.bottom - 2), Offset(x + 1, rug.bottom + 10), _line(const Color(0xFFEADBC4), 2.4));
    }
    c.drawRRect(shape, _fill(const Color(0xFFF0E3CF)));
    c.drawRRect(shape.deflate(10), _line(const Color(0xFFC98F6E).o(.55), 5));
    c.drawRRect(shape.deflate(20), _line(const Color(0xFF9AA58A).o(.5), 2));
    c.save();
    c.clipRRect(shape.deflate(24));
    for (var row = 0; row < 6; row++) {
      for (var col = 0; col < 14; col++) {
        final x = rug.left + col * rw / 12 + (row.isOdd ? rw / 24 : 0), y = rug.top + 24 + row * 27.0;
        c.drawPath(
            Path()
              ..moveTo(x, y - 8)
              ..lineTo(x + 7, y)
              ..lineTo(x, y + 8)
              ..lineTo(x - 7, y)
              ..close(),
            _line(const Color(0xFFC79A78).o(.3), 1.5));
      }
    }
    for (var i = 0; i < 220; i++) {
      final s = _furSeeds[i];
      c.drawCircle(Offset(rug.center.dx + s.dx * rw * .48, rug.center.dy + s.dy * rug.height * .46), 1.1, _fill((i.isEven ? _white : const Color(0xFFB08A68)).o(.4)));
    }
    c.restore();

    // pet bed in the corner
    final bed = Offset(w * .23, h * .66);
    final bw = math.min(w * .215, 96.0);
    _blurOval(c, bed.dx, bed.dy + 12, bw * 1.08 * (1 + l.shadow * .03), 24, _black.o(.18), 8);
    _oval(c, bed.dx, bed.dy, bw, 34, _fill(const Color(0xFFA9866C)));
    _oval(c, bed.dx, bed.dy - 6, bw * .95, 29, _fill(const Color(0xFFC6A68B)));
    _oval(c, bed.dx, bed.dy - 3, bw * .74, 20, _fill(const Color(0xFF8E6F5A)));
    _oval(c, bed.dx, bed.dy, bw * .7, 17, _fill(const Color(0xFFEFE0CC)));
    final blanket = Path()
      ..moveTo(bed.dx - bw * .65, bed.dy - 4)
      ..quadraticBezierTo(bed.dx - bw * .2, bed.dy - 16, bed.dx - bw * .12, bed.dy + 8)
      ..quadraticBezierTo(bed.dx - bw * .4, bed.dy + 26, bed.dx - bw * .66, bed.dy + 8)
      ..close();
    c.drawPath(blanket, _fill(const Color(0xFF9FB0A0)));
    c.drawPath(blanket, _line(_white.o(.45), 1.5));

    // rope toy
    final rx = w * .82, ry = h * .67;
    _blurOval(c, rx, ry + 8, 30, 6, _black.o(.15), 4);
    final rope = Path()
      ..moveTo(rx - 24, ry + 2)
      ..quadraticBezierTo(rx, ry - 12, rx + 22, ry + 4);
    c.drawPath(rope, _line(const Color(0xFFC9928E), 8));
    for (var i = -3; i <= 3; i++) {
      c.drawLine(Offset(rx + i * 7 - 2, ry - 8 + i.abs() * 1.6), Offset(rx + i * 7 + 2, ry + i.abs() * 1.4), _line(_white.o(.7), 2));
    }
    for (final k in [Offset(rx - 25, ry + 3), Offset(rx + 23, ry + 5)]) {
      c.drawCircle(k, 8, _fill(const Color(0xFFB57A76)));
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_RoomPainter old) => old.st != st;
}

// ───────────────────────────── actors (pet + props + particles) ─────────────────────────────

class _Particle {
  _Particle(this.kind, this.pos, this.vel, this.max, this.size, [this.text = '', this.color = _happyColor]);
  final int kind; // 0 heart, 1 z, 2 crumb, 3 reward text, 4 sparkle
  Offset pos, vel;
  final double max, size;
  final String text;
  final Color color;
  double life = 0;
}

class _Scene {
  final _Pose pose = _Pose();
  final _Anim anim = _Anim();
  final List<_Particle> particles = [];
  Offset pet = Offset.zero; // units, relative to the resting spot
  double jump = 0, squash = 0, spin = 1, growth = .55;
  _FoodKind? bowlKind;
  double bowlLevel = 0, bowlAlpha = 0;
  bool emptyBowl = false;
  Offset? ball; // units
  double ballZ = 0, ballRoll = 0;
  double blanket = 0;
  Map<_Slot, (String, int)> worn = const {};
}

class _ActorPainter extends CustomPainter {
  _ActorPainter(this.st, this.sc, this.breed, this.textStyle, Listenable repaint) : super(repaint: repaint);
  final _Stage st;
  final _Scene sc;
  final Breed breed;
  final TextStyle textStyle;

  Offset toScreen(Offset units) => Offset(st.size.width / 2 + st.orbit.dx + units.dx * st.unit, st.feet + st.orbit.dy * .5 + units.dy * st.unit);

  @override
  void paint(Canvas c, Size size) {
    if (st.size == Size.zero) return;
    final s = st.unit * sc.growth * breed.size;
    final at = toScreen(sc.pet);

    if (sc.emptyBowl && sc.bowlAlpha <= 0) {
      final o = toScreen(const Offset(-112, 2));
      c.save();
      c.translate(o.dx, o.dy);
      c.scale(st.unit * .62);
      _paintBowl(c, null, 0);
      c.restore();
    }

    c.save();
    c.translate(at.dx, at.dy - sc.jump * st.unit);
    c.scale(s * sc.spin * (1 + sc.squash * .5), s * (1 - sc.squash));
    _PetArt(c, breed, sc.growth, sc.pose, sc.anim, sc.worn).paint();
    c.restore();

    if (sc.blanket > .01 && sc.pose.curl > .5) {
      c.save();
      c.translate(at.dx, at.dy);
      c.scale(s);
      final dy = (1 - sc.blanket) * 30 - sc.anim.breath * 3;
      final b = Path()
        ..moveTo(4, -84 + dy)
        ..cubicTo(62, -128 + dy, 138, -86 + dy, 132, -6)
        ..quadraticBezierTo(74, 24, 2, 8)
        ..quadraticBezierTo(-10, -44 + dy, 4, -84 + dy);
      c.drawPath(b, _fill(const Color(0xFF9FB0A0).o(sc.blanket)));
      c.save();
      c.clipPath(b);
      for (var i = 0; i < 6; i++) {
        c.drawLine(Offset(-20 + i * 30, -130), Offset(i * 30 + 16, 30), _line(_white.o(.2 * sc.blanket), 8));
      }
      c.restore();
      c.drawPath(b, _line(_white.o(.7 * sc.blanket), 3));
      c.restore();
    }

    if (sc.bowlAlpha > .01) {
      // the bowl sits right under the lowered muzzle
      final o = toScreen(Offset(sc.pet.dx, (1 - sc.bowlAlpha) * 30));
      c.save();
      c.translate(o.dx, o.dy - 2 * s);
      c.scale(s * 1.04);
      if (sc.bowlAlpha < .99) c.scale(.7 + .3 * sc.bowlAlpha);
      _paintBowl(c, sc.bowlKind, sc.bowlLevel);
      c.restore();
    }

    final ball = sc.ball;
    if (ball != null) {
      final o = toScreen(ball);
      final r = 17.0 * st.unit;
      _blurOval(c, o.dx, o.dy, r * (1.1 - math.min(sc.ballZ / 300, .6)), r * .34, _black.o(.24), 3);
      c.save();
      c.translate(o.dx, o.dy - r - sc.ballZ * st.unit);
      c.rotate(sc.ballRoll);
      if (breed.isCat) {
        c.drawCircle(Offset.zero, r, _fill(const Color(0xFFD9728E)));
        for (var i = -2; i <= 2; i++) {
          c.drawArc(Rect.fromCircle(center: Offset(i * r * .34, -r * .9), radius: r * 1.2), .6, 1.9, false, _line(const Color(0xFFF4B3C3), 1.5));
        }
        c.drawArc(Rect.fromCircle(center: Offset.zero, radius: r * .66), 1, 3.6, false, _line(const Color(0xFFB95372), 1.6));
        c.drawPath(
            Path()
              ..moveTo(r * .8, r * .4)
              ..quadraticBezierTo(r * 1.8, r * 1.2, r * 2.3, r * .5),
            _line(const Color(0xFFD9728E), 2));
      } else {
        c.drawCircle(Offset.zero, r, Paint()..shader = const RadialGradient(center: Alignment(-.3, -.4), colors: [Color(0xFFEFF59A), Color(0xFFB9CF3F), Color(0xFF8CA02A)]).createShader(Rect.fromCircle(center: Offset.zero, radius: r)));
        for (final k in [-1.0, 1.0]) {
          c.drawArc(Rect.fromCircle(center: Offset(k * r * 1.35, 0), radius: r), k < 0 ? -.8 : math.pi - .8, 1.6, false, _line(_white.o(.9), 2));
        }
      }
      c.restore();
    }

    for (final p in sc.particles) {
      final t = p.life / p.max;
      final a = _clamp(t < .15 ? t / .15 : (1 - t) / .4, 0, 1);
      switch (p.kind) {
        case 0:
          c.drawPath(_heartPath(p.pos, p.size), _fill(p.color.o(a * .92)));
          c.drawCircle(p.pos + Offset(-p.size * .2, -p.size * .2), p.size * .09, _fill(_white.o(a * .8)));
        case 1:
          _text(c, 'z', p.pos, p.size * (.7 + t * .6), _white.o(a), bold: true);
        case 2:
          c.drawCircle(p.pos, p.size, _fill(p.color.o(a)));
        case 3:
          final box = RRect.fromRectAndRadius(Rect.fromCenter(center: p.pos, width: 58, height: 28), const Radius.circular(14));
          c.drawRRect(box, _fill(_white.o(.85 * a)));
          c.drawPath(_heartPath(p.pos + const Offset(13, 0), 14), _fill(Ui.primary.o(a)));
          _text(c, p.text, p.pos + const Offset(-8, 0), 14, Ui.ink.o(a), bold: true);
        default:
          final r = p.size * (1 - t * .5);
          final path = Path()
            ..moveTo(p.pos.dx, p.pos.dy - r)
            ..quadraticBezierTo(p.pos.dx, p.pos.dy, p.pos.dx + r, p.pos.dy)
            ..quadraticBezierTo(p.pos.dx, p.pos.dy, p.pos.dx, p.pos.dy + r)
            ..quadraticBezierTo(p.pos.dx, p.pos.dy, p.pos.dx - r, p.pos.dy)
            ..quadraticBezierTo(p.pos.dx, p.pos.dy, p.pos.dx, p.pos.dy - r);
          c.drawPath(path, _fill(const Color(0xFFFFE7A0).o(a)));
      }
    }
  }

  void _text(Canvas c, String t, Offset center, double size, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: textStyle.copyWith(fontSize: size, color: color, fontWeight: bold ? FontWeight.w700 : FontWeight.w500, height: 1.2)),
      textDirection: TextDirection.rtl,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
    tp.dispose();
  }

  @override
  bool shouldRepaint(_ActorPainter old) => old.breed != breed || old.sc != sc;
}

// ───────────────────────────── small UI pieces ─────────────────────────────

class _Frost extends StatelessWidget {
  const _Frost({required this.child, this.radius = 20, this.color = const Color(0x94FFFFFF), this.selected = false, this.top = false});
  final Widget child;
  final double radius;
  final Color color;
  final bool selected, top;

  @override
  Widget build(BuildContext context) {
    final br = top ? BorderRadius.vertical(top: Radius.circular(radius)) : BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(borderRadius: br, boxShadow: [BoxShadow(color: _black.o(.10), blurRadius: 18, offset: const Offset(0, 6))]),
      child: ClipRRect(
        borderRadius: br,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(color: color, borderRadius: br, border: Border.all(color: selected ? Ui.primary.o(.85) : _white.o(.65), width: selected ? 1.5 : 1)),
            child: Material(type: MaterialType.transparency, child: child),
          ),
        ),
      ),
    );
  }
}

/// Tap target with a Persian semantic label and a soft press scale.
class _Tap extends StatefulWidget {
  const _Tap({super.key, required this.child, required this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  @override
  State<_Tap> createState() => _TapState();
}

class _TapState extends State<_Tap> {
  bool _down = false;
  void _set(bool v) {
    if (mounted && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: widget.label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onTap,
          onTapDown: (_) => _set(true),
          onTapUp: (_) => _set(false),
          onTapCancel: () => _set(false),
          child: AnimatedScale(scale: _down ? .94 : 1, duration: const Duration(milliseconds: 110), child: widget.child),
        ),
      );
}

Widget _circleButton(IconData icon, String label, VoidCallback onTap, {bool ltr = false, Key? key}) => _Tap(
      key: key,
      label: label,
      onTap: onTap,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Center(
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _white.o(.55), border: Border.all(color: _white.o(.65))),
            child: Icon(icon, size: 24, color: Ui.ink.o(.85), textDirection: ltr ? TextDirection.ltr : null),
          ),
        ),
      ),
    );

Widget _primaryButton(String text, VoidCallback? onTap, {IconData? icon, Color? color, Key? key}) {
  final on = onTap != null;
  return _Tap(
    key: key,
    label: text,
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      height: 52,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: on ? (color ?? Ui.primary) : _white.o(.6),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _white.o(.65)),
        boxShadow: [BoxShadow(color: _black.o(.10), blurRadius: 18, offset: const Offset(0, 6))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(text, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: on ? _white : Ui.muted)),
        if (icon != null) ...[const SizedBox(width: 8), Icon(icon, size: 19, color: on ? _white : Ui.muted)],
      ]),
    ),
  );
}

Widget _goldLock([double d = 44]) => Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_goldA, _goldB]),
        border: Border.all(color: _white.o(.65)),
        boxShadow: [BoxShadow(color: _black.o(.18), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Icon(Icons.lock_outline, color: _white, size: d * .52),
    );

Widget _specialBadge() => Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(gradient: const LinearGradient(colors: [_goldA, _goldB]), borderRadius: BorderRadius.circular(999)),
      child: const Text('✦ ویژه', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _goldInk, height: 1.4)),
    );

class _CatIconPainter extends CustomPainter {
  const _CatIconPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    final w = s.width, h = s.height;
    final p = Path()
      ..moveTo(w * .1, h * .08)
      ..lineTo(w * .38, h * .26)
      ..quadraticBezierTo(w * .5, h * .2, w * .62, h * .26)
      ..lineTo(w * .9, h * .08)
      ..lineTo(w * .92, h * .52)
      ..cubicTo(w, h, w * 0, h, w * .08, h * .52)
      ..close();
    c.drawPath(p, _fill(color));
  }

  @override
  bool shouldRepaint(_CatIconPainter old) => old.color != color;
}

class _BowlIconPainter extends CustomPainter {
  const _BowlIconPainter(this.color);
  final Color color;
  @override
  void paint(Canvas c, Size s) {
    c.scale(s.width / 24, s.height / 24);
    final p = _line(color, 1.7);
    c.drawPath(
        Path()
          ..moveTo(3, 12)
          ..lineTo(21, 12)
          ..lineTo(19, 19)
          ..quadraticBezierTo(12, 21.5, 5, 19)
          ..close(),
        p);
    c.drawPath(
        Path()
          ..moveTo(6, 11.5)
          ..cubicTo(6, 5, 18, 5, 18, 11.5),
        p);
    for (final o in const [Offset(10, 9.6), Offset(14, 9.2), Offset(12, 7.8)]) {
      c.drawCircle(o, 1, _fill(color));
    }
    c.drawPath(_heartPath(const Offset(12, 15.8), 4.4), _fill(color));
  }

  @override
  bool shouldRepaint(_BowlIconPainter old) => old.color != color;
}

Widget _bowlIcon(double size, Color color) => CustomPaint(size: Size(size, size), painter: _BowlIconPainter(color));

/// Gentle horizontal shake that replays whenever [trigger] changes.
class _Shake extends StatelessWidget {
  const _Shake({required this.trigger, required this.child});
  final int trigger;
  final Widget child;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        key: ValueKey(trigger),
        tween: Tween(begin: trigger == 0 ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 300),
        builder: (_, t, ch) => Transform.translate(offset: Offset(math.sin(t * math.pi * 6) * 6 * (1 - t), 0), child: ch),
        child: child,
      );
}

// ───────────────────────────── the page ─────────────────────────────

enum _View { selection, naming, room }

enum _Mode { idle, feeding, eating, refusing, playing, stroking, sleeping, clothes }

enum _Sheet { none, premium, rename, confirm, menu }

enum _Idle { sit, lie, scratch, lick, walk, stretch, yawn, bow }

class PetPage extends StatefulWidget {
  const PetPage({super.key, required this.onBack});
  final VoidCallback onBack;

  @override
  State<PetPage> createState() => _PetPageState();
}

class _PetPageState extends State<PetPage> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _sound = const PetSound();
  final _rand = math.Random();
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  late final AnimationController _ticker;
  Timer? _clock;
  final _frame = ValueNotifier<int>(0);
  final _roomTick = ValueNotifier<int>(0);
  final _hud = ValueNotifier<int>(0);

  final _stage = _Stage();
  final _scene = _Scene();

  PetState? _pet;
  _View _view = _View.selection;
  _Mode _mode = _Mode.idle;
  _Sheet _sheet = _Sheet.none;

  // selection & naming
  Species _tab = Species.dog;
  final Map<Species, String> _picked = {};
  final _nameCtl = TextEditingController();
  int _nameShake = 0;
  bool _nameError = false;

  // premium sheet
  String _premiumName = '', _premiumKind = '';

  // clocks
  double _t = 0, _lastElapsed = 0, _modeT = 0, _phaseT = 0;
  double _nextBlink = 2, _blinkT = -1, _nextEar = 4, _earT = -1, _nextGaze = 3, _gazeGoalX = 0, _gazeGoalY = 0, _tiltUntil = 0;
  double _nextIdle = 8, _idleUntil = 0, _nextSway = 8;
  int _earSide = -1;
  bool _slowBlink = false;
  _Idle _idle = _Idle.sit;
  double _walkGoal = 0;

  // reactions
  double _jumpT = -1, _spinT = -1, _excitedUntil = 0, _happyUntil = 0, _lickUntil = 0;
  final List<double> _taps = [];
  double _tapGainWindow = 0, _tapGain = 0;
  double _tapHeartAt = -99, _strokeHeartAt = -99;

  // eating
  _Food? _food;
  double _eatProgress = 0, _eatDuration = 3, _bowlFade = 0;
  int _foodShake = 0;
  int _foodShakeIndex = -1;

  // playing
  int _ballPhase = 0;
  Offset _ballFrom = Offset.zero, _ballTo = Offset.zero;
  double _ballGain = 0;
  int _playShake = 0;

  // stroking
  Offset? _finger;
  bool _strokingNow = false;
  double _strokeIdle = 0, _strokeGain = 0, _strokeTime = 0, _strokeHeartClock = 0, _sighUntil = 0;

  // sleeping: 0 walking to bed, 1 settling, 2 asleep, 3 stretching, 4 walking back
  int _sleepPhase = 0;
  double _slept = 0, _energyAtSleep = 0, _zClock = 0, _sleepDim = 0;

  // orbit
  Offset _orbitGoal = Offset.zero;
  bool _orbiting = false, _dragOnPet = false;
  double _lastBgTap = -9;

  // clothes
  final Map<_Slot, (String, int)> _preview = {};
  final Map<String, int> _colorChoice = {};
  String _selectedCloth = 'hoodie';
  int _priceShake = 0;
  String _priceShakeId = '';

  // shown values (animate toward the model)
  double _shownHunger = 78, _shownEnergy = 65, _shownHappy = 82, _shownHearts = 240;
  final Set<int> _claimedMilestones = {3};

  double _targetFeet = 0, _targetUnit = 1;
  bool _backGuard = false;
  DateTime _pausedAt = DateTime.now();
  int _lightMinute = -1;
  _Light _clockLight = _Light.at(DateTime.now());

  Breed get _breed => _pet?.breed ?? _breeds.first;
  bool get _asleep => _mode == _Mode.sleeping;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stage.light = _clockLight;
    _ticker = AnimationController(vsync: this, duration: const Duration(seconds: 1))..addListener(_tick);
    _ticker.repeat();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) => _second());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _clock?.cancel();
    _ticker.dispose();
    _frame.dispose();
    _roomTick.dispose();
    _hud.dispose();
    _nameCtl.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.hidden) {
      _pausedAt = DateTime.now();
      _pet?.lastSeenAt = _pausedAt;
    } else if (state == AppLifecycleState.resumed) {
      final p = _pet;
      _lightMinute = -1;
      if (p != null) {
        // Backend: replace with real server-side decay and the death check.
        final minutes = DateTime.now().difference(p.lastSeenAt).inSeconds / 60;
        if (minutes > 0 && !_asleep) {
          p.addStats(hunger: -math.min(35.0, minutes * 3), energy: -math.min(35.0, minutes * 2), happiness: -math.min(35.0, minutes * 2.5));
        }
        p.lastSeenAt = DateTime.now();
      }
      _second();
    }
  }

  void _second() {
    final now = DateTime.now();
    if (now.minute != _lightMinute) {
      _lightMinute = now.minute;
      _clockLight = _Light.at(now);
      _refreshLight();
    }
    final p = _pet;
    if (p == null || _view != _View.room) return;
    p.lastSeenAt = now;
    if (_mode == _Mode.sleeping && _sleepPhase == 2) return; // decay pauses while asleep
    final f = _mode == _Mode.clothes ? .5 : 1.0;
    p.addStats(hunger: -3 / 60 * f, energy: -2 / 60 * f, happiness: -2.5 / 60 * f);
  }

  void _refreshLight() {
    _stage.light = _Light.lerp(_clockLight, _Light.sleepy, _sleepDim);
    _roomTick.value++;
  }

  // ───────────── frame update ─────────────

  void _tick() {
    final elapsed = (_ticker.lastElapsedDuration?.inMicroseconds ?? 0) / 1e6;
    var dt = elapsed - _lastElapsed;
    _lastElapsed = elapsed;
    if (dt <= 0) return;
    dt = math.min(dt, .1);
    _t += dt;
    _modeT += dt;
    _phaseT += dt;
    if (_view != _View.room || _pet == null) return;
    _updateLayout(dt);
    _updateLife(dt);
    _updateMode(dt);
    _updatePose(dt);
    _updateParticles(dt);
    _updateHud(dt);
    _frame.value++;
  }

  void _updateLayout(double dt) {
    final k = math.min(1.0, dt * 9);
    var roomDirty = false;
    if ((_stage.feet - _targetFeet).abs() > .2 || (_stage.unit - _targetUnit).abs() > .001) {
      _stage.feet = _mix(_stage.feet, _targetFeet, k);
      _stage.unit = _mix(_stage.unit, _targetUnit, k);
      roomDirty = true;
    }
    final goal = _orbiting ? _orbitGoal : Offset.zero;
    if (!_orbiting && _orbitGoal != Offset.zero) _orbitGoal = Offset.zero;
    if ((_stage.orbit - goal).distance > .1) {
      _stage.orbit = Offset.lerp(_stage.orbit, goal, _orbiting ? math.min(1.0, dt * 18) : math.min(1.0, dt * 6))!;
      roomDirty = true;
    }
    final dimGoal = _asleep && _sleepPhase < 3 ? 1.0 : 0.0;
    if (_sleepDim != dimGoal) {
      _sleepDim = dimGoal > _sleepDim ? math.min(dimGoal, _sleepDim + dt / .8) : math.max(dimGoal, _sleepDim - dt / .8);
      _refreshLight();
    } else if (roomDirty) {
      _roomTick.value++;
    }
  }

  void _updateLife(double dt) {
    final p = _pet!;
    final a = _scene.anim;
    final excited = _t < _excitedUntil || _mode == _Mode.playing;
    final period = _asleep && _sleepPhase == 2 ? 3.8 : (excited ? 1.6 : 2.6);
    a.breath = (math.sin(_t * math.pi * 2 / period) + 1) / 2;

    // blink: 90ms close, 40ms hold, 140ms open (cats sometimes slow-blink)
    if (_blinkT < 0 && _t > _nextBlink) {
      _blinkT = 0;
      _slowBlink = _breed.isCat && (p.happiness > 60 && _rand.nextDouble() < .25 || _mode == _Mode.stroking);
    }
    if (_blinkT >= 0) {
      _blinkT += dt;
      final close = _slowBlink ? .6 : .09, hold = _slowBlink ? .25 : .04, open = _slowBlink ? .45 : .14;
      if (_blinkT < close) {
        a.blink = _blinkT / close;
      } else if (_blinkT < close + hold) {
        a.blink = 1;
      } else if (_blinkT < close + hold + open) {
        a.blink = 1 - (_blinkT - close - hold) / open;
      } else {
        a.blink = 0;
        _blinkT = -1;
        _nextBlink = _t + 2.4 + _rand.nextDouble() * 2.6;
      }
    }

    // one ear at a time
    if (_earT < 0 && _t > _nextEar) {
      _earT = 0;
      _earSide = _rand.nextBool() ? -1 : 1;
    }
    a.earL = a.earR = 0;
    if (_earT >= 0) {
      _earT += dt;
      final v = math.sin(_earT / .32 * math.pi).abs() * .11;
      if (_earSide < 0) {
        a.earL = v;
      } else {
        a.earR = v;
      }
      if (_earT > .32) {
        _earT = -1;
        _nextEar = _t + 4 + _rand.nextDouble() * 5;
      }
    }

    // gaze: pupils lead, head follows
    if (_t > _nextGaze) {
      _nextGaze = _t + 3 + _rand.nextDouble() * 4;
      final roll = _rand.nextInt(6);
      _gazeGoalX = roll == 0 ? -1 : (roll == 1 ? 1 : 0);
      _gazeGoalY = roll == 2 ? -1 : 0;
      if (roll == 3) _tiltUntil = _t + 1.2;
    }
    a.gazeX = _mix(a.gazeX, _gazeGoalX, math.min(1.0, dt * 12));
    a.gazeY = _mix(a.gazeY, _gazeGoalY, math.min(1.0, dt * 12));

    // tail
    final happy = p.happiness;
    final low = math.min(p.hunger, happy) < 30;
    if (_breed.isCat) {
      final flick = math.max(0.0, math.sin(_t * 1.3)) * math.sin(_t * 11) * .06;
      a.tail = _asleep ? (math.sin(_t * .7) > .97 ? math.sin(_t * 16) * .15 : 0) : (low ? 0 : math.sin(_t * math.pi) * .24 + flick);
    } else {
      final strong = excited || _t < _happyUntil || _mode == _Mode.eating || _mode == _Mode.stroking;
      final amp = _asleep || low ? 0.0 : (strong || happy > 70 ? .38 : .17);
      final hz = strong ? 3.4 : (happy > 70 ? 2.6 : 1.5);
      a.tail = _asleep ? (math.sin(_t * .6) > .98 ? math.sin(_t * 15) * .12 : 0) : math.sin(_t * math.pi * 2 * hz) * amp + (low ? .3 : 0);
    }
    a.paw = _t;
    if (_mode == _Mode.stroking && _strokingNow && _breed.isCat) {
      a.paw = -_t; // negative marks kneading
      a.tail = -.5 + math.sin(_t * 3) * .06; // tail up
    }

    // weight shift
    if (_t > _nextSway) _nextSway = _t + 6 + _rand.nextDouble() * 6;
    final swayLeft = _nextSway - _t;
    a.sway = swayLeft < 1.2 && !_asleep ? math.sin(swayLeft / 1.2 * math.pi) * 2 : 0;

    // jump / spin reactions
    _scene.jump = 0;
    _scene.squash = 0;
    _scene.spin = 1;
    if (_jumpT >= 0) {
      _jumpT += dt;
      final u = _jumpT / .42;
      if (u < .75) {
        _scene.jump = math.sin(u / .75 * math.pi) * 26;
      } else if (u < 1) {
        _scene.squash = math.sin((u - .75) / .25 * math.pi) * .09;
      } else {
        _jumpT = -1;
      }
    }
    if (_spinT >= 0) {
      _spinT += dt;
      final u = _spinT / .6;
      if (u >= 1) {
        _spinT = -1;
      } else if (_breed.isCat) {
        _scene.jump = math.sin(u * math.pi * 2).abs() * 30;
      } else {
        _scene.spin = math.cos(u * math.pi * 2);
        _scene.jump = math.sin(u * math.pi) * 24;
      }
    }
  }

  /// Weighted idle behaviour, chosen every 7–14 seconds.
  void _pickIdle() {
    final p = _pet!;
    final weights = <_Idle, double>{
      _Idle.sit: 4,
      _Idle.lie: p.energy < 40 || p.hunger < 35 ? 4 : 1,
      _Idle.scratch: _breed.isCat ? 0 : 1,
      _Idle.lick: 1.4,
      _Idle.walk: p.energy > 30 && p.hunger > 30 ? 2 : 0,
      _Idle.stretch: .6,
      _Idle.yawn: p.energy < 40 ? 3 : .3,
      _Idle.bow: p.happiness > 75 && !_breed.isCat ? .5 : 0,
    };
    var r = _rand.nextDouble() * weights.values.fold(0.0, (a, b) => a + b);
    for (final e in weights.entries) {
      r -= e.value;
      if (r <= 0) {
        _idle = e.key;
        break;
      }
    }
    final length = switch (_idle) {
      _Idle.sit => 4 + _rand.nextDouble() * 4,
      _Idle.lie => 6 + _rand.nextDouble() * 6,
      _Idle.scratch => 2.5,
      _Idle.lick => 3.5,
      _Idle.walk => 4.6,
      _Idle.stretch => 1.6,
      _Idle.yawn => 1.2,
      _Idle.bow => 1.4,
    };
    _idleUntil = _t + length;
    _walkGoal = (_rand.nextBool() ? 1 : -1) * (30 + _rand.nextDouble() * 35);
    _nextIdle = _t + math.max(length + 2, 7 + _rand.nextDouble() * 7);
  }

  void _resetIdle() {
    _idle = _Idle.sit;
    _idleUntil = 0;
    _nextIdle = _t + 7;
  }

  /// Moves the pet on the rug; returns true while still walking.
  bool _walkTo(Offset goal, double speed, double dt) {
    final d = goal - _scene.pet;
    final a = _scene.anim;
    if (d.distance < 3) {
      _scene.pet = goal;
      return false;
    }
    _scene.pet += d / d.distance * math.min(d.distance, speed * dt);
    if (d.dx.abs() > 4) a.facing = d.dx > 0 ? 1 : -1;
    a.walk += dt * math.pi * 2 * (speed > 150 ? 3.4 : 2.2);
    a.walkAmp = 1;
    return true;
  }

  Offset get _bedSpot {
    final w = _stage.size.width, h = _stage.size.height;
    // keep the whole curled body on screen, whatever its size
    final half = 134 * _stage.unit * _scene.growth * _breed.size;
    final left = (w - math.min(w, 520.0)) / 2;
    final x = (math.max(w * .23, left + half + 8) - w / 2) / _stage.unit;
    final y = (h * .675 + _stage.camera - _stage.feet) / _stage.unit;
    return Offset(x, y);
  }

  double get _reach => math.max(0, (math.min(_stage.size.width, 520) / 2 - 66) / _stage.unit);

  void _updateMode(double dt) {
    final p = _pet!;
    final s = _scene;
    s.anim.walkAmp = 0;
    final growthGoal = const [.55, .75, 1.0][p.growthStage];
    if (s.growth != growthGoal) {
      s.growth = growthGoal > s.growth ? math.min(growthGoal, s.growth + dt * (.22 / .9)) : growthGoal;
    }
    if (_bowlFade > 0) {
      _bowlFade -= dt;
      if (_mode != _Mode.eating && _mode != _Mode.refusing) s.bowlAlpha = _clamp(_bowlFade, 0, 1);
    }

    switch (_mode) {
      case _Mode.idle:
        if (_t > _nextIdle) _pickIdle();
        if (_idle == _Idle.walk && _t < _idleUntil) {
          final goal = _idleUntil - _t > 2.2 ? _clamp(_walkGoal, -_reach, _reach) : 0.0;
          _walkTo(Offset(goal, 0), 48, dt);
        } else if (_t >= _idleUntil && math.min(p.hunger, 100) < 35) {
          // hungry: settles beside the empty bowl
          _walkTo(Offset(-math.min(46.0, _reach), 0), 40, dt);
        } else {
          _walkTo(Offset.zero, 70, dt);
        }
      case _Mode.feeding:
      case _Mode.clothes:
        _walkTo(Offset.zero, 120, dt);
      case _Mode.eating:
        _updateEating(dt);
      case _Mode.refusing:
        // a polite step back from the bowl
        _walkTo(Offset(0, _modeT > .7 ? -14 : 0), 40, dt);
        s.anim.walkAmp = 0;
        s.bowlAlpha = _modeT < 1.3 ? math.min(1, _modeT * 4) : math.max(0, 1 - (_modeT - 1.3) * 3);
        if (_modeT > 1.7) {
          s.bowlAlpha = 0;
          setState(() => _enter(_Mode.feeding));
        }
      case _Mode.playing:
        _updatePlaying(dt);
      case _Mode.stroking:
        _walkTo(Offset.zero, 120, dt);
        _updateStroking(dt);
      case _Mode.sleeping:
        _updateSleeping(dt);
    }
    s.emptyBowl = p.hunger < 45 && !_asleep && _mode != _Mode.playing && _mode != _Mode.clothes;
    s.worn = _outfit();
  }

  Map<_Slot, (String, int)> _outfit() {
    final out = <_Slot, (String, int)>{};
    _pet!.wornBySlot.forEach((slot, v) {
      final parts = v.split(':');
      out[_Slot.values.byName(slot)] = (parts[0], int.parse(parts[1]));
    });
    if (_mode == _Mode.clothes) out.addAll(_preview);
    return out;
  }

  void _updatePose(double dt) {
    final p = _pet!;
    final s = _scene;
    final a = s.anim;
    final cat = _breed.isCat;
    final hungry = _clamp((40 - p.hunger) / 25, 0, 1);
    final tired = _clamp((40 - p.energy) / 30, 0, 1);
    final sad = _clamp((35 - p.happiness) / 25, 0, 1);
    final happy = _clamp((p.happiness - 55) / 30, 0, 1) * (1 - hungry) * (1 - tired);
    final low = math.max(sad, _clamp((20 - math.min(p.hunger, p.energy)) / 20, 0, 1));

    final g = _Pose()
      ..earDroop = math.max(math.max(hungry * .8, sad), tired * .5)
      ..eyeOpen = 1 - math.max(tired * .5, low * .45)
      ..pupil = 1 + hungry * .35
      ..headLow = low
      ..tongue = !cat && _breed.mark != _Mark.chow ? happy * .85 : 0
      ..mouth = !cat ? happy * (.36 + math.sin(_t * 7) * .04) : 0
      ..headTurn = a.gazeX * .5 + _stage.orbit.dx / 28 * .9
      ..headTilt = _t < _tiltUntil ? .14 : 0
      ..stand = a.walkAmp > 0 ? 1 : 0;

    var chew = 0.0;
    switch (_mode) {
      case _Mode.idle:
        if (_t < _idleUntil) {
          switch (_idle) {
            case _Idle.lie:
              g.lie = 1;
              if (tired > .3) g.eyeOpen = math.min(g.eyeOpen, .55);
            case _Idle.scratch:
              g
                ..scratch = 1
                ..headTilt = .22
                ..happyEyes = 1;
            case _Idle.lick:
              g
                ..lick = 1
                ..headTilt = -.14
                ..headLow = .5
                ..tongue = .8
                ..mouth = .2
                ..happyEyes = cat ? 1 : 0;
            case _Idle.stretch:
              g
                ..stand = 1
                ..bow = 1
                ..happyEyes = 1;
            case _Idle.yawn:
              g
                ..mouth = 1
                ..eyeOpen = 0
                ..tongue = .4
                ..headLow = -.2;
            case _Idle.bow:
              g
                ..stand = 1
                ..bow = 1;
            case _Idle.sit:
            case _Idle.walk:
              break;
          }
        } else if (hungry > .4 || tired > .7) {
          g.lie = 1;
          if (hungry > .4 && math.sin(_t * .8) > .93) g.tongue = .7;
        }
      case _Mode.feeding:
        g
          ..earDroop = 0
          ..eyeOpen = 1
          ..headLow = 0
          ..pupil = 1.2
          ..headTilt = math.sin(_t * 1.4) * .07
          ..tongue = cat ? 0 : (math.sin(_t * 2.6) > .5 ? .9 : .2)
          ..mouth = cat ? 0 : .2;
      case _Mode.eating:
        final chewing = !cat || _modeT % 2.1 < 1.55;
        g
          ..headLow = 0
          ..earDroop = 0
          ..headDown = chewing ? 1 : .15
          ..eyeOpen = chewing ? .55 : 1
          ..tongue = 0
          ..mouth = chewing ? .25 + .25 * math.sin(_t * math.pi * 4.8).abs() : 0
          ..headTurn = 0;
        chew = chewing ? math.sin(_t * math.pi * 4.8) : 0;
      case _Mode.refusing:
        g
          ..headDown = _modeT < .7 ? .6 : 0
          ..headTurn = _modeT > .7 ? .95 : 0
          ..eyeOpen = _modeT > .7 ? .4 : 1
          ..mouth = 0
          ..tongue = 0;
      case _Mode.playing:
        g
          ..earDroop = 0
          ..eyeOpen = 1
          ..headLow = 0
          ..pupil = 1.25
          ..mouth = cat ? 0 : .5
          ..tongue = cat ? 0 : .9;
        if (_ballPhase == 2 && cat) {
          g
            ..stand = 1
            ..bow = .7
            ..headTurn = 0;
          a.walk += dt * 20;
          a.walkAmp = .25;
        }
        if (_ballPhase == 3) g.stand = 1;
      case _Mode.stroking:
        if (_strokingNow) {
          final dx = _finger == null ? 0.0 : (_finger!.dx - _stage.size.width / 2) / 90;
          final dy = _finger == null ? 0.0 : (_finger!.dy - (_stage.feet - 190 * _stage.unit * s.growth)) / 90;
          g
            ..happyEyes = 1
            ..eyeOpen = .4
            ..lean = _clamp(dx * .09, -.105, .105)
            ..headTurn = _clamp(dx, -1, 1)
            ..headLow = _clamp(-dy * .35, -.3, .4)
            ..tongue = cat ? 0 : 1
            ..mouth = cat ? 0 : .45
            ..earDroop = .25;
          a.gazeX = _clamp(dx, -1, 1);
          // an occasional head-bump toward the finger
          if (cat && math.sin(_t * 2.2) > .9) g.headLow += .35;
          a.sway = math.sin(_t * 9) * 2.5;
        } else {
          g
            ..eyeOpen = .65
            ..headTilt = .08;
        }
      case _Mode.sleeping:
        if (_sleepPhase == 1 || _sleepPhase == 2) {
          g
            ..stand = 0
            ..curl = _sleepPhase == 2 || _phaseT > .4 ? 1 : 0
            ..lie = 1
            ..eyeOpen = 0
            ..earDroop = .5
            ..mouth = 0
            ..tongue = 0
            ..headTurn = 0
            ..headTilt = 0
            ..headLow = 0;
        } else if (_sleepPhase == 3) {
          g
            ..stand = 1
            ..bow = 1
            ..headLow = 0
            ..earDroop = 0
            ..mouth = _phaseT > .5 ? 1 : 0
            ..eyeOpen = _phaseT > .5 ? 0 : .5;
        }
      case _Mode.clothes:
        g
          ..earDroop = 0
          ..eyeOpen = 1
          ..headLow = 0;
    }
    if (_t < _happyUntil && _mode == _Mode.idle) {
      g
        ..lie = 0
        ..earDroop = 0
        ..eyeOpen = 1
        ..headLow = 0
        ..happyEyes = 1
        ..tongue = cat ? 0 : .9
        ..mouth = cat ? 0 : .4;
    }
    if (_t < _lickUntil) {
      g
        ..tongue = .9
        ..mouth = .15 + .1 * math.sin(_t * 14);
    }
    if (_t < _sighUntil && _mode == _Mode.stroking && !_strokingNow) {
      g
        ..happyEyes = 1
        ..headLow = .25;
    }
    // ≈ 400ms cross-fade between poses; rigs switch at the midpoint
    final k = math.min(1.0, dt * 8.5);
    s.pose.approach(g, k);
    a.chew = chew;
  }

  void _updateEating(double dt) {
    final p = _pet!;
    final f = _food!;
    final s = _scene;
    if (_walkTo(Offset.zero, 130, dt)) {
      _modeT = 0;
      return;
    }
    s.bowlAlpha = math.min(1, _modeT / .35);
    if (_modeT < .45) return;
    final chewing = !_breed.isCat || _modeT % 2.1 < 1.55;
    if (_eatProgress < 1 && chewing) {
      final step = math.min(1 - _eatProgress, dt / _eatDuration);
      _eatProgress += step;
      final happy = f.kind == _FoodKind.fish && _breed.isCat ? 10 : f.happy;
      p.addStats(hunger: f.hunger * step, happiness: happy * step);
      s.bowlLevel = 1 - _eatProgress;
      if (_rand.nextDouble() < dt * 7) {
        final o = _screenOf(Offset((_rand.nextDouble() - .5) * 50, -18));
        _spawn(_Particle(2, o, Offset((_rand.nextDouble() - .5) * 80, -40 - _rand.nextDouble() * 40), .6, 2, '', const Color(0xFF9A6133)));
      }
    }
    if (_eatProgress >= 1) {
      _lickUntil = _t + 1.1;
      _happyUntil = _t + 2.6;
      _bowlFade = 2.2;
      _hearts(_headPoint, 6);
      _earn(5);
      _completeCare('feed');
      setState(() => _enter(_Mode.idle));
    }
  }

  void _throwBall([Offset? from]) {
    final reach = math.min(_reach, 120.0);
    final side = _ballTo.dx > 0 ? -1.0 : 1.0;
    _ballFrom = from ?? _scene.ball ?? const Offset(120, 8);
    _ballTo = Offset(side * (reach * .5 + _rand.nextDouble() * reach * .5), 4 + _rand.nextDouble() * 14);
    _ballPhase = 0;
    _phaseT = 0;
  }

  void _updatePlaying(double dt) {
    final p = _pet!;
    final s = _scene;
    final cat = _breed.isCat;
    // happiness +18, energy −6, hunger −3 across a session
    final step = math.min(dt / 22, 1 - _ballGain);
    _ballGain += step;
    p.addStats(happiness: 18 * step, energy: -6 * step, hunger: -3 * step);
    final ball = s.ball ?? _ballTo;
    switch (_ballPhase) {
      case 0: // ball flies and bounces
        final u = math.min(1.0, _phaseT / .7);
        s.ball = Offset.lerp(_ballFrom, _ballTo, u)!;
        s.ballZ = u < .7 ? math.sin(u / .7 * math.pi) * 110 : math.sin((u - .7) / .3 * math.pi) * 24;
        s.ballRoll += dt * 9;
        if (u >= 1) {
          s.ballZ = 0;
          _ballPhase = cat ? 2 : 1;
          _phaseT = 0;
        }
      case 1: // chase
        final side = s.pet.dx > ball.dx ? 1.0 : -1.0;
        final goal = Offset(_clamp(ball.dx + side * 46, -_reach, _reach), 0);
        if (!_walkTo(goal, cat ? 190 : 210, dt)) {
          _ballPhase = cat ? 4 : 3;
          _phaseT = 0;
          _sound.play();
        }
      case 2: // cat crouch and butt-wiggle
        s.anim.facing = ball.dx > s.pet.dx ? 1 : -1;
        if (_phaseT > .6) {
          _ballPhase = 1;
          _phaseT = 0;
          _jumpT = 0;
        }
      case 3: // dog carries the ball back
        final moving = _walkTo(Offset.zero, 130, dt);
        s.ball = s.pet + Offset(s.anim.facing * 92 * s.growth, 6);
        s.ballZ = moving ? 92 * s.growth : math.max(0, 92 * s.growth * (1 - (_phaseT - .2) * 3));
        if (!moving && _phaseT > .9) {
          s.ballZ = 0;
          s.ball = const Offset(62, 14);
          _jumpT = 0;
          _ballPhase = 5;
          _phaseT = 0;
        }
      case 4: // cat bats the ball
        if (_phaseT < .9) {
          s.ball = ball + Offset(s.anim.facing * dt * 40 * (1 - _phaseT), 0);
          s.ballRoll += s.anim.facing * dt * 7;
          s.pose.lick = math.max(0, math.sin(_phaseT * 12)) * .7;
        } else {
          _ballPhase = 5;
          _phaseT = 0;
        }
      default:
        _walkTo(Offset.zero, 120, dt);
        if (_phaseT > 1.1) _throwBall();
    }
    if (p.happiness >= 100 && _modeT > 3 || _modeT > 25) setState(_stopPlaying);
  }

  void _stopPlaying() {
    final completed = _modeT >= 6;
    _enter(_Mode.idle);
    _ballPhase = 0;
    _idle = _breed.isCat ? _Idle.lick : _Idle.sit;
    _idleUntil = _t + 3.5;
    _nextIdle = _t + 9;
    _happyUntil = _breed.isCat ? 0 : _t + 2.5;
    _scene.ballZ = 0;
    if (completed) {
      _earn(5);
      _completeCare('play');
    }
  }

  void _updateStroking(double dt) {
    final p = _pet!;
    if (_strokingNow && _finger != null) {
      _strokeIdle = 0;
      _strokeTime += dt;
      final gain = math.min(dt, 12 - _strokeGain);
      if (gain > 0) {
        _strokeGain += gain;
        p.addStats(happiness: gain);
      }
      _strokeHeartClock += dt;
      if (_strokeHeartClock > .28) {
        _strokeHeartClock = 0;
        _spawn(_Particle(0, _finger! + Offset((_rand.nextDouble() - .5) * 26, -14), Offset((_rand.nextDouble() - .5) * 20, -46), 1, 13));
        _haptic(1);
      }
    } else {
      _strokeIdle += dt;
      if (_strokeIdle > 2.5) setState(_stopStroking);
    }
  }

  void _stopStroking() {
    final enough = _strokeTime >= 1;
    _strokingNow = false;
    _enter(_Mode.idle);
    if (enough && _t - _strokeHeartAt >= 20) {
      _strokeHeartAt = _t;
      _earn(2);
      _completeCare('stroke');
    }
    _strokeTime = 0;
    _strokeGain = 0;
  }

  void _updateSleeping(double dt) {
    final p = _pet!;
    final s = _scene;
    switch (_sleepPhase) {
      case 0:
        if (!_walkTo(_bedSpot, 110, dt)) {
          _sleepPhase = 1;
          _phaseT = 0;
        }
      case 1: // cats circle once, dogs flop down
        _scene.pet = _bedSpot;
        if (_breed.isCat && _phaseT < .4) s.spin = math.cos(_phaseT / .4 * math.pi * 2);
        if (_phaseT > (_breed.isCat ? .9 : .6)) {
          _sleepPhase = 2;
          _phaseT = 0;
          _sound.sleep();
        }
      case 2:
        s.pet = _bedSpot;
        s.blanket = math.min(1, _phaseT / .8);
        _slept += dt;
        p.addStats(energy: 4 * dt, happiness: .3 * dt);
        _zClock += dt;
        if (_zClock > 1.8) {
          _zClock = 0;
          _spawn(_Particle(1, _screenOf(s.pet + Offset(-40 * s.growth, -150 * s.growth)), const Offset(12, -28), 2.4, 22));
        }
        if (p.energy >= 100) setState(() => _wake(auto: true));
      case 3:
        s.blanket = math.max(0, 1 - _phaseT * 3);
        if (_phaseT > 1.4) {
          _sleepPhase = 4;
          _phaseT = 0;
        }
      default:
        if (!_walkTo(Offset.zero, 110, dt)) {
          _happyUntil = _t + 2;
          setState(() => _enter(_Mode.idle));
          _resetIdle();
        }
    }
  }

  void _wake({bool auto = false}) {
    if (!_asleep || _sleepPhase >= 3) return;
    final p = _pet!;
    _sleepPhase = 3;
    _phaseT = 0;
    _scene.blanket = 0;
    _haptic(2);
    _sound.wake();
    p.addStats(happiness: 2);
    // Full reward for a finished sleep; proportional when woken early.
    final gained = p.energy - _energyAtSleep;
    final need = math.max(1.0, 100 - _energyAtSleep);
    if (_slept >= 10 || (auto && gained >= 25)) {
      _earn(math.max(1, (10 * _clamp(gained / need, 0, 1)).round()));
      _completeCare('sleep');
    }
  }

  void _updateParticles(double dt) {
    final ps = _scene.particles;
    for (final q in ps) {
      q.life += dt;
      q.pos += q.vel * dt;
      if (q.kind == 2) q.vel += Offset(0, 260 * dt);
    }
    ps.removeWhere((q) => q.life >= q.max);
  }

  void _updateHud(double dt) {
    final p = _pet!;
    final k = math.min(1.0, dt * 6);
    double step(double a, double b) => (a - b).abs() < .15 ? b : _mix(a, b, k);
    final before = (_shownHunger, _shownEnergy, _shownHappy, _shownHearts.round());
    _shownHunger = step(_shownHunger, p.hunger);
    _shownEnergy = step(_shownEnergy, p.energy);
    _shownHappy = step(_shownHappy, p.happiness);
    _shownHearts = step(_shownHearts, p.hearts.toDouble());
    final changed = before != (_shownHunger, _shownEnergy, _shownHappy, _shownHearts.round());
    final pulsing = math.min(math.min(_shownHunger, _shownEnergy), _shownHappy) < 25;
    if (changed || pulsing) _hud.value++;
  }

  // ───────────── effects & economy ─────────────

  Offset _screenOf(Offset units) => Offset(_stage.size.width / 2 + _stage.orbit.dx + units.dx * _stage.unit, _stage.feet + units.dy * _stage.unit);

  double get _petScale => _stage.unit * _scene.growth * _breed.size;

  Offset get _petBase => _screenOf(_scene.pet);

  Offset get _headPoint => _petBase + Offset(0, -215 * _petScale);

  Rect get _petRect {
    final s = _petScale;
    final base = _petBase;
    final curled = _scene.pose.curl > .5;
    final w = math.max(160.0, (curled ? 250 : 210) * s);
    final h = math.max(160.0, (curled ? 170 : 290) * s);
    return Rect.fromLTWH(base.dx - w / 2, base.dy - h + 14, w, h);
  }

  bool _hitsPet(Offset o) {
    final r = _petRect;
    final dx = (o.dx - r.center.dx) / (r.width / 2), dy = (o.dy - r.center.dy) / (r.height / 2);
    return dx * dx + dy * dy <= 1.05;
  }

  void _spawn(_Particle q) {
    final ps = _scene.particles;
    if (ps.length >= 24) ps.removeAt(0);
    ps.add(q);
  }

  void _hearts(Offset at, int n) {
    for (var i = 0; i < n; i++) {
      _spawn(_Particle(0, at + Offset((_rand.nextDouble() - .5) * 90, (_rand.nextDouble() - .5) * 36), Offset((_rand.nextDouble() - .5) * 34, -36 - _rand.nextDouble() * 42), .9 + _rand.nextDouble() * .2, 11 + _rand.nextDouble() * 9));
    }
  }

  void _earn(int n) {
    final p = _pet!;
    p.hearts += n;
    final r = _petRect;
    _spawn(_Particle(3, Offset(_clamp(r.right - 20, 40, _stage.size.width - 40), r.top + r.height * .24), const Offset(0, -30), 1.5, 14, '+${_fa(n)}'));
    _haptic(1);
  }

  void _completeCare(String type) {
    final p = _pet!;
    if (p.care(type)) {
      _jumpT = 0;
      for (var i = 0; i < 9; i++) {
        _spawn(_Particle(4, _headPoint + Offset((_rand.nextDouble() - .5) * 150, _rand.nextDouble() * 120 - 40), const Offset(0, -18), 1.2, 9 + _rand.nextDouble() * 7));
      }
      _hearts(_headPoint, 5);
    }
    if (p.sharedCareToday < p.sharedCareGoal) {
      p.sharedCareToday++;
      // Backend: partner care increments arrive here through shared sync.
      final milestone = p.sharedCareToday == p.sharedCareGoal;
      if (milestone && _claimedMilestones.add(p.sharedCareToday)) {
        _earn(20);
        _hearts(Offset(_stage.size.width - 110, _stage.size.height - 170), 6);
      }
    }
    if (mounted) setState(() {});
  }

  void _noHearts() {
    _messenger.currentState
      ?..clearSnackBars()
      ..showSnackBar(_snack('قلب کافی نداری؛ با مراقبت از پتت قلب بگیر'));
  }

  SnackBar _snack(String text) => SnackBar(
        content: Text(text, textDirection: TextDirection.rtl, textAlign: TextAlign.center),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Ui.ink.o(.92),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        duration: const Duration(seconds: 2),
      );

  // ───────────── state machine ─────────────

  void _enter(_Mode m) {
    _mode = m;
    _modeT = 0;
    _phaseT = 0;
    if (m == _Mode.idle) _resetIdle();
  }

  /// Leaves whatever activity is running and returns to idle cleanly.
  void _closeActivity() {
    switch (_mode) {
      case _Mode.feeding:
        _enter(_Mode.idle);
      case _Mode.eating:
      case _Mode.refusing:
        _bowlFade = .6; // keeps the filled portion
        _enter(_Mode.idle);
      case _Mode.playing:
        _stopPlaying();
      case _Mode.stroking:
        _stopStroking();
      case _Mode.clothes:
        _preview.clear();
        _enter(_Mode.idle);
      case _Mode.idle:
      case _Mode.sleeping:
        break;
    }
  }

  void _onAction(int i) {
    if (_sheet != _Sheet.none || _pet == null) return;
    if (_asleep && i != 3 && _sleepPhase == 2) {
      _earT = 0; // disabled buttons only earn a tiny ear twitch
    }
    if (_asleep || _mode == _Mode.clothes) return;
    _haptic(0);
    setState(() {
      final was = _mode;
      final target = const [_Mode.feeding, _Mode.playing, _Mode.stroking, _Mode.sleeping, _Mode.clothes][i];
      final same = was == target || i == 0 && (was == _Mode.eating || was == _Mode.refusing);
      _closeActivity();
      if (same) return;
      _orbiting = false;
      _orbitGoal = Offset.zero;
      switch (i) {
        case 0:
          _scene.ball = null;
          _enter(_Mode.feeding);
        case 1:
          if (_pet!.energy <= 10) {
            _playShake++;
            _idle = _Idle.yawn;
            _idleUntil = _t + 1.4;
            _nextIdle = _t + 1.5;
            return;
          }
          _enter(_Mode.playing);
          _scene.bowlAlpha = 0;
          _ballGain = 0;
          _scene.ball ??= const Offset(120, 8);
          _throwBall();
          _haptic(2);
          _sound.play();
        case 2:
          _enter(_Mode.stroking);
          _strokeIdle = 0;
          _strokeTime = 0;
          _strokeGain = 0;
        case 3:
          _enter(_Mode.sleeping);
          _sleepPhase = 0;
          _slept = 0;
          _zClock = 1.2;
          _energyAtSleep = _pet!.energy;
          _scene.ball = null;
          _scene.bowlAlpha = 0;
          _bowlFade = 0;
        case 4:
          _preview.clear();
          _scene.ball = null;
          _enter(_Mode.clothes);
      }
    });
  }

  void _chooseFood(int i) {
    if (_mode != _Mode.feeding) return; // no double start / double spend
    final f = _foods[i];
    final p = _pet!;
    _haptic(0);
    if (f.locked) {
      _openPremium(f.name, 'خوراکی');
      return;
    }
    if (p.hunger > 90) {
      setState(() {
        _scene.bowlKind = f.kind;
        _scene.bowlLevel = 1;
        _enter(_Mode.refusing);
      });
      return;
    }
    if (!p.spend(f.price)) {
      setState(() {
        _foodShake++;
        _foodShakeIndex = i;
      });
      _noHearts();
      return;
    }
    setState(() {
      _food = f;
      _eatProgress = 0;
      _eatDuration = 2.5 + 2.5 * f.hunger / 60;
      _scene.bowlKind = f.kind;
      _scene.bowlLevel = 1;
      _bowlFade = 0;
      _enter(_Mode.eating);
    });
    _haptic(2);
    _sound.eat();
  }

  void _petTap(Offset at) {
    if (_asleep) {
      if (_sleepPhase == 2) {
        _earT = 0;
        _earSide = _rand.nextBool() ? -1 : 1;
        for (final q in _scene.particles) {
          if (q.kind == 1) q.vel = Offset(-q.vel.dx * 1.6, q.vel.dy);
        }
      }
      return;
    }
    if (_mode != _Mode.idle) return;
    _haptic(1);
    _sound.happy();
    _taps.add(_t);
    _taps.removeWhere((x) => _t - x > 1.2);
    final excited = _taps.length >= 3;
    if (excited) {
      _taps.clear();
      _spinT = 0;
    } else {
      _jumpT = 0;
    }
    _resetIdle();
    _excitedUntil = _t + 1.5;
    _happyUntil = _t + 1.2;
    _earT = 0;
    _hearts(_headPoint, excited ? 8 : 5 + _rand.nextInt(2));
    if (_t - _tapGainWindow > 60) {
      _tapGainWindow = _t;
      _tapGain = 0;
    }
    if (_tapGain < 6) {
      _tapGain++;
      _pet!.addStats(happiness: 1);
    }
    if (_t - _tapHeartAt >= 30) {
      _tapHeartAt = _t;
      _earn(1);
    }
  }

  // ───────────── gestures ─────────────

  void _onTapUp(TapUpDetails d) {
    if (_sheet != _Sheet.none) return;
    final o = d.localPosition;
    if (_mode == _Mode.playing && _scene.ball != null) {
      final b = _screenOf(_scene.ball!) - Offset(0, (17 + _scene.ballZ) * _stage.unit);
      if ((o - b).distance < 34) {
        _haptic(0);
        _throwBall();
        return;
      }
    }
    if (_hitsPet(o)) {
      _petTap(o);
      return;
    }
    if (_mode == _Mode.feeding || _mode == _Mode.eating) {
      setState(_closeActivity);
      return;
    }
    if (_t - _lastBgTap < .32) {
      _orbiting = false;
      _orbitGoal = Offset.zero;
      _stage.orbit = Offset.lerp(_stage.orbit, Offset.zero, .5)!;
      _lastBgTap = -9;
      return;
    }
    _lastBgTap = _t;
    if (_mode == _Mode.idle && _pet!.happiness > 75 && (o - _petRect.center).distance < _petRect.width) {
      _idle = _Idle.bow;
      _idleUntil = _t + 1.3;
      _nextIdle = _t + 7;
    }
  }

  bool get _orbitAllowed => _sheet == _Sheet.none && (_mode == _Mode.idle || _mode == _Mode.playing || _mode == _Mode.stroking);

  void _onPanStart(DragStartDetails d) {
    if (_sheet != _Sheet.none) return;
    final o = d.localPosition;
    _dragOnPet = _hitsPet(o);
    if (_dragOnPet) {
      if (_mode == _Mode.idle) {
        setState(() {
          _enter(_Mode.stroking);
          _strokeTime = 0;
          _strokeGain = 0;
          _strokeIdle = 0;
        });
      }
      if (_mode == _Mode.stroking) {
        _strokingNow = true;
        _finger = o;
      }
    } else if (_orbitAllowed) {
      _orbiting = true;
      _orbitGoal = _stage.orbit;
    }
  }

  void _onPanUpdate(DragUpdateDetails d) {
    if (_dragOnPet) {
      if (_mode == _Mode.stroking) {
        _finger = d.localPosition;
        _strokingNow = _hitsPet(d.localPosition);
      }
    } else if (_orbiting && _orbitAllowed) {
      final g = _orbitGoal + d.delta * .35;
      _orbitGoal = Offset(_clamp(g.dx, -28, 28), _clamp(g.dy, -10, 10));
    }
  }

  void _onPanEnd() {
    if (_strokingNow) _sighUntil = _t + .8;
    _strokingNow = false;
    _orbiting = false;
    _dragOnPet = false;
  }

  // ───────────── navigation ─────────────

  void _handleBack() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (_sheet != _Sheet.none) {
      setState(() => _sheet = _Sheet.none);
    } else if (_view == _View.naming) {
      setState(() => _view = _View.selection);
    } else if (_view == _View.selection) {
      if (_pet != null) {
        setState(() => _view = _View.room);
      } else {
        _leave();
      }
    } else if (_mode != _Mode.idle && _mode != _Mode.sleeping) {
      setState(_closeActivity);
    } else {
      _leave();
    }
  }

  void _leave() {
    if (_backGuard) return;
    _backGuard = true;
    try {
      widget.onBack();
    } finally {
      _backGuard = false;
    }
  }

  void _openPremium(String name, String kind) {
    if (_sheet != _Sheet.none) return;
    setState(() {
      _premiumName = name;
      _premiumKind = kind;
      _sheet = _Sheet.premium;
    });
  }

  void _openRename() {
    if (_asleep) return;
    setState(() {
      _nameCtl.text = _pet!.name;
      _nameError = false;
      _sheet = _Sheet.rename;
    });
  }

  bool _validName() {
    if (_nameCtl.text.trim().isNotEmpty) return true;
    setState(() {
      _nameError = true;
      _nameShake++;
    });
    return false;
  }

  void _startLife() {
    final id = _picked[_tab];
    if (_view != _View.naming || id == null || !_validName()) return;
    final b = _breedById(id);
    FocusManager.instance.primaryFocus?.unfocus();
    _haptic(2);
    setState(() {
      // Changing pet starts a new baby but keeps the hearts balance.
      final hearts = _pet?.hearts ?? 240;
      _pet = PetState(breedId: b.id, species: b.species.name, name: _nameCtl.text.trim(), hearts: hearts);
      _view = _View.room;
      _enter(_Mode.idle);
      _preview.clear();
      _scene
        ..pet = Offset.zero
        ..growth = .55
        ..ball = null
        ..bowlAlpha = 0
        ..blanket = 0
        ..particles.clear();
      _scene.pose.approach(_Pose(), 1);
      _stage.size = Size.zero;
      _sleepDim = 0;
      _refreshLight();
      _shownHunger = _pet!.hunger;
      _shownEnergy = _pet!.energy;
      _shownHappy = _pet!.happiness;
      _shownHearts = hearts.toDouble();
      _happyUntil = _t + 2.5;
    });
  }

  // ───────────── build ─────────────

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _handleBack();
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.15,
          child: ScaffoldMessenger(
            key: _messenger,
            child: Scaffold(
              backgroundColor: Ui.pearl,
              resizeToAvoidBottomInset: false,
              body: LayoutBuilder(builder: (context, box) {
                final size = Size(box.maxWidth, box.maxHeight);
                return Stack(children: [
                  Positioned.fill(
                    child: switch (_view) {
                      _View.selection => _selection(context, size),
                      _View.naming => _naming(context),
                      _View.room => _room(context, size),
                    },
                  ),
                  if (_sheet != _Sheet.none) Positioned.fill(child: _sheetLayer(context)),
                ]);
              }),
            ),
          ),
        ),
      ),
    );
  }

  Widget _background(Widget child) => DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Ui.pearl, const Color(0xFFF6ECDF), Ui.light])),
        child: child,
      );

  // ── selection ──

  Widget _selection(BuildContext context, Size size) {
    final pad = MediaQuery.paddingOf(context);
    final chosen = _picked[_tab];
    final list = _breeds.where((b) => b.species == _tab).toList();
    return _background(Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Column(children: [
          SizedBox(height: pad.top + 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(children: [
              _circleButton(Icons.chevron_right, 'برگشت', _handleBack, ltr: true, key: const Key('back')),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text('پت خودت را انتخاب کن', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Ui.ink)),
                ),
              ),
              const SizedBox(width: 44),
            ]),
          ),
          if (size.height > 620)
            Text('با هم یک هم‌قدم کوچولو انتخاب کنید', style: TextStyle(fontSize: 12.5, color: Ui.muted)),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _Frost(
              radius: 23,
              child: SizedBox(
                height: 46,
                child: Row(children: [_tabButton(Species.dog, 'سگ'), _tabButton(Species.cat, 'گربه')]),
              ),
            ),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (child, a) => FadeTransition(opacity: a, child: SlideTransition(position: Tween(begin: const Offset(.05, 0), end: Offset.zero).animate(a), child: child)),
              child: GridView.builder(
                key: ValueKey(_tab),
                padding: const EdgeInsets.all(12),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 260,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  mainAxisExtent: (math.min(size.width, 520.0) - 36) / 2 / 1.05 + 40,
                ),
                itemCount: list.length,
                itemBuilder: (_, i) => _breedCard(list[i], chosen == list[i].id),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12, 6, 12, pad.bottom + 10),
            child: _primaryButton(
              'انتخاب این پت',
              chosen == null
                  ? null
                  : () {
                      _haptic(0);
                      setState(() {
                        _view = _View.naming;
                        _nameError = false;
                        _nameCtl.clear();
                      });
                    },
              icon: Icons.pets,
              key: const Key('choose'),
            ),
          ),
        ]),
      ),
    ));
  }

  Widget _tabButton(Species s, String label) {
    final on = _tab == s;
    final color = on ? _white : Ui.ink;
    return Expanded(
      child: _Tap(
        key: Key('tab-${s.name}'),
        label: label,
        onTap: () {
          _haptic(0);
          setState(() => _tab = s);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(color: on ? Ui.ink : Ui.ink.o(0), borderRadius: BorderRadius.circular(23)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (s == Species.dog) Icon(Icons.pets, size: 18, color: color) else CustomPaint(size: const Size(18, 18), painter: _CatIconPainter(color)),
            const SizedBox(width: 7),
            Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color)),
          ]),
        ),
      ),
    );
  }

  Widget _breedCard(Breed b, bool selected) => _Tap(
        key: Key('breed-${b.id}'),
        label: b.name,
        onTap: () {
          _haptic(0);
          if (b.locked) {
            _openPremium(b.name, 'نژاد');
          } else {
            setState(() => _picked[b.species] = b.id);
          }
        },
        child: AnimatedScale(
          scale: selected ? 1.02 : 1,
          duration: const Duration(milliseconds: 180),
          child: Container(
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: selected ? Ui.primary : (b.locked ? _goldA : _white.o(.65)), width: selected ? 2 : 1),
            ),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), color: _white.o(.8), boxShadow: [BoxShadow(color: _black.o(.10), blurRadius: 18, offset: const Offset(0, 6))]),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Column(children: [
                Expanded(
                  child: Stack(fit: StackFit.expand, children: [
                    const DecoratedBox(decoration: BoxDecoration(gradient: RadialGradient(radius: .85, colors: [Color(0xFFF7EFE3), Color(0xFFEADFCB)]))),
                    RepaintBoundary(child: CustomPaint(painter: _PortraitPainter(b, lockable: true))),
                    if (b.locked) ...[
                      ColoredBox(color: _black.o(.18)),
                      ColoredBox(color: const Color(0xFF808080).o(.10)),
                      Center(child: _goldLock()),
                      Positioned(top: 8, left: 8, child: _specialBadge()),
                    ],
                    if (selected)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: Ui.primary, shape: BoxShape.circle),
                          child: const Icon(Icons.check, color: _white, size: 17),
                        ),
                      ),
                  ]),
                ),
                SizedBox(
                  height: 40,
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(b.name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Ui.ink)),
                    ),
                  ),
                ),
              ]),
            ),
          ),
        ),
      );

  // ── naming ──

  Widget _nameEditor(VoidCallback submit) => Column(mainAxisSize: MainAxisSize.min, children: [
        _Shake(
          trigger: _nameShake,
          child: SizedBox(
            height: 54,
            child: Material(
              color: _white.o(.78),
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: TextField(
                  key: const Key('nameField'),
                  controller: _nameCtl,
                  maxLength: 16,
                  textAlign: TextAlign.center,
                  textInputAction: TextInputAction.done,
                  scrollPadding: const EdgeInsets.only(bottom: 160),
                  onSubmitted: (_) => submit(),
                  onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
                  onChanged: (_) {
                    if (_nameError) setState(() => _nameError = false);
                  },
                  style: TextStyle(fontSize: 15, color: Ui.ink),
                  decoration: InputDecoration(border: InputBorder.none, counterText: '', isDense: true, hintText: 'مثلاً بادی', hintStyle: TextStyle(fontSize: 15, color: Ui.muted)),
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: 22, child: _nameError ? Center(child: Text('یک اسم برای پتت بگذار', style: TextStyle(fontSize: 12, color: Ui.wine))) : null),
        Wrap(alignment: WrapAlignment.center, spacing: 8, children: [
          for (final n in const ['بادی', 'پنبه', 'موکا', 'لونا', 'تدی', 'برفی'])
            _Tap(
              key: Key('chip-$n'),
              label: n,
              onTap: () {
                _haptic(0);
                setState(() {
                  _nameCtl.text = n;
                  _nameError = false;
                });
              },
              child: SizedBox(
                height: 44,
                child: Center(
                  widthFactor: 1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(color: _white.o(.7), borderRadius: BorderRadius.circular(999), border: Border.all(color: Ui.ink.o(.1))),
                    child: Text(n, style: TextStyle(fontSize: 13, color: Ui.ink)),
                  ),
                ),
              ),
            ),
        ]),
      ]);

  Widget _naming(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    final b = _breedById(_picked[_tab] ?? 'golden');
    return _background(GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(12, pad.top + 8, 12, math.max(inset, pad.bottom) + 16),
            child: Column(children: [
              Align(alignment: AlignmentDirectional.centerStart, child: _circleButton(Icons.chevron_right, 'برگشت', _handleBack, ltr: true, key: const Key('back'))),
              Container(
                width: 220,
                height: 230,
                decoration: BoxDecoration(
                  gradient: const RadialGradient(radius: .8, colors: [Color(0xFFF7EFE3), Color(0xFFEADFCB)]),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(110), bottom: Radius.circular(24)),
                  border: Border.all(color: _white, width: 3),
                  boxShadow: [BoxShadow(color: _black.o(.10), blurRadius: 18, offset: const Offset(0, 6))],
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(107), bottom: Radius.circular(21)),
                  child: CustomPaint(painter: _PortraitPainter(b)),
                ),
              ),
              const SizedBox(height: 16),
              Text('اسم پتت را بگذار', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Ui.ink)),
              const SizedBox(height: 14),
              _nameEditor(_startLife),
              const SizedBox(height: 18),
              _primaryButton('شروع زندگی با پت', _startLife, key: const Key('start')),
            ]),
          ),
        ),
      ),
    ));
  }

  // ── room ──

  // Photo-realistic scene assets (proof of quality: Golden Retriever first;
  // other breeds keep the code-drawn animal until their photos are made).
  String? get _photoAsset {
    if (_breed.id != 'golden' || _mode == _Mode.clothes) return null;
    final p = _pet;
    if (_mode == _Mode.sleeping) return 'sleeping';
    if (_mode == _Mode.eating) return 'eating';
    if (p != null && _mode == _Mode.idle && (p.hunger < 35 || p.happiness < 30)) {
      return 'sad';
    }
    return 'idle';
  }

  Widget _photoScene(String asset) => AnimatedSwitcher(
        duration: const Duration(milliseconds: 650),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: AnimatedBuilder(
          key: ValueKey(asset),
          animation: _frame,
          builder: (_, child) {
            final amp = _mode == _Mode.playing ? .02 : .008;
            final scale = 1 + amp * math.sin(_t * 2 * math.pi / 3.2);
            return Transform.scale(scale: scale, alignment: Alignment.bottomCenter, child: child);
          },
          child: Image.memory(base64Decode(petPhotoAssets[asset]!), fit: BoxFit.cover, width: double.infinity, height: double.infinity, gaplessPlayback: true),
        ),
      );

  Widget _room(BuildContext context, Size size) {
    final pad = MediaQuery.paddingOf(context);
    final w = size.width, h = size.height;
    final narrow = w < 360;
    final uiW = math.min(w, 520.0);
    final side = (w - uiW) / 2;
    final actionBottom = pad.bottom + 10;
    const actionH = 84.0;
    final panelH = math.max(math.min(h * .46, 420.0), math.min(250.0, h * .6));
    final cardBottom = pad.top + 8 + 56 + 8 + 78;

    // The stage shifts up and scales down so no panel ever covers the animal.
    final bottomUi = switch (_mode) {
      _Mode.clothes => panelH + 8,
      _Mode.feeding || _Mode.eating || _Mode.refusing => actionBottom + actionH + 104 + 54,
      _ => actionBottom + actionH + 44 + 14,
    };
    var top = cardBottom + 4;
    if (h < 500) top = pad.top + 68; // landscape: the side card leaves the middle free
    final feet = math.max(top + 60, math.min(h * .72, h - bottomUi));
    final unit = math.max(.18, math.min(uiW / 390 * 1.27, (feet - top) / (318 * _breed.size)));
    _targetFeet = feet;
    _targetUnit = unit;
    if (_stage.size != size) {
      _stage
        ..size = size
        ..feet = feet
        ..unit = unit;
      _scene.worn = _outfit();
    }

    final textStyle = Theme.of(context).textTheme.bodyMedium ?? const TextStyle();
    final feeding = _mode == _Mode.feeding || _mode == _Mode.eating || _mode == _Mode.refusing;

    final photo = _photoAsset;
    if (photo != null) {
      for (final a in const ['idle', 'eating', 'sleeping', 'sad']) {
        precacheImage(MemoryImage(base64Decode(petPhotoAssets[a]!)), context);
      }
    }
    return Stack(children: [
      if (photo == null) Positioned.fill(child: RepaintBoundary(child: CustomPaint(painter: _RoomPainter(_stage, _roomTick)))),
      Positioned.fill(
        child: GestureDetector(
          key: const Key('stage'),
          behavior: HitTestBehavior.opaque,
          onTapUp: _onTapUp,
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: (_) => _onPanEnd(),
          onPanCancel: _onPanEnd,
          child: photo != null
              ? RepaintBoundary(child: _photoScene(photo))
              : RepaintBoundary(
                  child: ValueListenableBuilder<int>(
                    valueListenable: _roomTick,
                    builder: (_, __, child) => ColorFiltered(
                      // the animal shares the room light, but stays a little brighter
                      colorFilter: ColorFilter.mode(_stage.light.tint.mix(_white, .45), BlendMode.modulate),
                      child: child,
                    ),
                    child: CustomPaint(painter: _ActorPainter(_stage, _scene, _breed, textStyle, _frame), child: const SizedBox.expand()),
                  ),
                ),
        ),
      ),
      Positioned(top: pad.top + 8, left: side + 12, right: side + 12, child: RepaintBoundary(child: _topPill(narrow))),
      Positioned(top: pad.top + 72, right: side + 12, width: narrow ? 168 : 184, child: RepaintBoundary(child: _statusCard())),
      if (_mode == _Mode.idle || _mode == _Mode.playing || _mode == _Mode.stroking)
        Positioned(bottom: actionBottom + actionH + 6, right: side + 12, child: RepaintBoundary(child: _careCard())),
      if (_asleep && _sleepPhase < 3)
        Positioned(
          bottom: actionBottom + actionH + 6,
          left: 0,
          right: 0,
          child: Center(child: _wakeButton()),
        ),
      Positioned(
        bottom: actionBottom + actionH + 6,
        left: side,
        right: side,
        height: 104,
        child: IgnorePointer(
          ignoring: !feeding,
          child: AnimatedSlide(
            offset: feeding ? Offset.zero : const Offset(0, .6),
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOut,
            child: AnimatedOpacity(
              opacity: feeding ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              child: feeding ? _foodRow() : const SizedBox.shrink(),
            ),
          ),
        ),
      ),
      if (_mode != _Mode.clothes)
        Positioned(bottom: actionBottom, left: side + 6, right: side + 6, height: actionH, child: RepaintBoundary(child: _actions(narrow))),
      if (_mode == _Mode.clothes)
        Positioned(
          bottom: 0,
          left: side,
          right: side,
          height: panelH,
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 1, end: 0),
            duration: const Duration(milliseconds: 320),
            curve: Curves.easeOut,
            builder: (_, v, child) => FractionalTranslation(translation: Offset(0, v), child: child),
            child: RepaintBoundary(child: _clothesPanel(pad.bottom)),
          ),
        ),
    ]);
  }

  Widget _heartsPill() => AnimatedBuilder(
        animation: _hud,
        builder: (_, __) => Container(
          height: 34,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(color: _white.o(.45), borderRadius: BorderRadius.circular(999), border: Border.all(color: _white.o(.65))),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Icon(Icons.favorite, size: 17, color: Ui.primary),
            const SizedBox(width: 5),
            Text(_fa(_shownHearts), key: const Key('hearts'), style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Ui.ink)),
          ]),
        ),
      );

  Widget _topPill(bool narrow) {
    final p = _pet!;
    return _Frost(
      radius: 28,
      child: SizedBox(
        height: 54,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: narrow ? 4 : 7),
          child: Row(children: [
            _circleButton(Icons.chevron_right, 'برگشت', _leave, ltr: true, key: const Key('back')),
            const SizedBox(width: 4),
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFFF2E7D6), border: Border.all(color: _white, width: 2)),
              child: ClipOval(child: CustomPaint(painter: _PortraitPainter(_breed, avatar: true))),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _Tap(
                key: const Key('petName'),
                label: 'عوض کردن اسم',
                onTap: _openRename,
                child: SizedBox(
                  height: 48,
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Ui.ink, height: 1.35)),
                    if (!narrow) ...[
                      const SizedBox(height: 1),
                      Text(p.ageText, maxLines: 1, style: TextStyle(fontSize: 11, color: Ui.muted, height: 1.3)),
                    ],
                  ]),
                ),
              ),
            ),
            const SizedBox(width: 4),
            _heartsPill(),
            const SizedBox(width: 2),
            _circleButton(Icons.more_horiz, 'گزینه‌ها', () => setState(() => _sheet = _Sheet.menu), key: const Key('menu')),
          ]),
        ),
      ),
    );
  }

  Widget _statusCard() => _Frost(
        radius: 20,
        color: const Color(0x8CFFF6EA),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          child: AnimatedBuilder(
            animation: _hud,
            builder: (_, __) => Column(mainAxisSize: MainAxisSize.min, children: [
              _bar(null, _shownHunger, _hungerColor),
              const SizedBox(height: 4),
              _bar(Icons.bedtime_outlined, _shownEnergy, _energyColor),
              const SizedBox(height: 4),
              _bar(Icons.favorite_border, _shownHappy, _happyColor),
            ]),
          ),
        ),
      );

  Widget _bar(IconData? icon, double value, Color color) {
    final c = value < 25 ? const Color(0xFFE5484D) : (value <= 45 ? const Color(0xFFE8A13A) : color);
    final pulse = value < 25 ? .875 + .125 * math.sin(_t * math.pi * 2 / .9) : 1.0;
    return SizedBox(
      height: 18,
      child: Row(children: [
        Container(
          width: 22,
          height: 18,
          decoration: BoxDecoration(color: c.o(.18), borderRadius: BorderRadius.circular(9)),
          child: Center(child: icon == null ? _bowlIcon(16, Ui.ink.o(.85)) : Icon(icon, size: 16, color: Ui.ink.o(.85))),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Container(
            height: 7,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color.alphaBlend(_black.o(.08), _white.o(.55)), _white.o(.55)]),
            ),
            child: FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: _clamp(value / 100, 0, 1),
              child: Opacity(opacity: pulse, child: DecoratedBox(decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(4)))),
            ),
          ),
        ),
        const SizedBox(width: 4),
        SizedBox(
          width: 34,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerEnd,
            child: Text('${_fa(value)}٪', maxLines: 1, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Ui.ink, height: 1.3)),
          ),
        ),
      ]),
    );
  }

  Widget _avatar(Color color) => Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: _white, width: 1.5)),
        child: const Icon(Icons.person_outline, size: 17, color: _white),
      );

  Widget _careCard() {
    final p = _pet!;
    return _Frost(
      radius: 22,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 240),
        child: SizedBox(
          height: 42,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                width: 46,
                height: 28,
                child: Stack(children: [
                  Positioned(right: 0, child: _avatar(Ui.ruby)),
                  Positioned(right: 18, child: _avatar(const Color(0xFF7F93B8))),
                ]),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('مراقبت مشترک امروز', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Ui.ink, height: 1.35)),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Text('${_fa(p.sharedCareToday)} از ${_fa(p.sharedCareGoal)}', key: const Key('care'), style: TextStyle(fontSize: 11, color: Ui.muted, height: 1.35)),
                    const SizedBox(width: 6),
                    for (var i = 0; i < p.sharedCareGoal; i++)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsetsDirectional.only(end: 3),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: i < p.sharedCareToday ? Ui.primary : Ui.ink.o(.18)),
                      ),
                  ]),
                ]),
              ),
              const SizedBox(width: 4),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _wakeButton() => _Tap(
        key: const Key('wake'),
        label: 'بیدار کردن',
        onTap: () => setState(_wake),
        child: _Frost(
          radius: 22,
          color: const Color(0x99FFF6EA),
          child: SizedBox(
            height: 44,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(Icons.bedtime_outlined, size: 19, color: Ui.ink.o(.85)),
                const SizedBox(width: 8),
                Text('بیدار کردن', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Ui.ink)),
              ]),
            ),
          ),
        ),
      );

  Widget _actions(bool narrow) {
    const items = [
      (null, 'غذا'),
      (Icons.sports_baseball_outlined, 'بازی'),
      (Icons.back_hand_outlined, 'نوازش'),
      (Icons.bedtime_outlined, 'خواب'),
      (Icons.checkroom_outlined, 'لباس'),
    ];
    final active = switch (_mode) {
      _Mode.feeding || _Mode.eating || _Mode.refusing => 0,
      _Mode.playing => 1,
      _Mode.stroking => 2,
      _Mode.sleeping => 3,
      _Mode.clothes => 4,
      _Mode.idle => -1,
    };
    final d = narrow ? 48.0 : 52.0;
    return Row(children: [
      for (var i = 0; i < items.length; i++)
        Expanded(
          child: _Shake(
            trigger: i == 1 ? _playShake : 0,
            child: Opacity(
              opacity: _asleep && i != 3 ? .45 : 1,
              child: _Tap(
                key: Key('action-$i'),
                label: items[i].$2,
                onTap: () => _onAction(i),
                child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
                  SizedBox(
                    width: d,
                    height: d,
                    child: _Frost(
                      radius: d / 2,
                      color: active == i ? const Color(0xBFFFFFFF) : const Color(0x94FFFFFF),
                      selected: active == i,
                      child: Center(
                        child: items[i].$1 == null
                            ? _bowlIcon(26, active == i ? Ui.primary : Ui.ink.o(.85))
                            : Icon(items[i].$1, size: 24, color: active == i ? Ui.primary : Ui.ink.o(.85)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    decoration: BoxDecoration(color: _white.o(.6), borderRadius: BorderRadius.circular(999)),
                    child: Text(items[i].$2, style: TextStyle(fontSize: 11, fontWeight: active == i ? FontWeight.w700 : FontWeight.w500, color: active == i ? Ui.primary : Ui.ink, height: 1.35)),
                  ),
                  const SizedBox(height: 3),
                  Container(width: 4, height: 4, decoration: BoxDecoration(shape: BoxShape.circle, color: active == i ? Ui.primary : Ui.primary.o(0))),
                ]),
              ),
            ),
          ),
        ),
    ]);
  }

  Widget _price(int price, {double size = 12}) => Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.favorite, size: size + 1, color: Ui.primary),
        const SizedBox(width: 3),
        Text(_fa(price), style: TextStyle(fontSize: size, fontWeight: FontWeight.w700, color: Ui.ink, height: 1.3)),
      ]);

  Widget _foodRow() => ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: _foods.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final f = _foods[i];
          final busy = _mode != _Mode.feeding;
          final selected = busy && _scene.bowlKind == f.kind;
          return _Shake(
            trigger: _foodShakeIndex == i ? _foodShake : 0,
            child: Opacity(
              opacity: busy && !selected ? .5 : 1,
              child: _Tap(
                key: Key('food-$i'),
                label: f.name,
                onTap: () => _chooseFood(i),
                child: SizedBox(
                  width: 76,
                  child: _Frost(
                    radius: 16,
                    selected: selected,
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      SizedBox(
                        width: 72,
                        height: 50,
                        child: Stack(alignment: Alignment.center, children: [
                          CustomPaint(size: const Size(72, 50), painter: _FoodPainter(f.kind)),
                          if (f.locked) _goldLock(28),
                        ]),
                      ),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(f.name, maxLines: 1, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Ui.ink, height: 1.4))),
                      if (f.locked) _specialBadge() else _price(f.price),
                    ]),
                  ),
                ),
              ),
            ),
          );
        },
      );

  // ── clothes ──

  int _colorOf(_Cloth item) {
    final chosen = _colorChoice[item.id];
    if (chosen != null) return chosen;
    final worn = _pet!.wornBySlot[item.slot.name]?.split(':');
    return worn != null && worn[0] == item.id ? int.parse(worn[1]) : 0;
  }

  void _previewCloth(_Cloth item, [int? color]) {
    _haptic(0);
    if (item.locked) {
      _openPremium(item.name, 'لباس');
      return;
    }
    setState(() {
      if (color != null) _colorChoice[item.id] = color;
      _selectedCloth = item.id;
      _preview[item.slot] = (item.id, _colorOf(item));
    });
  }

  void _clothAction(_Cloth item) {
    if (item.locked) {
      _openPremium(item.name, 'لباس');
      return;
    }
    final p = _pet!;
    final color = _colorOf(item);
    final key = '${item.id}:$color';
    _haptic(0);
    setState(() {
      _selectedCloth = item.id;
      if (p.wornBySlot[item.slot.name] == key) {
        p.wornBySlot.remove(item.slot.name);
        _preview.remove(item.slot);
      } else if (p.ownedItems.contains(key)) {
        p.wornBySlot[item.slot.name] = key;
        _preview[item.slot] = (item.id, color);
        _happyUntil = _t + 1.5;
      } else if (p.spend(item.price)) {
        p.ownedItems.add(key);
        _preview[item.slot] = (item.id, color);
        _sound.buy();
        _haptic(1);
      } else {
        _priceShake++;
        _priceShakeId = item.id;
        _noHearts();
      }
    });
  }

  void _closeClothes() => setState(_closeActivity);

  Widget _clothesPanel(double safeBottom) {
    final selected = _clothById(_selectedCloth);
    return _Frost(
      radius: 28,
      top: true,
      color: const Color(0x99FFF6EA),
      child: Padding(
        padding: EdgeInsets.fromLTRB(12, 8, 12, safeBottom + 6),
        child: Column(children: [
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onVerticalDragEnd: (d) {
              if ((d.primaryVelocity ?? 0) > 120) _closeClothes();
            },
            child: SizedBox(
              height: 44,
              child: Row(children: [
                _Tap(label: 'لباس', onTap: _closeClothes, child: SizedBox(width: 44, height: 44, child: Icon(Icons.checkroom_outlined, color: Ui.primary))),
                Expanded(child: Text('لباس‌ها', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700, color: Ui.ink))),
                _heartsPill(),
                const SizedBox(width: 4),
                _circleButton(Icons.close, 'بستن', _closeClothes, key: const Key('closeClothes')),
              ]),
            ),
          ),
          Expanded(
            child: LayoutBuilder(builder: (_, box) {
              return GridView.builder(
                padding: const EdgeInsets.symmetric(vertical: 6),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: math.max(142, (box.maxWidth - 20) / 3 / .82),
                ),
                itemCount: _clothes.length,
                itemBuilder: (_, i) => _clothCard(_clothes[i]),
              );
            }),
          ),
          // large colour dots (44px targets) for the selected item
          SizedBox(
            height: 44,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                for (var i = 0; i < selected.colors.length; i++)
                  _Tap(
                    key: Key('color-$i'),
                    label: _colorLabels[i],
                    onTap: () => _previewCloth(selected, i),
                    child: SizedBox(width: 44, height: 44, child: Center(child: _dot(selected.colors[i], _colorOf(selected) == i, 24))),
                  ),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _dot(Color color, bool selected, double d) => Container(
        width: d,
        height: d,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: selected ? Ui.primary : _white.o(0), width: 2)),
        padding: const EdgeInsets.all(1.5),
        child: DecoratedBox(decoration: BoxDecoration(color: color, shape: BoxShape.circle, border: Border.all(color: _black.o(.18), width: .8))),
      );

  Widget _clothCard(_Cloth item) {
    final p = _pet!;
    final color = _colorOf(item);
    final key = '${item.id}:$color';
    final owned = p.ownedItems.contains(key);
    final worn = p.wornBySlot[item.slot.name] == key;
    final active = _selectedCloth == item.id && _preview[item.slot]?.$1 == item.id;
    return _Tap(
      key: Key('cloth-${item.id}'),
      label: item.name,
      onTap: () => _previewCloth(item),
      child: Container(
        decoration: BoxDecoration(
          color: _white.o(.56),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: active ? Ui.primary.o(.85) : (item.locked ? _goldA : _white.o(.65)), width: active ? 1.5 : 1),
        ),
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 3),
        child: Column(children: [
          Expanded(
            child: Stack(alignment: Alignment.center, children: [
              Positioned.fill(child: CustomPaint(painter: _ClothPainter(item.id, item.colors[color]))),
              if (item.locked) _goldLock(34),
              if (item.locked) Positioned(top: 0, left: 0, child: _specialBadge()),
              if (owned) Positioned(top: 0, left: 0, child: Icon(Icons.check_circle, size: 17, color: Ui.primary, semanticLabel: 'داری')),
            ]),
          ),
          FittedBox(fit: BoxFit.scaleDown, child: Text(item.name, maxLines: 1, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Ui.ink, height: 1.35))),
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _previewCloth(item, (color + 1) % item.colors.length),
            child: SizedBox(
              height: 22,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  for (var i = 0; i < item.colors.length; i++)
                    Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: _dot(item.colors[i], i == color, 14)),
                ]),
              ),
            ),
          ),
          _Shake(
            trigger: _priceShakeId == item.id ? _priceShake : 0,
            child: _Tap(
              key: Key('buy-${item.id}'),
              label: item.name,
              onTap: () => _clothAction(item),
              child: Container(
                height: 30,
                width: double.infinity,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: owned && !worn ? Ui.primary : _white.o(.75), borderRadius: BorderRadius.circular(999)),
                child: item.locked
                    ? const Text('ویژه', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: _goldInk))
                    : worn
                        ? Text('درآوردن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Ui.primary))
                        : owned
                            ? const Text('پوشیدن', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _white))
                            : _price(item.price),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  // ── sheets (one at a time) ──

  void _closeSheet() {
    FocusManager.instance.primaryFocus?.unfocus();
    if (mounted) setState(() => _sheet = _Sheet.none);
  }

  Widget _sheetLayer(BuildContext context) {
    final pad = MediaQuery.paddingOf(context);
    final inset = MediaQuery.viewInsetsOf(context).bottom;
    if (_sheet == _Sheet.menu) return _menu(pad.top);
    final Widget body = switch (_sheet) {
      _Sheet.premium => Column(mainAxisSize: MainAxisSize.min, children: [
          _goldLock(60),
          const SizedBox(height: 10),
          Wrap(alignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, spacing: 8, children: [
            Text(_premiumName, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Ui.ink)),
            _specialBadge(),
          ]),
          const SizedBox(height: 8),
          Text('این $_premiumKind ویژه است و با خرید فعال می‌شود', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.6, color: Ui.ink)),
          const SizedBox(height: 8),
          Text('به‌زودی', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Ui.muted)),
          const SizedBox(height: 14),
          _primaryButton('خرید', () {
            // Backend: premium purchase and ownership verification go here.
            _closeSheet();
            _messenger.currentState
              ?..clearSnackBars()
              ..showSnackBar(_snack('خرید به‌زودی فعال می‌شود'));
          }, key: const Key('buyPremium')),
          TextButton(onPressed: _closeSheet, child: Text('فعلاً نه', style: TextStyle(fontSize: 14, color: Ui.muted))),
        ]),
      _Sheet.rename => Column(mainAxisSize: MainAxisSize.min, children: [
          Text('عوض کردن اسم', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Ui.ink)),
          const SizedBox(height: 14),
          _nameEditor(_saveName),
          const SizedBox(height: 14),
          _primaryButton('ذخیره', _saveName, key: const Key('saveName')),
          TextButton(onPressed: _closeSheet, child: Text('انصراف', style: TextStyle(fontSize: 14, color: Ui.muted))),
        ]),
      _ => Column(mainAxisSize: MainAxisSize.min, children: [
          Text('تغییر پت', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: Ui.ink)),
          const SizedBox(height: 10),
          Text('پت فعلی و پیشرفتش (رشد، لباس‌ها و خاطره‌های مراقبت) با پت تازه جایگزین می‌شود. قلب‌هایت می‌ماند.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, height: 1.6, color: Ui.ink)),
          const SizedBox(height: 16),
          _primaryButton('تغییر می‌دهم', () {
            setState(() {
              _sheet = _Sheet.none;
              _closeActivity();
              _picked.clear();
              _view = _View.selection;
            });
          }, color: const Color(0xFFD03B45), key: const Key('confirmChange')),
          TextButton(onPressed: _closeSheet, child: Text('انصراف', style: TextStyle(fontSize: 14, color: Ui.muted))),
        ]),
    };

    return Stack(children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _closeSheet, child: ColoredBox(color: _black.o(.22)))),
      Align(
        alignment: Alignment.bottomCenter,
        child: TweenAnimationBuilder<double>(
          key: ValueKey(_sheet),
          tween: Tween(begin: 1, end: 0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOut,
          builder: (_, v, child) => FractionalTranslation(translation: Offset(0, v), child: child),
          child: Padding(
            padding: EdgeInsets.only(top: pad.top + 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _Frost(
                radius: 28,
                top: true,
                color: const Color(0xD9FFF8F1),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 10, 20, math.max(inset, pad.bottom) + 12),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 40, height: 4, decoration: BoxDecoration(color: Ui.ink.o(.2), borderRadius: BorderRadius.circular(2))),
                    const SizedBox(height: 14),
                    body,
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }

  void _saveName() {
    if (_sheet != _Sheet.rename || !_validName()) return;
    _pet!.name = _nameCtl.text.trim();
    _closeSheet();
  }

  Widget _menu(double safeTop) {
    Widget row(IconData icon, String label, VoidCallback? onTap, Key key) => Opacity(
          opacity: onTap == null ? .45 : 1,
          child: _Tap(
            key: key,
            label: label,
            onTap: onTap,
            child: SizedBox(
              height: 48,
              child: Row(children: [
                const SizedBox(width: 14),
                Icon(icon, size: 21, color: Ui.ink.o(.85)),
                const SizedBox(width: 10),
                Text(label, style: TextStyle(fontSize: 14, color: Ui.ink)),
              ]),
            ),
          ),
        );
    final side = math.max(0.0, (_stage.size.width - 520) / 2);
    return Stack(children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: _closeSheet)),
      Positioned(
        top: safeTop + 70,
        left: side + 14,
        width: 200,
        child: _Frost(
          radius: 20,
          color: const Color(0xD9FFF8F1),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            // rename and change wait until the pet is awake
            row(Icons.edit_outlined, 'عوض کردن اسم', _asleep ? null : _openRename, const Key('menuRename')),
            row(Icons.swap_horiz, 'تغییر پت', _asleep ? null : () => setState(() => _sheet = _Sheet.confirm), const Key('menuChange')),
            Divider(height: 1, color: Ui.ink.o(.1)),
            SizedBox(
              height: 46,
              child: Row(children: [
                const SizedBox(width: 14),
                Icon(Icons.favorite, size: 20, color: Ui.primary),
                const SizedBox(width: 10),
                Text(_fa(_pet!.hearts), style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Ui.ink)),
              ]),
            ),
          ]),
        ),
      ),
    ]);
  }
}
