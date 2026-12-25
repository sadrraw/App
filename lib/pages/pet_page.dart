// lib/pages/pet_page.dart
import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

// ============================================================================
// Persian digits and shared helpers
// ============================================================================

String _fa(Object value) => value.toString().replaceAllMapped(
      RegExp(r'[0-9]'),
      (m) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(m[0]!)],
    );

double _unit(num v) => v.clamp(0.0, 1.0).toDouble();
double _mix(double a, double b, double t) => a + (b - a) * t;
double _ease(double t) => Curves.easeInOut.transform(_unit(t));
double _wave(double t) => .5 - .5 * math.cos(t * math.pi * 2);
double _rad(double degrees) => degrees * math.pi / 180;
Color _blend(Color a, Color b, double t) => Color.lerp(a, b, _unit(t))!;
Color _alpha(Color c, double opacity) => c.withOpacity(_unit(opacity));

const _white = Colors.white;
const _black = Colors.black;
const _gold = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFE8C766), Color(0xFFC9A227)],
);
const _studio = RadialGradient(
  center: Alignment(0, -.22),
  radius: .86,
  colors: [Color(0xFFF7EFE3), Color(0xFFEADFCB)],
);
const _shadow = BoxShadow(
  color: Color(0x1A000000),
  offset: Offset(0, 6),
  blurRadius: 18,
);

TextStyle _style(
  double size, {
  Color? color,
  FontWeight weight = FontWeight.w500,
  double height = 1.35,
}) =>
    Ui.body.copyWith(
      fontSize: size,
      color: color ?? Ui.ink,
      fontWeight: weight,
      height: height,
    );

Widget _text(
  String text, {
  double size = 14,
  Color? color,
  FontWeight weight = FontWeight.w500,
  int? lines = 1,
  TextAlign align = TextAlign.center,
  double height = 1.35,
}) =>
    Text(
      text,
      textAlign: align,
      maxLines: lines,
      overflow: lines == null ? null : TextOverflow.ellipsis,
      style: _style(size, color: color, weight: weight, height: height),
    );

const _bold = FontWeight.w700;
const _semi = FontWeight.w600;
const _gap8 = SizedBox(height: 8);
const _gap12 = SizedBox(height: 12);
const _gap16 = SizedBox(height: 16);
const _gap20 = SizedBox(height: 20);

// ============================================================================
// Enums
// ============================================================================

enum PetSpecies { dog, cat }

enum PetScene { selection, naming, main }

enum PetAction { food, play, stroke, sleep, clothes }

enum PetPose { idle, sit, lie, groom, walk, stretch, yawn, react }

enum PetGrowthStage { baby, young, adult }

enum _Ear { floppy, round, point, giant, flowing, curly, folded, tufted }

enum _Tail { feather, curl, plume, stub, longHair, pom, bush, thick, thin }

enum _Mark {
  golden,
  mane,
  husky,
  blaze,
  snow,
  fox,
  flowing,
  curls,
  persian,
  goldenCat,
  fold,
  blue,
  ragdoll,
  siamese,
  tabby,
  rosette,
}

enum _ParticleKind { heart, sparkle, sleep }

// ============================================================================
// Breed catalogue
// ============================================================================

@immutable
class PetBreed {
  final String id;
  final PetSpecies species;
  final String name;
  final bool locked;
  final Color base;
  final Color light;
  final Color dark;
  final _Mark marking;
  final _Ear ear;
  final double earSize;
  final double muzzle;
  final _Tail tail;
  final Color eye;
  final double bodyLength;
  final double bodyHeight;
  final double legLength;
  final double headSize;
  final double fluff;
  final double sizeFactor;
  final String? photoPath;

  const PetBreed(
    this.id,
    this.species,
    this.name,
    this.locked,
    this.base,
    this.light,
    this.dark,
    this.marking,
    this.ear,
    this.earSize,
    this.muzzle,
    this.tail,
    this.eye,
    this.bodyLength,
    this.bodyHeight,
    this.legLength,
    this.headSize,
    this.fluff,
    this.sizeFactor, {
    this.photoPath,
  });

  bool get cat => species == PetSpecies.cat;
}

const _dog = PetSpecies.dog;
const _cat = PetSpecies.cat;
const _brownEye = Color(0xFF513522);

// Proportions: body length, body depth, leg length, head, fluff, size.
const List<PetBreed> petBreeds = [
  PetBreed(
    'golden', _dog, 'گلدن رتریور', false,
    Color(0xFFD9A45B), Color(0xFFF2DFC0), Color(0xFFB97F35),
    _Mark.golden, _Ear.floppy, 1.04, 1, _Tail.feather, _brownEye,
    1.07, 1, 1, 1, .48, 1,
  ),
  PetBreed(
    'chow', _dog, 'چاوچاو خرسی', true,
    Color(0xFFF4E8D4), Color(0xFFFFF9EB), Color(0xFFC9AA82),
    _Mark.mane, _Ear.round, .68, .56, _Tail.curl,
    Color(0xFF38281F), 1.04, 1.15, .79, 1.12, 1, 1.04,
  ),
  PetBreed(
    'husky', _dog, 'هاسکی', false,
    Color(0xFF8A93A3), Color(0xFFF5F7FA), Color(0xFF404A5C),
    _Mark.husky, _Ear.point, 1.06, 1.15, _Tail.plume,
    Color(0xFF6EC1E4), 1.13, .94, 1.13, .97, .49, 1.02,
  ),
  PetBreed(
    'corgi', _dog, 'کورگی', false,
    Color(0xFFD98E4A), Color(0xFFFFF7E9), Color(0xFFA45D29),
    _Mark.blaze, _Ear.giant, 1.36, .92, _Tail.stub, _brownEye,
    1.43, .91, .40, 1.03, .28, .94,
  ),
  PetBreed(
    'samoyed', _dog, 'ساموید', true,
    Color(0xFFFFFFFF), Color(0xFFFFFEFA), Color(0xFFD0D3D4),
    _Mark.snow, _Ear.point, .94, .86, _Tail.plume,
    Color(0xFF312C2B), 1.12, 1.08, 1, 1.05, 1, 1.03,
  ),
  PetBreed(
    'pom', _dog, 'پامرانین', false,
    Color(0xFFE09A4E), Color(0xFFFFE7C3), Color(0xFFA95926),
    _Mark.fox, _Ear.point, .69, .72, _Tail.plume,
    Color(0xFF3B281E), .88, 1.08, .67, 1.1, .94, .8,
  ),
  PetBreed(
    'shih', _dog, 'شیتزو', false,
    Color(0xFFEFE0C8), Color(0xFFFFF9EF), Color(0xFFC8A075),
    _Mark.flowing, _Ear.flowing, 1.1, .36, _Tail.longHair,
    Color(0xFF37251D), 1.05, .98, .64, 1.08, .82, .85,
  ),
  PetBreed(
    'poodle', _dog, 'پودل', false,
    Color(0xFFF6EFE3), Color(0xFFFFFBF3), Color(0xFFCAB79D),
    _Mark.curls, _Ear.curly, 1.12, 1.28, _Tail.pom,
    Color(0xFF4A3021), .91, .89, 1.23, .96, .72, .98,
  ),
  PetBreed(
    'persian', _cat, 'پرشین', false,
    Color(0xFFF7F3EC), Color(0xFFFFFFFF), Color(0xFFCFC4B7),
    _Mark.persian, _Ear.point, .55, .23, _Tail.bush,
    Color(0xFFC97B2D), 1.05, 1.09, .75, 1.12, 1, .96,
  ),
  PetBreed(
    'british_gold', _cat, 'بریتیش گلدن', true,
    Color(0xFFD9A94E), Color(0xFFFFE9BD), Color(0xFF97672A),
    _Mark.goldenCat, _Ear.point, .72, .47, _Tail.bush,
    Color(0xFF2E9E6B), 1.03, 1.04, .84, 1.12, .94, .98,
  ),
  PetBreed(
    'fold', _cat, 'اسکاتیش فولد', false,
    Color(0xFF9AA3AD), Color(0xFFD9DEE1), Color(0xFF65717E),
    _Mark.fold, _Ear.folded, .84, .46, _Tail.thick,
    Color(0xFFD09339), 1, 1.03, .89, 1.1, .38, .95,
  ),
  PetBreed(
    'british', _cat, 'بریتیش', false,
    Color(0xFF7E8CA3), Color(0xFFBFCAD8), Color(0xFF49586E),
    _Mark.blue, _Ear.round, .73, .55, _Tail.thick,
    Color(0xFFDA832D), 1.08, 1.09, .84, 1.11, .23, .99,
  ),
  PetBreed(
    'ragdoll', _cat, 'رگدال چشم‌آبی', true,
    Color(0xFFF3E9DA), Color(0xFFFFFCF6), Color(0xFFB98A5E),
    _Mark.ragdoll, _Ear.point, .93, .55, _Tail.bush,
    Color(0xFF3E7CD9), 1.15, 1.06, .94, 1.04, .91, 1.05,
  ),
  PetBreed(
    'siamese', _cat, 'سیامی', false,
    Color(0xFFEFE3D0), Color(0xFFFFF6E7), Color(0xFF5A4030),
    _Mark.siamese, _Ear.point, 1.23, .79, _Tail.thin,
    Color(0xFF589BD5), 1.16, .81, 1.19, .91, .09, .96,
  ),
  PetBreed(
    'maine', _cat, 'مین‌کون', false,
    Color(0xFF9A7350), Color(0xFFE1C5A0), Color(0xFF493426),
    _Mark.tabby, _Ear.tufted, 1.15, .93, _Tail.bush,
    Color(0xFF9EAF57), 1.24, 1.05, 1.12, 1, .84, 1.15,
  ),
  PetBreed(
    'bengal', _cat, 'بنگال', false,
    Color(0xFFD9A85C), Color(0xFFFFEAC7), Color(0xFF654123),
    _Mark.rosette, _Ear.round, .85, .73, _Tail.thin,
    Color(0xFF9BAD55), 1.22, .91, 1.1, .96, .11, 1.01,
  ),
];

// ============================================================================
// Local domain model
// ============================================================================

class PetState {
  String breedId;
  PetSpecies species;
  String name;
  PetGrowthStage growthStage;
  int ageWeeks;
  int careActionCount;

  double _hunger;
  double _energy;
  double _happiness;

  double get hunger => _hunger;
  double get energy => _energy;
  double get happiness => _happiness;

  set hunger(double v) => _hunger = v.clamp(0.0, 100.0).toDouble();
  set energy(double v) => _energy = v.clamp(0.0, 100.0).toDouble();
  set happiness(double v) => _happiness = v.clamp(0.0, 100.0).toDouble();

  int hearts;
  Set<String> ownedItems;
  Map<String, String> wornBySlot;
  int sharedCareToday;
  int sharedCareGoal;
  Map<PetAction, DateTime> lastCareAt;
  DateTime lastSeenAt;
  DateTime createdAt;

  PetState({
    required this.breedId,
    required this.species,
    required this.name,
    required this.createdAt,
    required this.lastSeenAt,
    this.growthStage = PetGrowthStage.baby,
    this.ageWeeks = 0,
    this.careActionCount = 0,
    double hunger = 80,
    double energy = 85,
    double happiness = 75,
    this.hearts = 240,
    this.sharedCareToday = 0,
    this.sharedCareGoal = 5,
    Set<String>? ownedItems,
    Map<String, String>? wornBySlot,
    Map<PetAction, DateTime>? lastCareAt,
  })  : _hunger = hunger.clamp(0.0, 100.0).toDouble(),
        _energy = energy.clamp(0.0, 100.0).toDouble(),
        _happiness = happiness.clamp(0.0, 100.0).toDouble(),
        ownedItems = {...?ownedItems},
        wornBySlot = {...?wornBySlot},
        lastCareAt = {...?lastCareAt};

  factory PetState.create(PetBreed breed, String name) {
    final now = DateTime.now();
    return PetState(
      breedId: breed.id,
      species: breed.species,
      name: name.trim(),
      createdAt: now,
      lastSeenAt: now,
    );
  }

  PetBreed get breed => petBreeds.firstWhere(
        (b) => b.id == breedId,
        orElse: () => petBreeds.firstWhere((b) => b.species == species),
      );

  double get growthScale => switch (growthStage) {
        PetGrowthStage.baby => 1,
        PetGrowthStage.young => 225 / 165,
        PetGrowthStage.adult => 300 / 165,
      };

  String get ageLabel => switch (growthStage) {
        PetGrowthStage.baby => 'بچه',
        PetGrowthStage.young => '${_fa(ageWeeks)} هفته',
        PetGrowthStage.adult => 'بالغ',
      };

  // PART 2–3: sync this single snapshot with the partner, reconcile real
  // decay, 3–4 day neglect checks, premium ownership and care transactions.
  // Item/colour pairs use a stable composite key such as "scarf:sage".
  Map<String, dynamic> toMap() => {
        'breedId': breedId,
        'species': species.name,
        'name': name,
        'growthStage': growthStage.name,
        'ageWeeks': ageWeeks,
        'careActionCount': careActionCount,
        'hunger': hunger,
        'energy': energy,
        'happiness': happiness,
        'hearts': hearts,
        'ownedItems': ownedItems.toList()..sort(),
        'wornBySlot': Map<String, String>.of(wornBySlot),
        'sharedCareToday': sharedCareToday,
        'sharedCareGoal': sharedCareGoal,
        'lastCareAt': {
          for (final e in lastCareAt.entries)
            e.key.name: e.value.toUtc().toIso8601String(),
        },
        'lastSeenAt': lastSeenAt.toUtc().toIso8601String(),
        'createdAt': createdAt.toUtc().toIso8601String(),
      };

  factory PetState.fromMap(Map<String, dynamic> map) {
    final now = DateTime.now();
    DateTime? date(dynamic v) =>
        v is DateTime ? v.toLocal() : DateTime.tryParse('$v')?.toLocal();
    int integer(String key, int fallback) =>
        (map[key] as num?)?.toInt() ?? fallback;
    double number(String key, double fallback) =>
        (map[key] as num?)?.toDouble() ?? fallback;
    final care = <PetAction, DateTime>{};
    final rawCare = map['lastCareAt'];
    if (rawCare is Map) {
      for (final action in PetAction.values) {
        final value = date(rawCare[action.name]);
        if (value != null) care[action] = value;
      }
    }
    final breed = petBreeds.firstWhere(
      (b) => b.id == map['breedId'],
      orElse: () => map['species'] == 'cat' ? petBreeds[8] : petBreeds[0],
    );
    return PetState(
      breedId: breed.id,
      species: breed.species,
      name: (map['name'] as String? ?? '').trim(),
      growthStage: PetGrowthStage.values.firstWhere(
        (g) => g.name == map['growthStage'],
        orElse: () => PetGrowthStage.baby,
      ),
      ageWeeks: math.max(0, integer('ageWeeks', 0)),
      careActionCount: math.max(0, integer('careActionCount', 0)),
      hunger: number('hunger', 80),
      energy: number('energy', 85),
      happiness: number('happiness', 75),
      hearts: math.max(0, integer('hearts', 240)),
      ownedItems: (map['ownedItems'] as List? ?? const [])
          .map((v) => v.toString())
          .toSet(),
      wornBySlot: Map<String, String>.from(map['wornBySlot'] as Map? ?? {}),
      sharedCareToday: math.max(0, integer('sharedCareToday', 0)),
      sharedCareGoal: math.max(1, integer('sharedCareGoal', 5)),
      lastCareAt: care,
      createdAt: date(map['createdAt']) ?? now,
      lastSeenAt: date(map['lastSeenAt']) ?? now,
    );
  }
}

// ============================================================================
// Sound and haptics
// ============================================================================

class PetSound {
  const PetSound();

  // PART 2–3: connect the application audio service here.
  void happy() {}
  void eat() {}
  void play() {}
  void sleep() {}
  void buy() {}
  void wake() {}
}

Future<void> _haptic([int strength = 0]) async {
  try {
    if (strength == 2) {
      await HapticFeedback.mediumImpact();
    } else if (strength == 1) {
      await HapticFeedback.lightImpact();
    } else {
      await HapticFeedback.selectionClick();
    }
  } catch (_) {
    // Unsupported platforms can safely skip tactile feedback.
  }
}

// ============================================================================
// Lighting: continuous local-clock interpolation
// ============================================================================

@immutable
class _Light {
  final Color sky;
  final Color horizon;
  final Color tint;
  final double lamp;
  final double stars;
  final double sun;
  final double shadow;

  const _Light(
    this.sky,
    this.horizon,
    this.tint,
    this.lamp,
    this.stars,
    this.sun,
    this.shadow,
  );

  static const studio = _Light(
    Color(0xFFB5D7EC), Color(0xFFFFF1D7), Color(0x00FFFFFF),
    0, 0, .4, .3,
  );

  static const night = _Light(
    Color(0xFF101B38), Color(0xFF3B526F), Color(0x87304469),
    1, 1, .03, .35,
  );
  static const dawn = _Light(
    Color(0xFF9CB2CB), Color(0xFFFFD8A1), Color(0x425E7291),
    .42, .04, .43, .65,
  );
  static const morning = _Light(
    Color(0xFF9CCDEB), Color(0xFFFFF2CD), Color(0x10FFF3D6),
    .03, 0, .8, .67,
  );
  static const noon = _Light(
    Color(0xFF83C6F0), Color(0xFFEAF7FF), Color(0x0CCEEBFF),
    0, 0, 1, .29,
  );
  static const evening = _Light(
    Color(0xFFEDB27F), Color(0xFFFFE1A0), Color(0x31F3A44D),
    .22, 0, .88, 1,
  );
  static const dusk = _Light(
    Color(0xFF273E6B), Color(0xFFB77D70), Color(0x654C4262),
    .94, .68, .15, .55,
  );

  static _Light at(DateTime now) {
    final h = now.hour + now.minute / 60 + now.second / 3600;
    const hours = <double>[
      0, 4.5, 5.5, 6.5, 7.5, 10.5, 11.5, 15.5,
      16.5, 18.5, 19.5, 21.5, 22.5, 24,
    ];
    const values = [
      night, night, dawn, dawn, morning, morning, noon,
      noon, evening, evening, dusk, dusk, night, night,
    ];
    for (var i = 1; i < hours.length; i++) {
      if (h <= hours[i]) {
        final k = _ease((h - hours[i - 1]) / (hours[i] - hours[i - 1]));
        final a = values[i - 1];
        final b = values[i];
        if (identical(a, b)) return a;
        return _Light(
          _blend(a.sky, b.sky, k),
          _blend(a.horizon, b.horizon, k),
          _blend(a.tint, b.tint, k),
          _mix(a.lamp, b.lamp, k),
          _mix(a.stars, b.stars, k),
          _mix(a.sun, b.sun, k),
          _mix(a.shadow, b.shadow, k),
        );
      }
    }
    return night;
  }
}

// ============================================================================
// Animation timeline. Presentation-only data, never persisted as pet state.
// ============================================================================

class _Life {
  final math.Random random = math.Random();

  double time = 0;
  double breathPhase = 0;
  double tailPhase = 0;
  double blinkAt = 3;
  double earAt = 5;
  double gazeAt = 4;
  double shiftAt = 8;
  double idleAt = 9;
  double blinkStart = -10;
  double earStart = -10;
  double gazeStart = -10;
  double shiftStart = -10;
  double poseStart = -10;
  double poseEnd = -10;
  double earSide = 1;
  double gazeX = 0;
  double gazeY = 0;
  double tilt = 0;
  double direction = 1;
  double shiftSide = 1;
  double walkOrigin = 0;
  double walkTarget = 0;
  double position = 0;
  double reactionAt = -10;
  double reactionLength = 0;
  double dim = 0;
  double dimStart = 0;
  double dimAt = -10;
  double previousDim = 0;

  bool slowBlink = false;
  bool groomingVariant = false;
  bool tappedPet = false;
  bool milestone = false;
  bool waking = false;

  PetPose pose = PetPose.sit;
  PetAction? action;

  final List<double> weights = List<double>.generate(
    PetPose.values.length,
    (i) => i == PetPose.sit.index ? 1 : 0,
  );
  final List<double> oldWeights = List<double>.filled(PetPose.values.length, 0);
  final List<_Particle> particles =
      List<_Particle>.generate(24, (_) => _Particle());

  double range(double a, double b) => _mix(a, b, random.nextDouble());
  double get elapsed => time - reactionAt;
  double get progress =>
      reactionLength == 0 ? 0 : _unit(elapsed / reactionLength);

  double get reaction {
    if (action == null && !tappedPet) return 0;
    return _ease(elapsed / .35) *
        (1 - _ease((elapsed - reactionLength + .4) / .4));
  }

  double weight(PetPose p) => weights[p.index];

  double get blink {
    final t = time - blinkStart;
    final close = slowBlink ? .6 : .09;
    final hold = slowBlink ? .12 : .04;
    final open = slowBlink ? .45 : .14;
    if (t < 0) return 0;
    if (t < close) return _ease(t / close);
    if (t < close + hold) return 1;
    return 1 - _ease((t - close - hold) / open);
  }

  double get earTwitch {
    final t = time - earStart;
    return t >= 0 && t <= .42
        ? math.sin(t * 26) * math.sin(math.pi * t / .42) * .12
        : 0;
  }

  double gaze(double delay) {
    final t = time - gazeStart - delay;
    return _ease(t / .4) * (1 - _ease((t - 1.6) / .55));
  }

  double get shift {
    final t = time - shiftStart;
    return shiftSide * _ease(t / .4) * (1 - _ease((t - 1.4) / .5));
  }

  double get ballBounce {
    if (action != PetAction.play) return 0;
    final t = _unit((elapsed - .39) / .74);
    return math.sin(t * math.pi).abs() * 12;
  }

  void setPose(PetPose next, double duration) {
    for (var i = 0; i < weights.length; i++) {
      oldWeights[i] = weights[i];
    }
    pose = next;
    poseStart = time;
    poseEnd = time + duration;
  }

  void reset() {
    action = null;
    tappedPet = false;
    dim = 0;
    previousDim = 0;
    dimStart = 0;
    position = 0;
    walkOrigin = 0;
    walkTarget = 0;
    gazeX = 0;
    gazeY = 0;
    tilt = 0;
    waking = false;
    for (final p in particles) {
      p.active = false;
    }
    for (var i = 0; i < weights.length; i++) {
      weights[i] = i == PetPose.sit.index ? 1 : 0;
    }
    setPose(PetPose.sit, 6);
    idleAt = time + range(7, 14);
    blinkAt = time + range(2.4, 5);
    earAt = time + range(4, 9);
    gazeAt = time + range(3, 7);
    shiftAt = time + range(6, 12);
  }

  void react(PetAction? next, bool cat) {
    action = next;
    tappedPet = next == null;
    reactionAt = time;
    milestone = false;
    waking = false;
    dimAt = time;
    previousDim = dim;
    dimStart = dim;
    reactionLength = switch (next) {
      PetAction.food => 1.45,
      PetAction.play => 1.65,
      PetAction.stroke => 1.9,
      PetAction.sleep => 2.8,
      PetAction.clothes => 1.55,
      null => 1.15,
    };
    setPose(PetPose.react, reactionLength);
    idleAt = time + reactionLength + range(7, 14);
    for (final p in particles) {
      p.active = false;
    }
    if (next == PetAction.stroke || next == null) {
      emit(_ParticleKind.heart, next == null ? 3 : 5);
      if (cat) {
        slowBlink = true;
        blinkStart = time;
        blinkAt = time + range(2.4, 5);
      }
    } else if (next == PetAction.clothes) {
      emit(_ParticleKind.sparkle, 8);
    } else if (next == PetAction.sleep) {
      emit(_ParticleKind.sleep, 2);
    }
  }

  void emit(_ParticleKind kind, int count) {
    for (var i = 0; i < count && i < particles.length; i++) {
      final p = particles[i];
      p
        ..active = true
        ..kind = kind
        ..start = time + .13 + i * (kind == _ParticleKind.sleep ? .45 : .09)
        ..duration = range(.72, 1.12)
        ..x = kind == _ParticleKind.sleep ? 31 + i * 7.0 : range(-41, 43)
        ..y = kind == _ParticleKind.sparkle ? range(-125, -47) : -118
        ..drift = range(-15, 15)
        ..size = range(6, 11)
        ..phase = range(0, math.pi * 2);
    }
  }

  void _choose(PetState pet) {
    final choice = random.nextDouble();
    final tired = pet.energy < 35;
    final hungry = pet.hunger < 25;
    final low = tired && hungry && pet.happiness < 25;
    final cat = pet.species == _cat;
    final last = pose;
    if (low) {
      setPose(PetPose.lie, range(8, 12));
    } else if (tired && choice < .28) {
      setPose(PetPose.yawn, 1.65);
    } else if ((tired || hungry) && choice < .8) {
      setPose(PetPose.lie, range(6, 12));
    } else if (last == PetPose.lie && choice < .7) {
      setPose(PetPose.stretch, 1.6);
    } else if (choice < .23) {
      setPose(PetPose.lie, range(6, 12));
    } else if (choice < .47) {
      groomingVariant = random.nextBool();
      setPose(PetPose.groom, cat ? 3.5 : 2.5);
    } else if (choice < .73) {
      direction = position > .08
          ? -1
          : position < -.08
              ? 1
              : random.nextBool()
                  ? 1
                  : -1;
      walkOrigin = position;
      walkTarget = (position + direction * range(.35, .72))
          .clamp(-.85, .85)
          .toDouble();
      setPose(PetPose.walk, range(2.1, 3.5));
    } else if (choice < .84) {
      setPose(PetPose.stretch, 1.6);
    } else {
      setPose(PetPose.sit, range(4, 8));
    }
    idleAt = time + range(7, 14);
  }

  // Returns true only when an action highlight needs to be cleared.
  bool advance(double dt, PetState pet, PetSound sound) {
    time += dt;
    final cat = pet.species == _cat;
    final excited = action == PetAction.play ||
        action == PetAction.food ||
        action == PetAction.clothes ||
        tappedPet;
    final period = _mix(excited ? 1.6 : 2.6, 3.8, dim);
    breathPhase = (breathPhase + dt / period) % 1;
    final mood = _unit((pet.happiness - 18) / 57);
    final hz = cat ? .5 : _mix(.8, 3, mood);
    tailPhase = (tailPhase + dt * (excited ? hz * 1.38 : hz)) % 1;

    if (time >= blinkAt) {
      blinkStart = time;
      slowBlink = cat && pet.happiness > 60 && random.nextDouble() < .28;
      blinkAt = time + range(2.4, 5);
    }
    if (time >= earAt) {
      earAt = time + range(4, 9);
      earStart = time;
      earSide = random.nextBool() ? 1 : -1;
    }
    if (time >= gazeAt) {
      gazeStart = time;
      gazeAt = time + range(3, 7);
      gazeX = range(-1, 1);
      gazeY = range(-.8, .3);
      tilt = random.nextDouble() < .32 ? (random.nextBool() ? 1 : -1) : 0;
    }
    if (time >= shiftAt) {
      shiftAt = time + range(6, 12);
      shiftStart = time;
      shiftSide = random.nextBool() ? 1 : -1;
    }

    if (action == PetAction.sleep) {
      if (elapsed < 2) {
        dim = _mix(dimStart, 1, _ease(elapsed / .48));
      } else {
        if (!waking) {
          waking = true;
          sound.wake();
        }
        dim = 1 - _ease((elapsed - 2) / .8);
      }
    } else {
      dim = previousDim * (1 - _ease((time - dimAt) / .8));
    }

    var finished = false;
    if (action != null || tappedPet) {
      if (!milestone && elapsed >= reactionLength * .42) {
        milestone = true;
        _haptic(1);
      }
      if (elapsed >= reactionLength) {
        finished = true;
        action = null;
        tappedPet = false;
        previousDim = 0;
        dim = 0;
        setPose(PetPose.sit, range(4, 8));
      }
    } else {
      if (pose == PetPose.walk) {
        position = _mix(
          walkOrigin,
          walkTarget,
          _ease((time - poseStart) / (poseEnd - poseStart)),
        );
      }
      if (time >= poseEnd && pose != PetPose.sit && pose != PetPose.idle) {
        if (pose == PetPose.lie && pet.energy > 30) {
          setPose(PetPose.stretch, 1.6);
        } else {
          setPose(PetPose.sit, range(4, 8));
        }
      } else if (time >= idleAt && time >= poseEnd) {
        _choose(pet);
      }
    }
    final blend = _ease((time - poseStart) / .42);
    for (var i = 0; i < weights.length; i++) {
      weights[i] = _mix(oldWeights[i], i == pose.index ? 1 : 0, blend);
    }
    for (final p in particles) {
      if (p.active && time > p.start + p.duration) p.active = false;
    }
    return finished;
  }
}

// ============================================================================
// Page, routing, lifecycle and one animation clock
// ============================================================================

class PetPage extends StatefulWidget {
  final VoidCallback onBack;

  const PetPage({super.key, required this.onBack});

  @override
  State<PetPage> createState() => _PetPageState();
}

class _PetPageState extends State<PetPage>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _life = _Life();
  final _sound = const PetSound();
  final _chosen = <PetSpecies, PetBreed>{};
  final _scroll = <PetSpecies, ScrollController>{
    _dog: ScrollController(),
    _cat: ScrollController(),
  };
  final _dim = ValueNotifier<double>(0);
  final _bounce = ValueNotifier<double>(0);

  late final AnimationController _clock;
  late final Timer _minute;
  Duration _previous = Duration.zero;
  _Light _light = _Light.at(DateTime.now());
  PetState? _pet;
  PetScene _scene = PetScene.selection;
  PetSpecies _tab = _dog;
  bool _sheetOpen = false;
  bool _foreground = true;
  String _draft = '';

  PetBreed? get _selected => _chosen[_tab];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _clock = AnimationController(
      vsync: this,
      duration: const Duration(days: 1),
    )..addListener(_tick);
    _minute = Timer.periodic(
      const Duration(seconds: 60),
      (_) => _refreshLight(),
    );
    _life.reset();
  }

  void _refreshLight() {
    if (!mounted) return;
    final next = _Light.at(DateTime.now());
    if (!identical(next, _light)) setState(() => _light = next);
  }

  void _syncClock() {
    final run = _foreground && _scene == PetScene.main && _pet != null;
    if (run && !_clock.isAnimating) {
      _previous = Duration.zero;
      _clock.repeat();
    } else if (!run && _clock.isAnimating) {
      _clock.stop();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (_foreground) _refreshLight();
    _syncClock();
  }

  void _tick() {
    final pet = _pet;
    if (pet == null || _scene != PetScene.main) return;
    final now = _clock.lastElapsedDuration ?? Duration.zero;
    final dt = ((now - _previous).inMicroseconds / 1000000)
        .clamp(0.0, .08)
        .toDouble();
    _previous = now;
    final finished = _life.advance(dt, pet, _sound);
    if (_dim.value != _life.dim) _dim.value = _life.dim;
    if (_bounce.value != _life.ballBounce) _bounce.value = _life.ballBounce;
    if (finished && mounted) setState(() {});
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _minute.cancel();
    _clock
      ..removeListener(_tick)
      ..dispose();
    for (final controller in _scroll.values) {
      controller.dispose();
    }
    _dim.dispose();
    _bounce.dispose();
    super.dispose();
  }

  void _go(PetScene scene) {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _scene = scene);
    _syncClock();
  }

  void _back() {
    if (_sheetOpen) {
      Navigator.of(context).maybePop();
      return;
    }
    if (_scene == PetScene.naming) {
      _go(PetScene.selection);
    } else if (_scene == PetScene.selection && _pet != null) {
      _go(PetScene.main);
    } else {
      widget.onBack();
    }
  }

  // PART 2: full actions hook in here. The row itself stays unchanged.
  void _onActionPressed(PetAction action) {
    final pet = _pet;
    if (pet == null) return;
    _haptic();
    switch (action) {
      case PetAction.food:
        _sound.eat();
        break;
      case PetAction.play:
        _sound.play();
        break;
      case PetAction.stroke:
      case PetAction.clothes:
        _sound.happy();
        break;
      case PetAction.sleep:
        _haptic(2);
        _sound.sleep();
        break;
    }
    setState(() => _life.react(action, pet.species == _cat));
    _bounce.value = 0;
  }

  void _tapAnimal() {
    final pet = _pet;
    if (pet == null) return;
    _haptic(1);
    _sound.happy();
    setState(() => _life.react(null, pet.species == _cat));
    _bounce.value = 0;
  }

  Future<T?> _sheet<T>(
    Widget Function(BuildContext context) content, {
    double radius = 28,
  }) async {
    if (_sheetOpen || !mounted) return null;
    _sheetOpen = true;
    try {
      return await showModalBottomSheet<T>(
        context: context,
        backgroundColor: Colors.transparent,
        barrierColor: const Color(0x400F1018),
        elevation: 0,
        isScrollControlled: true,
        useSafeArea: true,
        constraints: const BoxConstraints(maxWidth: 520),
        builder: (ctx) => Directionality(
          textDirection: TextDirection.rtl,
          child: AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
            child: _Frost(
              radius: radius,
              topOnly: true,
              fill: const Color(0x99FFFFFF),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _alpha(_white, .7),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      _gap20,
                      content(ctx),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } finally {
      _sheetOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: PopScope<Object?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) _back();
        },
        child: Material(
          color: Ui.pearl,
          child: _scene == PetScene.main
              ? _main()
              : DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Ui.pearl, _blend(Ui.pearl, Ui.light, .56)],
                    ),
                  ),
                  child: SafeArea(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: _scene == PetScene.selection
                            ? _selection()
                            : _naming(),
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }

  // ==========================================================================
  // Breed selection
  // ==========================================================================

  Widget _backButton({bool glass = true}) => _Press(
        label: 'برگشت',
        onTap: _back,
        child: SizedBox.square(
          dimension: 44,
          child: Center(
            child: glass
                ? _Frost(
                    radius: 999,
                    child: SizedBox.square(
                      dimension: 40,
                      child: Icon(
                        Icons.chevron_right,
                        size: 27,
                        textDirection: TextDirection.ltr,
                        color: _alpha(Ui.ink, .85),
                      ),
                    ),
                  )
                : Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _alpha(_white, .45),
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      size: 27,
                      textDirection: TextDirection.ltr,
                      color: _alpha(Ui.ink, .85),
                    ),
                  ),
          ),
        ),
      );

  Widget _sceneHeader(String title) => SizedBox(
        height: 52,
        child: Row(
          children: [
            _backButton(),
            Expanded(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _text(title, size: 20, weight: _bold),
              ),
            ),
            const SizedBox(width: 44),
          ],
        ),
      );

  Widget _selection() => LayoutBuilder(
        builder: (context, box) {
          final short = box.maxHeight < 450;
          final selected = _selected;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                SizedBox(height: short ? 0 : 8),
                _sceneHeader('پت خودت را انتخاب کن'),
                if (!short) ...[
                  _text(
                    'با هم یک هم‌قدم کوچولو انتخاب کنید',
                    size: 12.5,
                    color: Ui.muted,
                  ),
                  _gap12,
                ],
                _Frost(
                  radius: 23,
                  child: SizedBox(
                    height: 46,
                    child: Row(
                      children: [
                        _tabButton(_dog, 'سگ'),
                        _tabButton(_cat, 'گربه'),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: short ? 5 : 12),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 250),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(.035, .025),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: _breedGrid(_tab),
                  ),
                ),
                SizedBox(height: short ? 4 : 10),
                _Primary(
                  label: 'انتخاب این پت',
                  onTap: selected == null || selected.locked
                      ? null
                      : () {
                          _draft = '';
                          _go(PetScene.naming);
                        },
                ),
                SizedBox(height: short ? 4 : 12),
              ],
            ),
          );
        },
      );

  Widget _tabButton(PetSpecies species, String label) {
    final selected = _tab == species;
    return Expanded(
      child: _Press(
        label: label,
        selected: selected,
        onTap: () {
          if (_tab != species) setState(() => _tab = species);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 46,
          decoration: BoxDecoration(
            color: selected ? Ui.ink : Colors.transparent,
            borderRadius: BorderRadius.circular(23),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (species == _dog)
                Icon(
                  Icons.pets_outlined,
                  size: 18,
                  color: selected ? _white : Ui.ink,
                )
              else
                CustomPaint(
                  size: const Size.square(18),
                  painter: _CatIcon(selected ? _white : Ui.ink),
                ),
              const SizedBox(width: 7),
              _text(
                label,
                size: 14,
                weight: _bold,
                color: selected ? _white : Ui.ink,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _breedGrid(PetSpecies species) {
    final breeds = petBreeds.where((b) => b.species == species).toList();
    return LayoutBuilder(
      key: ValueKey(species),
      builder: (context, box) {
        final cardWidth = (box.maxWidth - 16) / 2;
        return GridView.builder(
          controller: _scroll[species],
          padding: const EdgeInsets.fromLTRB(2, 3, 2, 12),
          itemCount: breeds.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: cardWidth / 1.05 + 40,
          ),
          itemBuilder: (context, i) {
            final breed = breeds[i];
            final selected = _chosen[species]?.id == breed.id;
            return _Press(
              label: breed.locked ? '${breed.name}، ویژه' : breed.name,
              selected: selected,
              onTap: () {
                if (breed.locked) {
                  _showPremiumSheet(breed);
                } else {
                  setState(() => _chosen[species] = breed);
                }
              },
              child: AnimatedScale(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                scale: selected ? 1.02 : 1,
                child: _Frost(
                  radius: 20,
                  selected: selected,
                  selectedWidth: 2,
                  child: Column(
                    children: [
                      Expanded(
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            _Portrait(breed),
                            if (breed.locked) ...[
                              const ColoredBox(color: Color(0x2E000000)),
                              const ColoredBox(color: Color(0x1A888888)),
                              const Center(child: _GoldLock()),
                              PositionedDirectional(
                                top: 9,
                                start: 9,
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: _gold,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    child: _text(
                                      'ویژه',
                                      size: 11,
                                      weight: _bold,
                                      color: const Color(0xFF5A4310),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            if (selected)
                              PositionedDirectional(
                                top: 9,
                                start: 9,
                                child: Container(
                                  width: 25,
                                  height: 25,
                                  decoration: BoxDecoration(
                                    color: Ui.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_rounded,
                                    color: _white,
                                    size: 17,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 5),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: _text(breed.name, size: 14, weight: _semi),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // PART 3: premium details and purchase flow extend this sheet.
  Future<void> _showPremiumSheet(PetBreed breed) async {
    await _sheet<void>(
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const _GoldLock(size: 58),
          _gap12,
          _text('پت ویژه', size: 17, weight: _bold),
          _gap8,
          _text(
            'نژاد ${breed.name} از پت‌های ویژه‌ی لاویک است.',
            lines: null,
            height: 1.6,
          ),
          _gap20,
          _Primary(
            label: 'فهمیدم',
            onTap: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
  }

  // ==========================================================================
  // Naming and rename
  // ==========================================================================

  Widget _naming() {
    final breed = _selected!;
    return LayoutBuilder(
      builder: (context, box) {
        final keyboard = MediaQuery.viewInsetsOf(context).bottom;
        final available = MediaQuery.sizeOf(context).height - keyboard;
        final extra = math.max(0.0, box.maxHeight - available);
        final size = math.min(238.0, box.maxWidth * .61);
        return GestureDetector(
          behavior: HitTestBehavior.translucent,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: EdgeInsets.fromLTRB(12, 8, 12, 20 + extra),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _backButton(),
                ),
                _gap12,
                _Frost(
                  radius: 999,
                  child: SizedBox.square(
                    dimension: size,
                    child: _Portrait(breed),
                  ),
                ),
                _gap20,
                _text('اسم پتت را بگذار', size: 19, weight: _bold),
                _gap20,
                _NameForm(
                  initial: _draft,
                  confirm: 'شروع زندگی با پت',
                  onChanged: (v) => _draft = v,
                  onSave: (name) {
                    if (breed.locked) return;
                    _pet = PetState.create(breed, name);
                    _life.reset();
                    _dim.value = 0;
                    _bounce.value = 0;
                    _light = _Light.at(DateTime.now());
                    _go(PetScene.main);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _rename() async {
    final pet = _pet;
    if (pet == null) return;
    final name = await _sheet<String>(
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _text('عوض کردن اسم', size: 17, weight: _bold),
          _gap20,
          _NameForm(
            initial: pet.name,
            confirm: 'ذخیره',
            onSave: (v) => Navigator.of(ctx).pop(v),
            onCancel: () => Navigator.of(ctx).pop(),
          ),
        ],
      ),
    );
    if (mounted && name != null && identical(pet, _pet)) {
      setState(() => pet.name = name);
    }
  }

  Future<void> _changePet() async {
    final proceed = await _sheet<bool>(
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _text('تغییر پت', size: 17, weight: _bold),
          _gap12,
          _text(
            'با انتخاب و نام‌گذاری پت جدید، پت فعلی‌تان جایگزین می‌شود. ادامه می‌دهید؟',
            lines: null,
            height: 1.6,
          ),
          _gap20,
          _Primary(
            label: 'ادامه',
            onTap: () => Navigator.of(ctx).pop(true),
          ),
          _Secondary(
            label: 'انصراف',
            onTap: () => Navigator.of(ctx).pop(false),
          ),
        ],
      ),
    );
    if (!mounted || proceed != true) return;
    _tab = _pet!.species;
    _chosen.clear();
    _draft = '';
    _go(PetScene.selection);
  }

  // ==========================================================================
  // Main scene
  // ==========================================================================

  Widget _main() {
    final pet = _pet!;
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = constraints.biggest;
        final safe = MediaQuery.paddingOf(context);
        final width = math.min(
          520.0,
          math.max(0.0, size.width - safe.left - safe.right - 24),
        );
        final x = safe.left + (size.width - safe.horizontal - width) / 2;
        final top = safe.top + 8;
        final bottom = safe.bottom + 10;
        final compact = size.height - safe.vertical < 500;
        final narrow = width < 330;
        final statusWidth = narrow ? 168.0 : 184.0;
        final actionHeight = compact ? 76.0 : 84.0;
        final careBottom = bottom + actionHeight + 6;
        final topEnd = top + 56 + 8;
        final stageTop = compact ? topEnd : topEnd + 78 + 8;
        final stageBottom = size.height -
            (compact ? bottom + actionHeight : careBottom + 44) -
            7;
        final stage = _Stage(
          size: size,
          top: stageTop,
          bottom: stageBottom,
          compact: compact,
          sideWidth: statusWidth,
          uiWidth: width,
          growth: pet.growthScale,
          breed: pet.breed,
        );

        return Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(
              child: CustomPaint(
                painter: _RoomPainter(_light),
                isComplex: true,
              ),
            ),
            RepaintBoundary(
              child: CustomPaint(
                painter: _BallPainter(_bounce, _light),
              ),
            ),
            IgnorePointer(
              child: RepaintBoundary(
                child: ValueListenableBuilder<double>(
                  valueListenable: _dim,
                  builder: (_, dim, __) => ColoredBox(
                    color: _alpha(const Color(0xFF4B312C), dim * .35),
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (details) {
                  final centre = stage.centre(_life, pet);
                  final delta = details.localPosition - centre;
                  final r = stage.scale * 85;
                  if (delta.dx.abs() < math.max(28.0, r) &&
                      delta.dy.abs() < math.max(30.0, r * 1.13)) {
                    _tapAnimal();
                  } else if (pet.happiness > 60 &&
                      delta.distance < r * 1.85) {
                    _onActionPressed(PetAction.play);
                  }
                },
                child: Semantics(
                  label: pet.name,
                  button: true,
                  onTap: _tapAnimal,
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: _AnimalPainter(
                        breed: pet.breed,
                        pet: pet,
                        life: _life,
                        clock: _clock,
                        stage: stage,
                        light: _light,
                        growthScale: pet.growthScale,
                        wornBySlot: pet.wornBySlot,
                      ),
                      willChange: true,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: top,
              left: x,
              width: width,
              child: RepaintBoundary(child: _topPill(pet, narrow)),
            ),
            Positioned(
              top: topEnd,
              right: size.width - x - width,
              width: math.min(width, statusWidth),
              child: RepaintBoundary(child: _status(pet)),
            ),
            if (!compact)
              Positioned(
                right: size.width - x - width,
                bottom: careBottom,
                child: RepaintBoundary(child: _sharedCare(pet, width)),
              )
            else
              Positioned(
                top: topEnd,
                left: x,
                child: RepaintBoundary(
                  child: _sharedCare(
                    pet,
                    math.min(220.0, math.max(80.0, width - statusWidth - 8)),
                    compact: true,
                  ),
                ),
              ),
            Positioned(
              left: x,
              width: width,
              bottom: bottom,
              height: actionHeight,
              child: RepaintBoundary(
                child: _actions(narrow || compact),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _topPill(PetState pet, bool narrow) => _Frost(
        radius: 28,
        child: SizedBox(
          height: 56,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                _backButton(glass: false),
                const SizedBox(width: 3),
                ClipOval(
                  child: SizedBox.square(
                    dimension: 40,
                    child: _Portrait(pet.breed),
                  ),
                ),
                SizedBox(width: narrow ? 4 : 8),
                Expanded(
                  child: _Press(
                    label: 'عوض کردن اسم',
                    onTap: _rename,
                    child: SizedBox(
                      height: 46,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _text(
                            _fa(pet.name),
                            size: 15,
                            weight: _bold,
                            align: TextAlign.start,
                          ),
                          if (!narrow) ...[
                            const SizedBox(height: 1),
                            _text(pet.ageLabel, size: 11, color: Ui.muted),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 3),
                _hearts(pet),
                _Press(
                  label: 'گزینه‌ها',
                  onTap: _menu,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Icon(
                      Icons.more_horiz_rounded,
                      size: 24,
                      color: _alpha(Ui.ink, .85),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _hearts(PetState pet) => Container(
        height: 34,
        constraints: const BoxConstraints(maxWidth: 94),
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: _alpha(_white, .45),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_rounded, color: Ui.primary, size: 17),
            const SizedBox(width: 4),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _text(_fa(pet.hearts), size: 13, weight: _bold),
              ),
            ),
          ],
        ),
      );

  Widget _status(PetState pet) => _Frost(
        radius: 20,
        fill: const Color(0x8CFFF6EA),
        child: SizedBox(
          height: 78,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _BarRow(
                  value: pet.hunger,
                  clock: _clock,
                  icon: Icons.ramen_dining_outlined,
                  color: const Color(0xFFF59E4C),
                ),
                _BarRow(
                  value: pet.energy,
                  clock: _clock,
                  icon: Icons.bolt_outlined,
                  color: const Color(0xFF5B8DEF),
                ),
                _BarRow(
                  value: pet.happiness,
                  clock: _clock,
                  icon: Icons.favorite_border_rounded,
                  color: const Color(0xFFE66B91),
                ),
              ],
            ),
          ),
        ),
      );

  Widget _sharedCare(
    PetState pet,
    double available, {
    bool compact = false,
  }) {
    final small = available < 175;
    final goal = math.max(1, pet.sharedCareGoal);
    final count = pet.sharedCareToday;
    final dots = math.min(goal, 8);
    return _Frost(
      radius: 999,
      child: Container(
        height: 44,
        constraints: BoxConstraints(maxWidth: math.min(240.0, available)),
        padding: EdgeInsets.symmetric(horizontal: small ? 6 : 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!small)
              SizedBox(
                width: 48,
                height: 30,
                child: Stack(
                  children: [
                    for (var i = 0; i < 2; i++)
                      PositionedDirectional(
                        start: i * 18.0,
                        top: 1,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: _alpha(_white, .85)),
                            color: i == 0
                                ? const Color(0xFFD9DBD1)
                                : const Color(0xFFEADBC8),
                          ),
                          child: Icon(
                            Icons.person_outline_rounded,
                            size: 19,
                            color: _alpha(Ui.ink, .75),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            if (!small) const SizedBox(width: 6),
            Flexible(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!small)
                    _text('مراقبت مشترک امروز', size: 12, weight: _semi),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: _text(
                          '${_fa(count)} از ${_fa(goal)}',
                          size: 11,
                          color: Ui.muted,
                        ),
                      ),
                      if (!small || available > 105) ...[
                        const SizedBox(width: 7),
                        for (var i = 0; i < dots; i++)
                          Container(
                            margin: const EdgeInsets.symmetric(horizontal: 1.3),
                            width: 4.5,
                            height: 4.5,
                            decoration: BoxDecoration(
                              color: i < count * dots / goal
                                  ? Ui.primary
                                  : _alpha(Ui.ink, .2),
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actions(bool small) {
    const names = ['غذا', 'بازی', 'نوازش', 'خواب', 'لباس'];
    const icons = [
      Icons.ramen_dining_outlined,
      Icons.sports_baseball_outlined,
      Icons.waving_hand_outlined,
      Icons.nightlight_outlined,
      Icons.checkroom_outlined,
    ];
    return Row(
      children: [
        for (final action in PetAction.values)
          Expanded(
            child: _Press(
              label: names[action.index],
              selected: _life.action == action,
              feedback: false,
              onTap: () => _onActionPressed(action),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final active = _life.action == action;
                  final diameter = math.min(
                    small ? 48.0 : 52.0,
                    constraints.maxWidth - 2,
                  );
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _Frost(
                        radius: 999,
                        selected: active,
                        fill: active
                            ? const Color(0xD9FFFFFF)
                            : const Color(0x94FFFFFF),
                        child: SizedBox.square(
                          dimension: diameter,
                          child: Icon(
                            icons[action.index],
                            size: 24,
                            color: active ? Ui.primary : _alpha(Ui.ink, .85),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 16,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: _text(
                            names[action.index],
                            size: 11,
                            weight: active ? _bold : FontWeight.w500,
                            color: active ? Ui.primary : Ui.ink,
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          color: active ? Ui.primary : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _menu() async {
    final pet = _pet!;
    final result = await _sheet<int>(
      (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _menuRow(
            Icons.edit_outlined,
            'عوض کردن اسم',
            () => Navigator.of(ctx).pop(1),
          ),
          _menuRow(
            Icons.pets_outlined,
            'تغییر پت',
            () => Navigator.of(ctx).pop(2),
          ),
          _gap8,
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _hearts(pet),
          ),
        ],
      ),
      radius: 20,
    );
    if (!mounted) return;
    if (result == 1) await _rename();
    if (result == 2) await _changePet();
  }

  Widget _menuRow(IconData icon, String label, VoidCallback onTap) => _Press(
        label: label,
        onTap: onTap,
        child: SizedBox(
          height: 54,
          child: Row(
            children: [
              Icon(icon, size: 22, color: _alpha(Ui.ink, .85)),
              const SizedBox(width: 12),
              Expanded(
                child: _text(label, weight: _semi, align: TextAlign.start),
              ),
              Icon(
                Icons.chevron_left,
                textDirection: TextDirection.ltr,
                color: _alpha(Ui.ink, .75),
              ),
            ],
          ),
        ),
      );
}

// ============================================================================
// Naming form: shared by initial naming and the rename sheet
// ============================================================================

class _NameForm extends StatefulWidget {
  final String initial;
  final String confirm;
  final ValueChanged<String> onSave;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onCancel;

  const _NameForm({
    required this.initial,
    required this.confirm,
    required this.onSave,
    this.onChanged,
    this.onCancel,
  });

  @override
  State<_NameForm> createState() => _NameFormState();
}

class _NameFormState extends State<_NameForm> {
  late final TextEditingController _controller;
  final _focus = FocusNode();
  bool _error = false;
  int _shake = 0;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String value) {
    widget.onChanged?.call(value);
    if (_error && value.trim().isNotEmpty) setState(() => _error = false);
  }

  void _save() {
    final value = _controller.text.trim();
    if (value.isEmpty) {
      setState(() {
        _error = true;
        _shake++;
      });
      _focus.requestFocus();
      return;
    }
    _focus.unfocus();
    widget.onSave(value);
  }

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey(_shake),
            tween: Tween(begin: 0, end: 1),
            duration: const Duration(milliseconds: 300),
            builder: (context, t, child) => Transform.translate(
              offset: Offset(
                _error ? 6 * math.sin(t * math.pi * 6) * (1 - t * .5) : 0,
                0,
              ),
              child: child,
            ),
            child: _Frost(
              radius: 16,
              selected: _error,
              child: SizedBox(
                height: 54,
                child: Center(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textAlign: TextAlign.center,
                    textInputAction: TextInputAction.done,
                    cursorColor: Ui.primary,
                    style: _style(15, weight: _semi),
                    inputFormatters: [LengthLimitingTextInputFormatter(16)],
                    onChanged: _changed,
                    onSubmitted: (_) => _save(),
                    onTapOutside: (_) => _focus.unfocus(),
                    scrollPadding: const EdgeInsets.only(bottom: 150),
                    decoration: InputDecoration(
                      hintText: 'مثلاً بادی',
                      hintStyle: _style(15, color: Ui.muted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: 25,
            child: _error
                ? Center(
                    child: _text(
                      'یک اسم برای پتت بگذار',
                      size: 12,
                      color: Ui.wine,
                    ),
                  )
                : null,
          ),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 7,
            runSpacing: 7,
            children: [
              for (final n in const ['بادی', 'پنبه', 'موکا', 'لونا', 'تدی', 'برفی'])
                _Press(
                  label: n,
                  onTap: () {
                    _controller.value = TextEditingValue(
                      text: n,
                      selection: TextSelection.collapsed(offset: n.length),
                    );
                    _changed(n);
                  },
                  child: _Frost(
                    radius: 999,
                    child: Container(
                      alignment: Alignment.center,
                      width: 61,
                      height: 44,
                      child: _text(n, size: 13, weight: _semi),
                    ),
                  ),
                ),
            ],
          ),
          _gap20,
          _Primary(label: widget.confirm, onTap: _save),
          if (widget.onCancel != null)
            _Secondary(label: 'انصراف', onTap: widget.onCancel!),
        ],
      );
}

// ============================================================================
// Drawing primitives
// ============================================================================

class _Draw {
  final Canvas c;

  _Draw(this.c);

  Paint fill(Color color) => Paint()
    ..isAntiAlias = true
    ..color = color;

  Paint stroke(Color color, double width) => fill(color)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;

  List<double> _stops(List<Color> colors) => colors.length < 2
      ? const [0, 1]
      : [for (var i = 0; i < colors.length; i++) i / (colors.length - 1)];

  Paint gradient(Rect rect, List<Color> colors, {bool horizontal = false}) =>
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topLeft,
          horizontal ? rect.topRight : rect.bottomLeft,
          colors.length < 2 ? [colors.first, colors.first] : colors,
          _stops(colors),
        );

  Paint radial(Offset centre, double radius, List<Color> colors) => Paint()
    ..shader = ui.Gradient.radial(
      centre,
      math.max(radius, .01),
      colors.length < 2 ? [colors.first, colors.first] : colors,
      _stops(colors),
    );

  void rect(double x, double y, double w, double h, Color color,
      [double r = 0]) {
    final bounds = Rect.fromLTWH(x, y, w, h);
    if (r == 0) {
      c.drawRect(bounds, fill(color));
    } else {
      c.drawRRect(RRect.fromRectAndRadius(bounds, Radius.circular(r)), fill(color));
    }
  }

  void panel(Rect rect, double r, List<Color> colors,
      {bool horizontal = false}) {
    c.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(r)),
      gradient(rect, colors, horizontal: horizontal),
    );
  }

  void oval(double x, double y, double rx, double ry, Color color) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      fill(color),
    );
  }

  void orb(double x, double y, double rx, double ry, List<Color> colors) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      radial(
        Offset(x - rx * .32, y - ry * .42),
        math.max(rx, ry) * 1.52,
        colors,
      ),
    );
  }

  void line(double x, double y, double x2, double y2, Color color,
      [double w = 1]) {
    c.drawLine(Offset(x, y), Offset(x2, y2), stroke(color, w));
  }

  void curve(
    double x,
    double y,
    double cx,
    double cy,
    double ex,
    double ey,
    Color color, [
    double width = 1,
  ]) {
    c.drawPath(
      Path()
        ..moveTo(x, y)
        ..quadraticBezierTo(cx, cy, ex, ey),
      stroke(color, width),
    );
  }

  void shadow(
    double x,
    double y,
    double rx,
    double ry, {
    double opacity = .16,
    double blur = 5,
  }) {
    c.drawOval(
      Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
      fill(_alpha(_black, opacity))
        ..maskFilter = ui.MaskFilter.blur(ui.BlurStyle.normal, blur),
    );
  }

  void local(double x, double y, double scale, VoidCallback draw) {
    c.save();
    c.translate(x, y);
    c.scale(scale);
    draw();
    c.restore();
  }
}

// ============================================================================
// Fixed room painter
// ============================================================================

class _RoomPainter extends CustomPainter {
  final _Light light;

  const _RoomPainter(this.light);

  @override
  bool shouldRepaint(covariant _RoomPainter oldDelegate) =>
      oldDelegate.light != light;

  @override
  void paint(Canvas canvas, Size size) {
    final d = _Draw(canvas);
    final w = size.width;
    final h = size.height;
    final s = math.min(w / 390, h / 650);
    final floorY = h * .525;
    final all = Offset.zero & size;
    final random = math.Random(4061);
    canvas.save();
    canvas.clipRect(all);
    canvas.drawRect(
      all,
      d.gradient(all, const [
        Color(0xFFF3E7D8),
        Color(0xFFEAD9C2),
      ]),
    );

    for (var i = 0; i < 570; i++) {
      final x = random.nextDouble() * w;
      final y = random.nextDouble() * floorY;
      d.oval(x, y, .35 + random.nextDouble(), .55,
          _alpha(i.isEven ? _white : _black, .025));
    }

    final windowW = math.min(w * .46, h * .34);
    final windowH = math.min(h * .38, windowW * 1.85);
    final windowX = w * .13;
    final windowY = floorY - windowH - 47 * s;
    _window(d, Rect.fromLTWH(windowX, windowY, windowW, windowH), s);
    _curtains(d, windowX, windowY, windowW, windowH, s);

    d.local(w * .79, floorY - 246 * s, s, () => _frame(d));
    d.local(w * .805, floorY - 130 * s, s, () => _shelf(d));

    _floor(d, size, floorY, s, random);

    final wash = Path()
      ..moveTo(windowX, windowY + windowH * .48)
      ..lineTo(windowX + windowW, windowY + windowH * .7)
      ..lineTo(w * .84, h * .85)
      ..lineTo(w * .03, h * .78)
      ..close();
    canvas.drawPath(
      wash,
      d.gradient(
        Rect.fromLTRB(0, windowY, w, h * .86),
        [
          _alpha(const Color(0xFFFFF8D8), .22 * light.sun),
          _alpha(const Color(0xFFFFE9B6), .05 * light.sun),
        ],
      ),
    );

    d.local(w * .276, floorY + 42 * s, s, () => _sofa(d));
    d.local(w * .838, floorY + 25 * s, s, () => _tableLamp(d));
    d.local(w * .917, floorY + 22 * s, s * .9, () => _plant(d, 1.27));

    _rug(d, size, s);
    d.local(w * .834, h * .605, s, () => _bed(d));
    d.local(w * .135, h * .733, s, () => _bowl(d));
    d.local(w * .84, h * .745, s, () => _rope(d));

    canvas.drawRect(all, d.fill(light.tint));
    final lampCentre = Offset(w * .838, floorY - 85 * s);
    final glowRadius = 132 * s;
    canvas.drawCircle(
      lampCentre,
      glowRadius,
      d.radial(lampCentre, glowRadius, [
        _alpha(const Color(0xFFFFDF99), .49 * light.lamp),
        _alpha(const Color(0xFFFFBC61), .18 * light.lamp),
        _alpha(const Color(0xFFFFBC61), 0),
      ]),
    );

    canvas.drawRect(
      all,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset(w * .48, h * .49),
          math.sqrt(w * w + h * h) * .56,
          const [Color(0x00000000), Color(0x00000000), Color(0x10000000)],
          const [0, .53, 1],
        ),
    );
    canvas.restore();
  }

  void _window(_Draw d, Rect r, double s) {
    final c = d.c;
    final rng = math.Random(28);
    final frame = r.inflate(7 * s);
    d.shadow(r.center.dx, r.bottom + 5 * s, r.width * .58, 7 * s);
    d.panel(frame, 3 * s, const [
      Color(0xFFB69E83), Color(0xFFFFF9E9), Color(0xFFD5BEA2),
    ], horizontal: true);
    c.save();
    c.clipRect(r);
    c.drawRect(r, d.gradient(r, [light.sky, light.horizon]));
    for (var i = 0; i < 34; i++) {
      final x = r.left + rng.nextDouble() * r.width;
      final y = r.top + rng.nextDouble() * r.height * .6;
      d.oval(x, y, s * .85, s * .85, _alpha(_white, .86 * light.stars));
    }
    final moon = Offset(r.left + r.width * .32, r.top + r.height * .22);
    c.drawCircle(
      moon,
      32 * s,
      d.radial(moon, 32 * s, [
        _alpha(_white, .45 * light.stars),
        _alpha(_white, 0),
      ]),
    );
    d.oval(moon.dx, moon.dy, 8 * s, 8 * s, _alpha(_white, .73 * light.stars));

    for (var i = 0; i < 9; i++) {
      final x = r.left - 6 * s + i * r.width / 8;
      final y = r.top + r.height * (.54 + rng.nextDouble() * .16);
      final bw = r.width * .18;
      d.rect(x, y, bw, r.bottom - y,
          _blend(const Color(0xFFB6B5A8), const Color(0xFF303849), light.stars));
      c.drawPath(
        Path()
          ..moveTo(x - 2 * s, y)
          ..lineTo(x + bw / 2, y - 10 * s)
          ..lineTo(x + bw + 2 * s, y)
          ..close(),
        d.fill(_blend(
          const Color(0xFFA58B7B),
          const Color(0xFF262D41),
          light.stars,
        )),
      );
      for (var j = 0; j < 3; j++) {
        d.rect(x + 4 * s + j * 6 * s, y + 6 * s, 2.5 * s, 4 * s,
            _alpha(const Color(0xFFFFD986), light.stars * .9));
      }
    }

    for (var i = 0; i < 65; i++) {
      final x = r.left + rng.nextDouble() * r.width;
      final y = r.top + r.height * (.66 + rng.nextDouble() * .4);
      final a = (8 + rng.nextDouble() * 21) * s;
      final green = _blend(
        const Color(0xFF76925D),
        const Color(0xFFB9C689),
        rng.nextDouble(),
      );
      d.orb(x, y, a, a * .91, [
        _blend(green, const Color(0xFF253E45), light.stars),
        _blend(const Color(0xFF627C4D), const Color(0xFF1A3034), light.stars),
      ]);
    }
    for (var i = 0; i < 3; i++) {
      final x = r.left + r.width * (.14 + i * .36);
      d.line(x, r.top, x - r.width * .38, r.bottom,
          _alpha(_white, .1), (i == 1 ? 14 : 5) * s);
    }
    c.restore();

    for (final x in [r.left, r.center.dx, r.right]) {
      d.rect(x - 2.8 * s, r.top, 5.6 * s, r.height,
          const Color(0xFFF5E8D4));
      d.line(x + 2.7 * s, r.top, x + 2.7 * s, r.bottom,
          const Color(0x559B7F64), s);
    }
    d.rect(r.left, r.top + r.height * .43, r.width, 5 * s,
        const Color(0xFFF6EBDC));
    d.panel(
      Rect.fromLTWH(r.left - 13 * s, r.bottom, r.width + 26 * s, 10 * s),
      2 * s,
      const [Color(0xFFFFF7E9), Color(0xFFC2A78A)],
    );
  }

  void _curtains(
    _Draw d,
    double x,
    double y,
    double w,
    double h,
    double s,
  ) {
    d.line(x - 31 * s, y - 13 * s, x + w + 31 * s, y - 13 * s,
        const Color(0xFF957255), 3.5 * s);
    for (final side in [-1.0, 1.0]) {
      final edge = side < 0 ? x : x + w;
      final c = d.c;
      c.save();
      c.translate(edge, y - 11 * s);
      c.scale(side, 1);
      final height = h + 33 * s;
      final path = Path()
        ..moveTo(-27 * s, 0)
        ..lineTo(27 * s, 0)
        ..quadraticBezierTo(22 * s, height * .55, 31 * s, height)
        ..quadraticBezierTo(8 * s, height + 7 * s, -18 * s, height)
        ..quadraticBezierTo(-6 * s, height * .72, 1 * s, height * .6)
        ..quadraticBezierTo(-19 * s, height * .32, -27 * s, 0);
      c.drawPath(path, d.fill(const Color(0xFFE7D3B8)));
      c.save();
      c.clipPath(path);
      for (var i = 0; i < 9; i++) {
        final a = (-30 + i * 7.5) * s;
        final fold = Path()
          ..moveTo(a, 0)
          ..quadraticBezierTo(a + 15 * s, height * .52, a + 9 * s, height);
        c.drawPath(
          fold,
          d.stroke(
            i.isEven ? const Color(0x66FFF8EA) : const Color(0x34966C49),
            (i.isEven ? 6 : 4) * s,
          ),
        );
      }
      c.restore();
      d.curve(-2 * s, height * .59, 11 * s, height * .62, 25 * s,
          height * .59, const Color(0xFFB99A72), 5 * s);
      d.curve(-2 * s, height * .58, 11 * s, height * .61, 25 * s,
          height * .58, const Color(0xFFEFD8AC), 1.5 * s);
      c.restore();
    }
  }

  void _frame(_Draw d) {
    d.rect(-32, -40, 64, 80, const Color(0xFFB28B63), 3);
    d.rect(-28, -36, 56, 72, const Color(0xFFFFF6E5), 1);
    d.rect(-23, -30, 46, 60, const Color(0xFFE4DFCA));
    d.curve(-10, 23, 9, 0, 6, -23, const Color(0xFF728064), 1.4);
    for (var i = 0; i < 5; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      d.c.save();
      d.c.translate(-5 + i * 2.8, 13 - i * 7.0);
      d.c.rotate(side * .77);
      d.orb(0, -6, 4, 9, const [
        Color(0xFFAAB18C), Color(0xFF6B785E),
      ]);
      d.c.restore();
    }
  }

  void _shelf(_Draw d) {
    d.shadow(0, 5, 56, 4, blur: 3);
    d.panel(const Rect.fromLTWH(-55, -4, 110, 8), 2, const [
      Color(0xFFD7AC7A), Color(0xFF91623F),
    ]);
    for (final x in [-39.0, 39.0]) {
      d.line(x, 4, x, 22, const Color(0xFF9B7453), 3);
      d.line(x, 19, x + 10, 4, const Color(0xFF9B7453), 2);
    }
    const colors = [
      Color(0xFF8E9C82), Color(0xFFB5765B), Color(0xFFD7B777),
      Color(0xFF687E88), Color(0xFFBCA594),
    ];
    for (var i = 0; i < 5; i++) {
      final height = 23 + (i * 7 % 13).toDouble();
      final x = -47 + i * 8.5;
      d.rect(x, -height - 4, 7.5, height, colors[i], 1);
      d.line(x + 1, -height + 1, x + 6, -height + 1,
          const Color(0x88FFF3D5), 1);
      d.line(x + 1, -10, x + 6, -10, const Color(0x88FFF3D5), 1);
    }
    d.local(28, -4, .63, () => _plant(d, 1));
  }

  void _plant(_Draw d, double height) {
    final rng = math.Random(11);
    for (var i = 0; i < 15; i++) {
      final side = i.isEven ? 1.0 : -1.0;
      final x = side * (6 + rng.nextDouble() * 22);
      final y = -(34 + rng.nextDouble() * 45) * height;
      d.curve(0, -12, x * .2, y * .72, x, y,
          const Color(0xFF586948), 1.4);
      d.c.save();
      d.c.translate(x, y);
      d.c.rotate(side * (.4 + rng.nextDouble() * .8));
      d.orb(0, -5, 7 + rng.nextDouble() * 3, 13, [
        const Color(0xFFA0B47B),
        i.isEven ? const Color(0xFF536F42) : const Color(0xFF405C38),
      ]);
      d.line(0, 6, 0, -15, const Color(0x668FA673), .7);
      d.c.restore();
    }
    d.shadow(0, 0, 19, 4);
    final pot = Path()
      ..moveTo(-19, -26)
      ..lineTo(19, -26)
      ..lineTo(15, -2)
      ..quadraticBezierTo(0, 3, -15, -2)
      ..close();
    d.c.drawPath(
      pot,
      d.gradient(const Rect.fromLTWH(-19, -26, 38, 26), const [
        Color(0xFFC0A580), Color(0xFFF0DEC4), Color(0xFFBFA487),
      ], horizontal: true),
    );
    d.oval(0, -26, 19, 4, const Color(0xFFAA8C6A));
    d.oval(0, -27, 16, 2.7, const Color(0xFF68523A));
  }

  void _floor(_Draw d, Size size, double y, double s, math.Random random) {
    final w = size.width;
    final h = size.height;
    d.rect(0, y - 9 * s, w, 11 * s, const Color(0xFFDBC4A8));
    d.line(0, y - 9 * s, w, y - 9 * s, const Color(0xFFFFF2DE), 1.3 * s);
    var cursor = y;
    var row = 0;
    while (cursor < h && row < 60) {
      final bh = math.max(5.0, (17 + row * 2.5) * s);
      final plank = math.max(38.0, (112 + row * 7) * s);
      var x = -random.nextDouble() * plank;
      while (x < w) {
        final pw = plank * (.75 + random.nextDouble() * .53);
        final tone = _blend(
          const Color(0xFFB88459),
          const Color(0xFFE1B98B),
          random.nextDouble() * .65 + .25,
        );
        final r = Rect.fromLTWH(x, cursor, pw, bh);
        d.c.drawRect(r, d.gradient(r, [
          _blend(tone, const Color(0xFF6F482D), .08),
          tone,
          _blend(tone, _white, .08),
        ]));
        d.line(x, cursor, x + pw, cursor, const Color(0x50865E40), .8);
        d.line(x, cursor, x, cursor + bh, const Color(0x40865E40), .7);
        for (var j = 0; j < 6; j++) {
          final gy = cursor + random.nextDouble() * bh;
          d.curve(
            x + pw * .08,
            gy,
            x + pw * .55,
            gy + (random.nextDouble() - .5) * 5 * s,
            x + pw * .91,
            gy + s,
            j.isEven ? const Color(0x17754C30) : const Color(0x1BFFF0D4),
            .6,
          );
        }
        x += pw;
      }
      cursor += bh;
      row++;
    }
    final floor = Rect.fromLTRB(0, y, w, h);
    d.c.drawRect(floor, d.gradient(floor, const [
      Color(0x4563402A), Color(0x0063402A), Color(0x108F5E35),
    ]));
    final sheen = Offset(w * .29, h * .65);
    d.c.drawCircle(
      sheen,
      w * .42,
      d.radial(sheen, w * .42, [
        _alpha(const Color(0xFFFFF4D8), .32 * light.sun),
        _alpha(_white, 0),
      ]),
    );
  }

  void _sofa(_Draw d) {
    d.shadow(5 + light.shadow * 8, -1, 120, 15, blur: 9);
    for (final x in [-84.0, 82.0]) {
      d.panel(Rect.fromLTWH(x, -25, 12, 25), 2, const [
        Color(0xFF69412D), Color(0xFFA36F47),
      ]);
    }
    d.panel(const Rect.fromLTWH(-112, -132, 224, 104), 19, const [
      Color(0xFFE2CEB1), Color(0xFFC0A383), Color(0xFF9D7A59),
    ]);
    for (var i = 0; i < 2; i++) {
      final x = -101 + i * 101.0;
      final r = Rect.fromLTWH(x, -139, 100, 85);
      d.panel(r, 15, const [
        Color(0xFFEAD8BF), Color(0xFFD5BDA0), Color(0xFFBF9E7D),
      ]);
      d.c.drawRRect(
        RRect.fromRectAndRadius(r.deflate(4), const Radius.circular(13)),
        d.stroke(const Color(0x558E6F53), .85),
      );
      for (var j = 0; j < 8; j++) {
        d.curve(x + 8, -127 + j * 8.0, x + 48, -122 + j * 8.0,
            x + 92, -126 + j * 8.0, const Color(0x16FFFFFF), .8);
      }
    }
    d.panel(const Rect.fromLTWH(-112, -63, 224, 46), 11, const [
      Color(0xFFDEC7AD), Color(0xFFB29070),
    ]);
    d.panel(const Rect.fromLTWH(-100, -79, 200, 34), 13, const [
      Color(0xFFF2E0C6), Color(0xFFD4B796), Color(0xFFBD9D7D),
    ]);
    d.line(-91, -52, 91, -52, const Color(0x66997759), 1);
    for (final x in [-111.0, 92.0]) {
      d.panel(Rect.fromLTWH(x, -106, 26, 83), 11, const [
        Color(0xFFECD9C1), Color(0xFFC4A280),
      ]);
    }
    _cushion(d, -53, -97, -.21, const Color(0xFF95A38A));
    _cushion(d, 41, -96, .17, const Color(0xFFEFDCC0));
    final blanket = Path()
      ..moveTo(-91, -78)
      ..quadraticBezierTo(-57, -90, -21, -72)
      ..quadraticBezierTo(-5, -52, -13, -8)
      ..quadraticBezierTo(-39, 2, -69, -9)
      ..quadraticBezierTo(-58, -52, -91, -78);
    d.c.drawPath(
      blanket,
      d.gradient(const Rect.fromLTWH(-85, -84, 75, 85), const [
        Color(0xFFE0C6A7), Color(0xFFFFEBD1), Color(0xFFC5A384),
      ], horizontal: true),
    );
    d.c.save();
    d.c.clipPath(blanket);
    for (var i = 0; i < 9; i++) {
      final x = -91 + i * 9.0;
      d.curve(x, -84, x + 24, -49, x + 16, -3,
          i.isEven ? const Color(0x55FFF7E6) : const Color(0x37967656), 3);
    }
    d.c.restore();
    for (var i = 0; i < 12; i++) {
      final x = -66 + i * 4.5;
      d.line(x, -8, x - 1, -3 + math.sin(i.toDouble()) * 2,
          const Color(0xFFE7CBAB), 1.4);
    }
  }

  void _cushion(_Draw d, double x, double y, double angle, Color base) {
    d.c.save();
    d.c.translate(x, y);
    d.c.rotate(angle);
    d.shadow(0, 24, 27, 6, blur: 4);
    final r = const Rect.fromLTWH(-30, -29, 60, 58);
    d.panel(r, 10, [
      _blend(base, _white, .27),
      base,
      _blend(base, _black, .14),
    ]);
    d.c.drawRRect(
      RRect.fromRectAndRadius(r.deflate(4), const Radius.circular(8)),
      d.stroke(_alpha(_black, .1), .8),
    );
    for (var i = 0; i < 9; i++) {
      d.line(-23 + i * 5.5, -22, -22 + i * 5.5, 22,
          const Color(0x15FFFFFF), .8);
      d.line(-23, -22 + i * 5.5, 23, -21 + i * 5.5,
          const Color(0x10000000), .7);
    }
    d.c.restore();
  }

  void _tableLamp(_Draw d) {
    d.shadow(3, 1, 39, 8);
    for (final x in [-24.0, 23.0]) {
      d.line(x, -48, x + x * .12, 0, const Color(0xFF865638), 6);
      d.line(x - 1, -48, x + x * .12 - 1, 0,
          const Color(0xFFC89765), 1.5);
    }
    d.panel(const Rect.fromLTWH(-36, -55, 72, 11), 4, const [
      Color(0xFFE8BD87), Color(0xFF97623A),
    ]);
    d.oval(0, -55, 36, 6, const Color(0xFFDCB07B));
    d.shadow(-6, -55, 16, 3);
    d.orb(-6, -68, 13, 16, const [
      Color(0xFFFFE3AF), Color(0xFFB58A59), Color(0xFF946940),
    ]);
    d.line(-6, -82, -6, -105, const Color(0xFFAA8250), 3);
    final shade = Path()
      ..moveTo(-23, -125)
      ..lineTo(11, -125)
      ..lineTo(21, -88)
      ..quadraticBezierTo(-6, -83, -33, -88)
      ..close();
    d.c.drawPath(
      shade,
      d.gradient(const Rect.fromLTWH(-33, -125, 54, 40), [
        const Color(0xFFCEB494),
        _blend(const Color(0xFFFFF1D8), const Color(0xFFFFD47E), light.lamp),
        const Color(0xFFCBB194),
      ], horizontal: true),
    );
    d.oval(-6, -88, 27, 3,
        _blend(const Color(0xFFDFCAAA), const Color(0xFFFFE098), light.lamp));
  }

  void _rug(_Draw d, Size size, double s) {
    final w = size.width;
    final h = size.height;
    final rect = Rect.fromCenter(
      center: Offset(w * .5, h * .745),
      width: w * .955,
      height: h * .335,
    );
    final radius = Radius.elliptical(rect.width * .24, rect.height * .36);
    final shape = RRect.fromRectAndRadius(rect, radius);
    d.shadow(rect.center.dx, rect.bottom - 7 * s, rect.width * .43, 13 * s);
    d.c.drawRRect(shape, d.gradient(rect, const [
      Color(0xFFD6B99B), Color(0xFFF1DDC1), Color(0xFFE7CEAE),
    ]));
    d.c.save();
    d.c.clipRRect(shape);
    for (var i = 0; i < 4; i++) {
      d.c.drawRRect(
        shape.deflate((5 + i * 5) * s),
        d.stroke(
          i.isEven ? const Color(0x70B58D68) : const Color(0x89FFF1D6),
          (i.isEven ? 2.2 : 1.4) * s,
        ),
      );
    }
    final step = math.max(12.0, 24 * s);
    for (double y = rect.top + 23 * s; y < rect.bottom; y += step * .7) {
      for (double x = rect.left + 12 * s; x < rect.right; x += step) {
        d.c.drawPath(
          Path()
            ..moveTo(x, y - 4 * s)
            ..lineTo(x + 7 * s, y)
            ..lineTo(x, y + 4 * s)
            ..lineTo(x - 7 * s, y)
            ..close(),
          d.stroke(const Color(0x27966C49), .85 * s),
        );
      }
    }
    final rng = math.Random(407);
    for (var i = 0; i < 1100; i++) {
      final x = rect.left + rng.nextDouble() * rect.width;
      final y = rect.top + rng.nextDouble() * rect.height;
      d.line(x, y, x + 2.1 * s, y + .55 * s,
          i.isEven ? const Color(0x2AFFF8E5) : const Color(0x16836245), .7);
    }
    d.c.restore();
    for (var i = 0; i < 65; i++) {
      final x = rect.left + rect.width * (.19 + .62 * i / 64);
      d.line(x, rect.bottom - 2 * s, x + math.sin(i * 1.3) * 2 * s,
          rect.bottom + (3 + i % 4) * s, const Color(0xFFD3B894), 1.2 * s);
    }
  }

  void _bed(_Draw d) {
    d.shadow(0, 10, 48, 12);
    d.orb(0, 0, 48, 23, const [
      Color(0xFFB6BBA8), Color(0xFF8E9C86), Color(0xFF687B68),
    ]);
    d.orb(0, -3, 40, 17, const [
      Color(0xFF6E7D68), Color(0xFF82917C), Color(0xFFA2AD98),
    ]);
    d.orb(0, -2, 33, 13, const [
      Color(0xFFEADBC5), Color(0xFFCDBA9F),
    ]);
    for (var i = 0; i < 5; i++) {
      d.curve(-25, -9 + i * 3.0, -8, -3 + i * 3.0, 7,
          -8 + i * 3.0, const Color(0xFFBFA487), 1.5);
    }
    d.curve(-42, 2, 0, 31, 42, 2, const Color(0xFFAAB5A0), 7);
    d.curve(-42, 0, 0, 27, 42, 0, const Color(0x66FFFFFF), 1.2);
  }

  void _bowl(_Draw d) {
    d.shadow(0, 8, 24, 6);
    final path = Path()
      ..moveTo(-17, -10)
      ..lineTo(17, -10)
      ..lineTo(23, 7)
      ..quadraticBezierTo(0, 15, -23, 7)
      ..close();
    d.c.drawPath(
      path,
      d.gradient(const Rect.fromLTWH(-23, -10, 46, 24), const [
        Color(0xFF9C6952), Color(0xFFE1AD88), Color(0xFFB47C5B),
      ], horizontal: true),
    );
    d.oval(0, -10, 18, 6, const Color(0xFFF0D1B1));
    d.orb(0, -10, 15.5, 4.5, const [
      Color(0xFF8D6B55), Color(0xFF624735), Color(0xFFC79E7D),
    ]);
    d.curve(-20, 5, 0, 11, 20, 5, const Color(0x66FFF0D5), 1.2);
  }

  void _rope(_Draw d) {
    d.shadow(0, 4, 24, 5);
    for (var i = 0; i < 18; i++) {
      final t = i / 17;
      final x = -21 + 42 * t;
      final y = math.sin(t * math.pi * 2) * 4;
      d.line(x - 2, y - 3, x + 2, y + 3,
          i.isEven ? const Color(0xFFB58B5F) : const Color(0xFFDEC399), 3);
    }
    for (final x in [-21.0, 21.0]) {
      d.orb(x, 0, 6, 5, const [
        Color(0xFFE1C49C), Color(0xFFA37A50),
      ]);
    }
  }
}

class _BallPainter extends CustomPainter {
  final ValueNotifier<double> bounce;
  final _Light light;

  _BallPainter(this.bounce, this.light) : super(repaint: bounce);

  @override
  bool shouldRepaint(covariant _BallPainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.bounce != bounce;

  @override
  void paint(Canvas canvas, Size size) {
    final d = _Draw(canvas);
    final s = math.min(size.width / 390, size.height / 650);
    d.local(size.width * .758, size.height * .784, s, () {
      d.shadow(1, 11, 14 - bounce.value * .24, 4);
      canvas.translate(0, -bounce.value);
      d.orb(0, 0, 12, 12, const [
        Color(0xFFEBCFA0), Color(0xFFBD8850), Color(0xFF8B5C38),
      ]);
      for (var i = 0; i < 6; i++) {
        canvas.save();
        canvas.rotate(i * math.pi / 6);
        d.curve(-10, -5, 3, 6, 10, 5, const Color(0x88F8DBAB), .9);
        canvas.restore();
      }
      d.curve(-9, 8, -1, 14, 10, 6, const Color(0xFF688F95), 2.4);
      d.oval(0, 0, 12, 12, light.tint);
    });
  }
}

// ============================================================================
// Responsive animal stage
// ============================================================================

class _Stage {
  final Size size;
  final double top;
  final double bottom;
  final bool compact;
  final double sideWidth;
  final double uiWidth;
  final double growth;
  final PetBreed breed;

  late final double scale;
  late final double feet;
  late final double centreX;
  late final double travel;

  _Stage({
    required this.size,
    required this.top,
    required this.bottom,
    required this.compact,
    required this.sideWidth,
    required this.uiWidth,
    required this.growth,
    required this.breed,
  }) {
    final usable = math.max(1.0, bottom - top);
    final desired = math.min(size.width / 390, size.height / 720) *
        growth *
        breed.sizeFactor;
    final horizontal = size.width / 260;
    final shortOffset = compact ? math.min(78.0, usable * .32) : 0.0;
    final headroom = usable - shortOffset;
    final fit = math.min(horizontal, headroom / 213);
    scale = math.max(.01, math.min(desired, fit));
    final minimum = top + shortOffset + 194 * scale;
    final maximum = math.max(minimum, bottom - 7 * scale);
    feet = (size.height * .72).clamp(minimum, maximum).toDouble();
    centreX = size.width * .5;
    travel = math.max(
      0.0,
      math.min(size.width * .135, size.width * .5 - 114 * scale),
    );
  }

  double x(_Life life, PetState pet) {
    final hungry = _unit((30 - pet.hunger) / 30);
    final walkX = _mix(life.position, -.93, hungry);
    final play = life.action == PetAction.play ? life.reaction : 0.0;
    final sleep = life.action == PetAction.sleep ? life.reaction : 0.0;
    return centreX +
        travel * (walkX + .46 * play + .48 * sleep).clamp(-1.0, 1.0);
  }

  Offset centre(_Life life, PetState pet) =>
      Offset(x(life, pet), feet - scale * (79 - 27 * life.weight(PetPose.lie)));
}

// ============================================================================
// Parametric animal painter
// ============================================================================

class _AnimalPainter extends CustomPainter {
  final PetBreed breed;
  final PetState? pet;
  final _Life? life;
  final AnimationController? clock;
  final _Stage? stage;
  final _Light light;
  final double growthScale;
  final Map<String, String> wornBySlot;
  final bool portrait;

  _AnimalPainter({
    required this.breed,
    this.pet,
    this.life,
    this.clock,
    this.stage,
    this.light = _Light.studio,
    this.growthScale = 1,
    this.wornBySlot = const {},
    this.portrait = false,
  }) : super(repaint: clock);

  late _Draw d;
  late Canvas c;
  late Color base;
  late Color pale;
  late Color dark;
  late Color furShadow;
  late double time;
  late double fluff;
  late double happy;
  late double tired;
  late double hungry;
  late double low;
  late double lie;
  late double walk;
  late double groom;
  late double stretch;
  late double yawn;
  late double reaction;
  late double sniff;
  late double bow;
  late double stroke;
  late double sleep;
  late double spin;
  late double breath;
  late double step;
  late double shift;
  late double gazeX;
  late double gazeY;
  late double headTilt;
  late double eyeOpen;
  late double hop;
  late double bodyY;
  late double headY;
  late double bodyX;
  late double headX;
  late double bodyW;
  late double bodyH;
  late double moodDroop;
  late double tailMotion;
  late double mouth;
  late double poseTime;

  bool get cat => breed.cat;
  _Mark get mark => breed.marking;
  bool get longCoat =>
      mark == _Mark.flowing ||
      mark == _Mark.persian ||
      mark == _Mark.ragdoll ||
      mark == _Mark.tabby ||
      mark == _Mark.goldenCat;

  Color _lit(Color color) {
    final strength = light.tint.alpha / 255 * .57;
    final a = _blend(color, light.tint.withAlpha(255), strength);
    return _blend(a, const Color(0xFF79523C), (life?.dim ?? 0) * .2);
  }

  @override
  bool shouldRepaint(covariant _AnimalPainter oldDelegate) =>
      oldDelegate.breed != breed ||
      oldDelegate.light != light ||
      oldDelegate.portrait != portrait ||
      oldDelegate.stage != stage ||
      oldDelegate.growthScale != growthScale ||
      oldDelegate.wornBySlot != wornBySlot ||
      oldDelegate.clock != clock;

  void _sample() {
    final a = life;
    time = a?.time ?? 0;
    fluff = breed.fluff;
    base = _lit(breed.base);
    pale = _lit(breed.light);
    dark = _lit(breed.dark);
    furShadow = _blend(dark, const Color(0xFF493728), .18);
    happy = _unit(((pet?.happiness ?? 80) - 18) / 57);
    tired = _unit((45 - (pet?.energy ?? 85)) / 40);
    hungry = _unit((42 - (pet?.hunger ?? 80)) / 40);
    low = math.min(tired, math.min(hungry, 1 - happy));
    reaction = a?.reaction ?? 0;
    sniff = a?.action == PetAction.food ? reaction : 0;
    bow = a?.action == PetAction.play ? reaction : 0;
    stroke = a?.action == PetAction.stroke ? reaction : 0;
    sleep = a?.action == PetAction.sleep ? reaction : 0;
    spin = a?.action == PetAction.clothes ? reaction : 0;
    lie = math.max(a?.weight(PetPose.lie) ?? 0, sleep);
    walk = a?.weight(PetPose.walk) ?? 0;
    groom = a?.weight(PetPose.groom) ?? 0;
    stretch = a?.weight(PetPose.stretch) ?? 0;
    poseTime = time - (a?.poseStart ?? time);
    yawn = (a?.weight(PetPose.yawn) ?? 0) *
        math.sin(math.pi * _unit((poseTime - .1) / 1.2));
    breath = _wave(a?.breathPhase ?? .2) * (1 - low * .7);
    step = math.sin(time * math.pi * 4.4) * walk * (1 - tired * .45);
    shift = (a?.shift ?? 0) * (1 - low);
    final glance = a?.gaze(0) ?? 0;
    final turn = a?.gaze(.12) ?? 0;
    gazeX = ((a?.gazeX ?? 0) * glance * (1 - reaction) -
            sniff * 1.15 +
            bow * .95 +
            sleep * .8)
        .clamp(-1.0, 1.0)
        .toDouble();
    gazeY = (a?.gazeY ?? 0) * glance + sniff * .9 + sleep * .7;
    headTilt = (a?.tilt ?? 0) * turn * _rad(8) +
        stroke * .21 -
        sniff * .12 +
        sleep * .32 +
        groom * (cat ? -.32 : .23);
    eyeOpen = _unit(
      (1 - (a?.blink ?? 0)) *
          (1 - tired * .48) *
          (1 - stroke * .96) *
          (1 - sleep) *
          (1 - yawn * .92) *
          (1 - low * .22),
    );
    final elapsed = a?.elapsed ?? 0;
    final playHop = math.sin(math.pi * _unit((elapsed - .4) / .78));
    hop = a?.tappedPet == true
        ? math.sin(math.pi * _unit(elapsed / .83)) * 13
        : bow * playHop * 14 + spin * math.sin(math.pi * (a?.progress ?? 0)) * 12;
    final leg = breed.legLength;
    bodyW = 38 * breed.bodyLength * (1 + lie * .27 + stretch * .18);
    bodyH = 41 * breed.bodyHeight * (1 - lie * .36 - stretch * .12);
    bodyY = -29 - 26 * leg + lie * 25 - stretch * 6 -
        step.abs() * 2 - breath * .8 + bow * 2;
    bodyX = -7 + shift * 2 + bow * math.sin(time * 25) * 3;
    headY = -97 - leg * 18 + lie * (39 + tired * 11) +
        sniff * 14 + bow * (18 - playHop * 12) +
        stretch * 19 + groom * 10 +
        low * 11 - breath * 1.25 - step.abs() * 2;
    headX = 6 + shift * 1.8 + (a?.gazeX ?? 0) * turn * 4 -
        sniff * 6 + stroke * 8 + sleep * 11 +
        stretch * 13 + walk * (a?.direction ?? 1) * 5;
    moodDroop = _unit(hungry * .74 + tired * .5 + low * .6 + sleep * .45);
    final tailPhase = (a?.tailPhase ?? .15) * math.pi * 2;
    final wag = cat
        ? _rad(14) * math.sin(tailPhase) + .035 * math.sin(tailPhase * 3)
        : _rad(_mix(7, 22, happy)) * math.sin(tailPhase);
    tailMotion = wag * (1 - hungry * .88) * (1 - low) * (1 - sleep);
    mouth = _unit(
      (cat ? .035 : .16 + happy * .48) * (1 - moodDroop) +
          yawn * .94 +
          bow * .18 +
          stroke * .08 +
          (cat ? 0 : .045 * math.sin(time * 7)),
    ) * (1 - sleep);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    c = canvas;
    d = _Draw(c);
    _sample();
    c.save();
    if (portrait) {
      c.clipRect(Offset.zero & size);
      final tallEars = breed.ear == _Ear.giant || breed.ear == _Ear.tufted;
      final portraitScale = math.min(
        size.width / (128 * breed.headSize),
        size.height / (tallEars ? 135 : 125),
      );
      c.translate(size.width / 2, size.height * (tallEars ? .57 : .53));
      c.scale(portraitScale);
      d.shadow(0, 56, 47, 7, opacity: .14);
      _coatOval(0, 53, 39 * breed.bodyLength, 47, base, 71);
      _chest(0, 45, 30, 37);
      _head(0, 0);
    } else {
      final a = life!;
      final layout = stage!;
      final state = pet!;
      c.translate(layout.x(a, state), layout.feet);
      c.scale(layout.scale);
      d.shadow(
        bodyX + 2 + light.shadow * 4,
        -1,
        bodyW + 14,
        7 + lie * 3,
        opacity: .16 - hop * .003,
        blur: 4,
      );
      d.shadow(7, -1, 26, 3, opacity: .13, blur: 2);
      c.translate(0, -hop);
      if (spin > 0) {
        final phase = _ease(a.progress) * math.pi * 2;
        c.translate(0, -75);
        c.rotate(math.sin(phase) * .13 * spin);
        c.scale(1 - math.sin(phase).abs() * .64 * spin, 1);
        c.translate(math.sin(phase) * 13 * spin, 75);
      }
      _tail();
      _farLegs();
      _body();
      _frontLegs();
      _head(headX, headY);
      _clothes();
      _particles();
    }
    c.restore();
  }

  void _coatOval(
    double x,
    double y,
    double rx,
    double ry,
    Color color,
    int seed, {
    double? volume,
    int hairs = 80,
  }) {
    final f = volume ?? fluff;
    final rng = math.Random(seed);
    final rect = Rect.fromCenter(
      center: Offset(x, y),
      width: rx * 2,
      height: ry * 2,
    );
    final shade = _blend(color, furShadow, .43);
    final highlight = _blend(color, pale, .49);
    if (f > .42) {
      final n = (20 + f * 15).round();
      for (var i = 0; i < n; i++) {
        final angle = math.pi * 2 * i / n;
        final px = x + math.cos(angle) * rx * .92;
        final py = y + math.sin(angle) * ry * .92;
        final r = math.min(rx, ry) * (.105 + rng.nextDouble() * .11) * f;
        final tuftColor = _blend(
          highlight,
          shade,
          .42 + .3 * math.sin(angle) + .18 * math.cos(angle),
        );
        d.oval(px, py, r * 1.25, r * 1.35, tuftColor);
      }
    }
    c.drawOval(
      rect,
      d.radial(
        Offset(x - rx * .35, y - ry * .45),
        math.max(rx, ry) * 1.52,
        [highlight, color, _blend(color, shade, .86)],
      ),
    );
    c.save();
    c.clipPath(Path()..addOval(rect));
    for (var i = 0; i < hairs; i++) {
      final u = rng.nextDouble() * 2 - 1;
      final v = rng.nextDouble() * 2 - 1;
      if (u * u + v * v > 1) continue;
      final px = x + rx * u;
      final py = y + ry * v;
      final length = (1.6 + rng.nextDouble() * 4.2) * (.68 + f * 1.4);
      final delta = (u * 1.7 + rng.nextDouble() - .5) * f;
      final tint = i.isEven ? pale : dark;
      final color = _alpha(tint, .09 + rng.nextDouble() * .15);
      final path = Path()
        ..moveTo(px, py)
        ..quadraticBezierTo(px + delta * .7, py + length * .55,
            px + delta * 1.6, py + length)
        ..quadraticBezierTo(px + delta * .55 - .6, py + length * .5,
            px - .5, py)
        ..close();
      c.drawPath(path, d.fill(color));
    }
    if (mark == _Mark.curls) {
      for (var i = 0; i < 85; i++) {
        final px = x + (rng.nextDouble() * 2 - 1) * rx;
        final py = y + (rng.nextDouble() * 2 - 1) * ry;
        final r = 1.2 + rng.nextDouble() * 2.3;
        c.drawArc(
          Rect.fromCircle(center: Offset(px, py), radius: r),
          rng.nextDouble() * 3,
          4.8,
          false,
          d.stroke(_alpha(i.isEven ? dark : _white, .29), .8),
        );
      }
    }
    c.restore();
    c.drawArc(
      rect.deflate(.8),
      math.pi * .92,
      math.pi * .7,
      false,
      d.stroke(_alpha(_white, .18 + light.sun * .28), 1.15 + f),
    );
  }

  void _tail() {
    c.save();
    c.translate(bodyX - bodyW * .72, bodyY + bodyH * .23);
    c.rotate(tailMotion + hungry * -.18);
    final tail = Path()..moveTo(0, 0);
    double thickness = 12;
    var color = base;
    final double raised = 1 - math.max(hungry, low);
    switch (breed.tail) {
      case _Tail.feather:
        tail.cubicTo(-24, 4, -35, 28, -62, 16 + (1 - raised) * 8);
        thickness = 13;
        break;
      case _Tail.curl:
        tail.cubicTo(-31, -14, -28, -48 * raised, -5, -45 * raised);
        tail.cubicTo(18, -44 * raised, 8, -24 * raised, -5, -31 * raised);
        thickness = 19;
        break;
      case _Tail.plume:
        tail.cubicTo(-36, -13, -34, -54 * raised, -8, -52 * raised);
        tail.quadraticBezierTo(13, -51 * raised, 16, -39 * raised);
        thickness = 17;
        break;
      case _Tail.stub:
        tail.quadraticBezierTo(-12, -3, -15, -10 * raised);
        thickness = 10;
        break;
      case _Tail.longHair:
        tail.cubicTo(-39, -10, -25, -50 * raised, 5, -36 * raised);
        thickness = 16;
        break;
      case _Tail.pom:
        tail.quadraticBezierTo(-19, -17, -23, -38 * raised);
        thickness = 5;
        break;
      case _Tail.bush:
        tail.cubicTo(-30, 11, -62, 26, -60, -10 * raised);
        tail.quadraticBezierTo(-57, -24 * raised, -45, -22 * raised);
        thickness = 18;
        break;
      case _Tail.thick:
        tail.cubicTo(-29, 17, -62, 19, -58, -9 * raised);
        thickness = 12;
        break;
      case _Tail.thin:
        tail.cubicTo(-33, 24, -69, 16, -61, -19 * raised);
        tail.quadraticBezierTo(-58, -32 * raised, -48, -25 * raised);
        thickness = 7;
        if (mark == _Mark.siamese) color = dark;
        break;
    }
    c.drawPath(tail, d.stroke(_blend(color, furShadow, .45), thickness + 2));
    c.drawPath(tail, d.stroke(color, thickness));
    c.save();
    c.translate(-1.8, -2.2);
    c.drawPath(tail, d.stroke(_alpha(pale, .53), thickness * .44));
    c.restore();

    final metric = tail.computeMetrics().first;
    final rng = math.Random(118);
    for (double i = 1; i < metric.length; i += 2.7) {
      final t = metric.getTangentForOffset(i);
      if (t == null) continue;
      final normal = Offset(-t.vector.dy, t.vector.dx);
      if (mark == _Mark.tabby || mark == _Mark.rosette) {
        if ((i / 6).floor().isEven) {
          c.drawLine(
            t.position - normal * thickness * .42,
            t.position + normal * thickness * .42,
            d.stroke(_alpha(dark, .8), 2.1),
          );
        }
      } else if (fluff > .37) {
        final side = rng.nextBool() ? 1.0 : -1.0;
        final point = t.position + normal * side * thickness * .36;
        c.drawLine(
          point,
          point + t.vector * 4 + normal * side * (1.5 + fluff * 2),
          d.stroke(_alpha(side > 0 ? pale : dark, .4), .85),
        );
      }
    }
    if (breed.tail == _Tail.pom) {
      final end = metric.getTangentForOffset(metric.length - .01)!.position;
      _coatOval(end.dx, end.dy, 10, 10, base, 114, hairs: 30);
    }
    c.restore();
  }

  void _farLegs() {
    final y = bodyY + bodyH * .47;
    for (var i = 0; i < 2; i++) {
      final sign = i == 0 ? -1.0 : 1.0;
      final x = bodyX + sign * bodyW * .64;
      final lift = math.max(0.0, sign * step) * 6;
      final px = x - sign * step * 7 - 3;
      final py = -7 - lift;
      final r = breed.legLength < .65 ? 9.0 : 10.5;
      final path = Path()
        ..moveTo(x, y - 14)
        ..quadraticBezierTo(x - 5, y + 4, px, py);
      c.drawPath(path, d.stroke(_blend(base, dark, .63), r * 1.55));
      _paw(px, py, r, _blend(base, dark, .35), far: true);
    }
  }

  void _body() {
    c.save();
    c.translate(bodyX, bodyY);
    c.scale(1 + breath * .012, 1 + breath * .02);
    _coatOval(0, 0, bodyW, bodyH, base, 17, hairs: 145);
    c.save();
    c.clipPath(
      Path()
        ..addOval(Rect.fromCenter(
          center: Offset.zero,
          width: bodyW * 2,
          height: bodyH * 2,
        )),
    );
    d.orb(-bodyW * .35, -bodyH * .45, bodyW * .85, bodyH * .85, [
      _alpha(dark, .07),
      _alpha(dark, .25),
    ]);
    _bodyMarkings(bodyW, bodyH);
    c.restore();
    _chest(bodyW * .32, -bodyH * .05, bodyW * .63, bodyH * .89);
    d.shadow(9, -bodyH * .52, 24, 8, opacity: .12, blur: 5);
    c.restore();
  }

  void _bodyMarkings(double w, double h) {
    if (mark == _Mark.husky) {
      d.oval(-w * .27, -h * .46, w * .97, h * .66, _alpha(dark, .58));
    } else if (mark == _Mark.flowing || mark == _Mark.ragdoll) {
      d.oval(-w * .52, -h * .35, w * .45, h * .58, _alpha(dark, .59));
    } else if (mark == _Mark.tabby) {
      for (var i = 0; i < 8; i++) {
        final x = -w + i * w * .27;
        d.curve(x, -h, x - 9, -h * .4, x + 1, h * .16,
            _alpha(dark, .75), 3.1);
        d.curve(x + 4, -h, x - 4, -h * .4, x + 5, h * .07,
            _alpha(dark, .38), 1);
      }
    } else if (mark == _Mark.rosette) {
      final rng = math.Random(67);
      for (var i = 0; i < 37; i++) {
        final x = (rng.nextDouble() * 2 - 1) * w;
        final y = (rng.nextDouble() * 2 - 1) * h;
        _spot(x, y, 2 + rng.nextDouble() * 2.5);
      }
    }
  }

  void _spot(double x, double y, double r) {
    final rect = Rect.fromCenter(
      center: Offset(x, y),
      width: r * 2.2,
      height: r * 1.65,
    );
    c.drawOval(rect, d.fill(_alpha(dark, .28)));
    c.drawArc(rect, .3, 4.75, false, d.stroke(_alpha(dark, .86), 1.6));
    d.oval(x + r * .5, y - r * .5, .9, .8, dark);
  }

  void _chest(double x, double y, double rx, double ry) {
    _coatOval(x, y, rx, ry, _blend(base, pale, .8), 47,
        volume: math.max(.32, fluff), hairs: 95);
    final rng = math.Random(48);
    for (var i = 0; i < 25; i++) {
      final dx = (rng.nextDouble() - .5) * rx * 1.5;
      final dy = rng.nextDouble() * ry * 1.25 - ry * .72;
      d.curve(
        x + dx,
        y + dy,
        x + dx * 1.16,
        y + dy + 5,
        x + dx * .86,
        y + dy + 5 + fluff * 8,
        _alpha(i.isEven ? _white : dark, i.isEven ? .3 : .12),
        .7,
      );
    }
  }

  void _frontLegs() {
    for (final sign in [-1.0, 1.0]) {
      final left = sign < 0;
      final scratch = groom *
          ((life?.groomingVariant ?? false) ? (left ? 1.0 : 0.0) : (left ? 0.0 : 1.0));
      final swing = math.sin(time * (cat ? 8 : 17));
      final startX = bodyX + 11 + sign * 13.5;
      final startY = bodyY - 1;
      final pawX = startX +
          step * sign * 8 +
          shift * sign * 1.3 +
          lie * (11 + sign * 4) +
          stretch * 17 +
          scratch * (cat ? -sign * 5 : sign * 11);
      final pawY = -5.5 -
          math.max(0.0, -step * sign) * 7 -
          scratch * (cat ? 57 + swing * 8 : 52 + swing * 5);
      final radius = (mark == _Mark.mane ? 12.0 : 9.7) *
          (mark == _Mark.siamese ? .78 : 1);
      final path = Path()
        ..moveTo(startX, startY)
        ..quadraticBezierTo(
          startX + sign * 3 + scratch * sign * 12,
          (startY + pawY) / 2,
          pawX,
          pawY,
        );
      final legColor = mark == _Mark.siamese
          ? _blend(base, dark, .68)
          : _blend(base, pale, .26);
      c.drawPath(path, d.stroke(_alpha(furShadow, .43), radius * 1.93));
      c.drawPath(path, d.stroke(legColor, radius * 1.75));
      c.save();
      c.translate(-2.5, -.8);
      c.drawPath(path, d.stroke(_alpha(pale, .37), radius * .68));
      c.restore();

      if (mark == _Mark.tabby || mark == _Mark.rosette) {
        for (var j = 1; j < 5; j++) {
          final t = j / 5;
          final x = _mix(startX, pawX, t);
          final y = _mix(startY, pawY, t);
          if (mark == _Mark.tabby) {
            d.curve(x - radius * .7, y, x, y + 3, x + radius * .7, y - 2,
                _alpha(dark, .8), 2.2);
          } else {
            _spot(x + (j.isEven ? 3 : -3), y, 2.2);
          }
        }
      }
      if (mark == _Mark.curls) {
        _coatOval(pawX, pawY - 8, radius, 11, base, left ? 51 : 57, hairs: 25);
      }
      final pawColor = mark == _Mark.siamese
          ? dark
          : mark == _Mark.blaze || mark == _Mark.husky
              ? pale
              : _blend(legColor, pale, .34);
      _paw(pawX, pawY, radius, pawColor);
    }
  }

  void _paw(double x, double y, double radius, Color color, {bool far = false}) {
    d.orb(x, y, radius * 1.15, radius * .68, [
      _blend(color, pale, .45),
      color,
      _blend(color, dark, .42),
    ]);
    if (!far) {
      for (final side in [-1.0, 1.0]) {
        d.curve(x + side * radius * .27, y + radius * .49,
            x + side * radius * .35, y + 1,
            x + side * radius * .25, y - 1,
            _alpha(furShadow, .38), .85);
      }
    }
  }

  void _head(double x, double y) {
    c.save();
    c.translate(x, y);
    c.rotate(headTilt);
    c.scale(breed.headSize);
    final earFront = breed.ear == _Ear.floppy ||
        breed.ear == _Ear.flowing ||
        breed.ear == _Ear.curly ||
        breed.ear == _Ear.folded;
    if (!earFront) {
      _ear(-1);
      _ear(1);
    }

    if (fluff > .78) {
      final mane = mark == _Mark.mane ? 49.0 : 45.0;
      _coatOval(0, 5, mane, mane * .98, _blend(base, pale, .22), 89,
          volume: fluff, hairs: 144);
      for (var i = 0; i < 42; i++) {
        final a = i * math.pi * 2 / 42;
        final px = math.cos(a) * mane * .83;
        final py = 5 + math.sin(a) * mane * .83;
        d.curve(
          px, py,
          px * 1.16, py * 1.16 + 2,
          px * 1.22, py * 1.21 + 3,
          _alpha(i.isEven ? pale : dark, .23),
          1.1,
        );
      }
    }

    final rx = cat
        ? (mark == _Mark.siamese ? 34.0 : 39.0)
        : (mark == _Mark.curls ? 34.0 : 37.5);
    final ry = cat ? 34.5 : 36.0;
    _coatOval(0, 0, rx, ry, base, 31, hairs: 155);
    _faceMarkings(rx, ry);
    if (earFront) {
      _ear(-1);
      _ear(1);
    }

    if (mark == _Mark.flowing) {
      _topknot();
    }
    final cheeks = mark == _Mark.blue || mark == _Mark.fold ||
        mark == _Mark.mane || mark == _Mark.persian;
    for (final sign in [-1.0, 1.0]) {
      final tone = _blend(
        base,
        pale,
        mark == _Mark.siamese ? .03 : .42,
      );
      if (cheeks || fluff > .6) {
        _coatOval(sign * 22, 13, cheeks ? 17 : 14, 16, tone,
            sign < 0 ? 36 : 39, volume: fluff * .65, hairs: 26);
      }
    }

    final faceShift = gazeX * 2.1;
    c.translate(faceShift, 0);
    _eye(-1);
    _eye(1);
    _muzzle();
    if (cat) _whiskers();
    if (longCoat) _faceStrands();
    c.restore();
  }

  void _ear(double side) {
    final a = life;
    final twitch = a?.earSide == side ? (a?.earTwitch ?? 0) : 0.0;
    final s = breed.earSize;
    c.save();
    c.translate(side * 24, -20);
    c.scale(side, 1);
    c.rotate(twitch + moodDroop * .23 - happy * .035);
    final pointColor = mark == _Mark.siamese ||
            mark == _Mark.ragdoll ||
            mark == _Mark.husky ||
            mark == _Mark.flowing
        ? dark
        : _blend(base, dark, .27);
    switch (breed.ear) {
      case _Ear.floppy:
      case _Ear.curly:
      case _Ear.flowing:
        final flowing = breed.ear == _Ear.flowing;
        final length = (flowing ? 55.0 : 46.0) * s;
        final shape = Path()
          ..moveTo(-7, -5)
          ..cubicTo(6, -14, 22, -3, 23, 10)
          ..cubicTo(28, 23, 24, length, 13, length)
          ..cubicTo(1, length + 1, 1, 25, -3, 16)
          ..quadraticBezierTo(-11, 4, -7, -5);
        c.drawPath(
          shape,
          d.gradient(Rect.fromLTWH(-8, -7, 32, length + 8), [
            _blend(base, dark, .36),
            _blend(base, dark, .81),
            _blend(dark, furShadow, .33),
          ], horizontal: true),
        );
        c.save();
        c.clipPath(shape);
        for (var i = 0; i < 18; i++) {
          final x = -4 + i * 1.65;
          d.curve(x, -5, x + 7, length * .45, x + 2, length,
              _alpha(i.isEven ? pale : furShadow, .25), .9);
        }
        c.restore();
        if (breed.ear == _Ear.curly) {
          _coatOval(13, 20, 13, 27, _blend(base, dark, .32), 64, hairs: 38);
        }
        break;
      case _Ear.folded:
        final folded = Path()
          ..moveTo(-13, 0)
          ..quadraticBezierTo(0, -15, 14, -3)
          ..quadraticBezierTo(21, 7, 8, 15)
          ..quadraticBezierTo(-3, 10, -13, 0);
        c.drawPath(
          folded,
          d.gradient(const Rect.fromLTWH(-13, -9, 32, 25), [
            _blend(base, pale, .28), base, dark,
          ]),
        );
        d.curve(-8, 1, 6, -3, 13, 7, _alpha(dark, .75), 1.5);
        d.curve(-6, 3, 6, 1, 10, 8, _alpha(pale, .55), .9);
        break;
      case _Ear.round:
        c.scale(s);
        _coatOval(4, -9, 13, 15, pointColor, 83, volume: fluff, hairs: 32);
        d.orb(4, -9, 7, 9, [
          _blend(base, const Color(0xFFE6B1A5), .54),
          _blend(dark, const Color(0xFF966A5D), .48),
        ]);
        break;
      case _Ear.point:
      case _Ear.giant:
      case _Ear.tufted:
        final giant = breed.ear == _Ear.giant;
        final width = giant ? 18.0 : 14.0;
        final height = (giant ? 31.0 : 27.0) * s;
        final tipX = giant ? 15.0 : 8.0;
        final shape = Path()
          ..moveTo(-width, 7)
          ..quadraticBezierTo(-9, -height * .64, tipX - 3, -height)
          ..quadraticBezierTo(tipX + 2, -height - 4, tipX + 5, -height + 3)
          ..quadraticBezierTo(width + 7, -height * .32, width, 12)
          ..close();
        c.drawPath(
          shape,
          d.gradient(Rect.fromLTWH(-width, -height, width * 2, height + 12), [
            _blend(pointColor, dark, .43),
            pointColor,
            _blend(pointColor, base, .65),
          ]),
        );
        final inner = Path()
          ..moveTo(-6, 0)
          ..quadraticBezierTo(0, -height * .55, tipX + 1, -height + 6)
          ..quadraticBezierTo(width, -height * .4, width - 3, 5)
          ..close();
        final innerColor = mark == _Mark.siamese
            ? const Color(0xFF956F62)
            : const Color(0xFFE4AFA4);
        c.drawPath(
          inner,
          d.gradient(Rect.fromLTWH(-8, -height, 28, height), [
            _blend(innerColor, dark, .22),
            _blend(innerColor, pale, .47),
          ]),
        );
        for (var i = 0; i < 8; i++) {
          d.line(-5 + i * 2.5, 5, 1 + i * 1.5, -4 - (i % 3) * 2.0,
              _alpha(pale, .56), .7);
        }
        if (breed.ear == _Ear.tufted) {
          for (var i = 0; i < 6; i++) {
            d.line(tipX + i * .7, -height + 4,
                tipX + 4 + i * 1.2, -height - 7 + i * .8,
                _alpha(dark, .88), .9);
          }
        }
        break;
    }
    c.restore();
  }

  void _faceMarkings(double rx, double ry) {
    c.save();
    c.clipPath(Path()..addOval(Rect.fromCenter(
      center: Offset.zero,
      width: rx * 2,
      height: ry * 2,
    )));
    switch (mark) {
      case _Mark.husky:
        d.oval(0, 8, 38, 29, pale);
        for (final side in [-1.0, 1.0]) {
          c.save();
          c.scale(side, 1);
          final mask = Path()
            ..moveTo(0, -37)
            ..quadraticBezierTo(28, -38, 39, -13)
            ..quadraticBezierTo(29, -18, 24, -6)
            ..quadraticBezierTo(19, 9, 9, 5)
            ..quadraticBezierTo(13, -10, 1, -18)
            ..close();
          c.drawPath(mask, d.fill(_blend(base, dark, .62)));
          d.curve(4, -10, 14, -17, 23, -8, pale, 4);
          c.restore();
        }
        break;
      case _Mark.blaze:
        final stripe = Path()
          ..moveTo(-4, -37)
          ..quadraticBezierTo(-1, -17, -8, 6)
          ..lineTo(-24, 23)
          ..lineTo(24, 23)
          ..lineTo(8, 6)
          ..quadraticBezierTo(0, -13, 5, -37)
          ..close();
        c.drawPath(stripe, d.fill(pale));
        break;
      case _Mark.ragdoll:
      case _Mark.flowing:
        for (final sign in [-1.0, 1.0]) {
          d.orb(sign * 26, -11, 19, 26, [
            _blend(base, dark, .66),
            _blend(base, dark, .9),
          ]);
        }
        final blaze = Path()
          ..moveTo(0, -29)
          ..quadraticBezierTo(-4, -10, -19, 19)
          ..lineTo(19, 19)
          ..quadraticBezierTo(4, -10, 0, -29)
          ..close();
        c.drawPath(blaze, d.fill(_alpha(pale, .88)));
        break;
      case _Mark.siamese:
        d.orb(0, 4, 31, 29, [
          _blend(base, dark, .65), dark, _blend(base, dark, .31),
        ]);
        break;
      case _Mark.tabby:
      case _Mark.rosette:
      case _Mark.goldenCat:
        for (final side in [-1.0, 1.0]) {
          for (var i = 0; i < 4; i++) {
            final x = side * (4 + i * 5.8);
            d.curve(x, -36, x + side * 3, -24, x * .65, -12.0 + i,
                _alpha(dark, mark == _Mark.goldenCat ? .36 : .78),
                mark == _Mark.rosette ? 1.7 : 2.4);
          }
          for (var i = 0; i < 3; i++) {
            d.curve(side * 33, -1 + i * 5.0, side * 27, i * 5.0,
                side * 22, 3 + i * 4.0, _alpha(dark, .64), 1.8);
          }
        }
        break;
      case _Mark.golden:
      case _Mark.mane:
      case _Mark.snow:
      case _Mark.fox:
      case _Mark.curls:
      case _Mark.persian:
      case _Mark.fold:
      case _Mark.blue:
        d.oval(-9, -16, 21, 15, _alpha(pale, .12));
        break;
    }
    c.restore();
  }

  void _topknot() {
    for (var i = 0; i < 12; i++) {
      final x = (i - 6) * 1.5;
      d.curve(x, -29, x * 1.7, -53, x * 2.1, -40,
          _blend(pale, dark, i.isEven ? .24 : .51), 2.1);
    }
    d.oval(0, -34, 7, 3.2, const Color(0xFFAC7B57));
  }

  void _eye(double side) {
    final x = side * (cat ? 15.5 : 15.0);
    final y = cat ? -2.0 : -3.0;
    final big = mark == _Mark.goldenCat
        ? 1.24
        : mark == _Mark.flowing || mark == _Mark.fold || mark == _Mark.persian
            ? 1.12
            : 1.0;
    final almond = mark == _Mark.siamese || mark == _Mark.snow;
    final rx = (cat ? 7.2 : 6.25) * big;
    final ry = (almond ? 5.15 : cat ? 7.5 : 6.45) * big;
    final iris = _lit(breed.eye);
    final pupil = const Color(0xFF151313);
    c.save();
    c.translate(x, y);
    c.rotate(side * (almond ? -.15 : -.035));
    d.oval(0, .7, rx + 1.7, ry + 1.5, _alpha(furShadow, .25));
    final opening = math.max(.05, eyeOpen);
    if (opening > .09) {
      c.save();
      c.scale(1, opening);
      d.oval(0, 0, rx + .8, ry + .8, const Color(0xFF352922));
      d.orb(0, .25, rx, ry, [
        _blend(iris, _white, .29), iris, _blend(iris, _black, .55),
      ]);
      final pupilX = gazeX * 1.65;
      final pupilY = gazeY * 1.3;
      final pupilScale = .56 + hungry * .15 + (1 - light.sun) * .07;
      d.oval(
        pupilX,
        pupilY,
        rx * pupilScale * (cat ? .82 : 1),
        ry * (cat ? .81 : .73),
        pupil,
      );
      d.curve(-rx * .66, ry * .48, 0, ry, rx * .67, ry * .43,
          _alpha(_white, .28), .7);
      d.oval(-rx * .32 + pupilX * .4, -ry * .4, rx * .245, ry * .235,
          _alpha(_white, .93 - low * .42));
      d.oval(rx * .32, ry * .17, rx * .105, ry * .1, _alpha(_white, .7));
      c.restore();
    }
    final upper = -ry * opening * 1.35;
    d.curve(-rx, 0, 0, upper, rx, -.3,
        const Color(0xFF362821), 1.35);
    if (eyeOpen < .4) {
      d.curve(-rx, 0, 0, 2.7, rx, -.3,
          _alpha(const Color(0xFF362821), 1 - eyeOpen), 1.35);
    }
    final browY = -ry - 4 - hungry * 2;
    final frown = mark == _Mark.mane ? 2.8 : -1.0;
    d.curve(
      -rx,
      browY + side * frown,
      0,
      browY - 2,
      rx,
      browY - side * frown,
      _alpha(furShadow, mark == _Mark.mane ? .68 : .37),
      mark == _Mark.mane ? 2.45 : 1.5,
    );
    c.restore();
  }

  void _muzzle() {
    final m = breed.muzzle;
    final cy = (cat ? 9.0 : 10.5) + m * (cat ? 3 : 6);
    final muzzleW = mark == _Mark.tabby ? 12.5 : (cat ? 9.5 : 11.2);
    final color = mark == _Mark.siamese
        ? _blend(dark, base, .21)
        : _blend(base, pale, mark == _Mark.golden ? .64 : .82);
    final smile = mark == _Mark.snow ? 3.5 : happy * 2.2;
    final open = mouth * (cat ? 10 : 13);
    final lipY = cy + 5;
    final lip = const Color(0xFF392822);
    if (open > .8) {
      final mouthPath = Path()
        ..moveTo(-10, lipY - smile)
        ..quadraticBezierTo(0, lipY + 3, 10, lipY - smile)
        ..quadraticBezierTo(8, lipY + open + 5, 0, lipY + open + 5)
        ..quadraticBezierTo(-8, lipY + open + 5, -10, lipY - smile);
      c.drawPath(mouthPath, d.fill(const Color(0xFF432329)));
      if (!cat || yawn > .2) {
        final tongue = Rect.fromLTWH(-5.8, lipY + 2, 11.6, open + 3);
        d.panel(tongue, 5.8, const [
          Color(0xFFB85865), Color(0xFFE88D92),
        ]);
        d.line(0, lipY + 3, 0, lipY + open * .74,
            const Color(0xAA9A414C), .8);
      }
    }
    for (final side in [-1.0, 1.0]) {
      final px = side * (cat ? 6.3 : 7.7);
      d.orb(px, cy, muzzleW, (cat ? 7.5 : 9.1) + m * 1.5, [
        _blend(color, _white, .28),
        color,
        _blend(color, dark, .26),
      ]);
      for (var i = 0; i < 5; i++) {
        d.oval(
          px + side * (i % 3) * 2.2,
          cy + (i ~/ 3) * 2.7,
          .48,
          .48,
          _alpha(dark, .48),
        );
      }
      d.curve(0, cy + 3, side * 5, lipY + 3,
          side * (cat ? 9 : 12), lipY - smile, lip, 1.15);
    }
    final wiggle = sniff * math.sin(time * 31) * 1.1;
    final noseY = cy - (cat ? 4.7 : 5.8) + wiggle;
    final noseW = cat ? 4.8 : 7.8;
    final noseColor = cat
        ? (mark == _Mark.siamese
            ? const Color(0xFF553B34)
            : const Color(0xFFB87776))
        : const Color(0xFF302522);
    final nose = Path()
      ..moveTo(-noseW, noseY - 1)
      ..quadraticBezierTo(-noseW, noseY - 5, 0, noseY - 4.7)
      ..quadraticBezierTo(noseW, noseY - 5, noseW, noseY - 1)
      ..quadraticBezierTo(noseW * .8, noseY + 3, 0, noseY + 5)
      ..quadraticBezierTo(-noseW * .8, noseY + 3, -noseW, noseY - 1);
    c.drawPath(
      nose,
      d.gradient(
        Rect.fromLTWH(-noseW, noseY - 5, noseW * 2, 10),
        [_blend(noseColor, _white, .19), noseColor, _blend(noseColor, _black, .4)],
      ),
    );
    if (!cat) {
      for (final side in [-1.0, 1.0]) {
        d.oval(side * 4, noseY + .1, 1.65, 1.15, const Color(0xFF160F0E));
      }
    }
    d.oval(-noseW * .29, noseY - 2.6, noseW * .28, .8,
        _alpha(_white, .54));
    d.line(0, noseY + 4, 0, cy + 3, _alpha(lip, .68), .85);

    final lick = math.max(
      groom * _wave(time * 2.8),
      hungry * math.pow(_wave(time / 6.3), 15).toDouble(),
    );
    if (lick > .2) {
      d.curve(1, lipY, 8, cy + 8 - lick * 8, 6, cy - lick * 5,
          const Color(0xFFDD838A), 3.5 * lick);
    }
  }

  void _whiskers() {
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 5; i++) {
        final y = 10 + i * 2.3;
        d.curve(
          side * 10, y,
          side * 29, y - 4,
          side * (42 + (i % 3) * 3), y + (i - 2) * 4.1,
          _alpha(const Color(0xFF665D55), .36),
          .82,
        );
        d.curve(
          side * 10, y - .5,
          side * 29, y - 4.5,
          side * (42 + (i % 3) * 3), y - .5 + (i - 2) * 4.1,
          _alpha(_white, .8),
          .62,
        );
      }
    }
  }

  void _faceStrands() {
    final rng = math.Random(508);
    for (final side in [-1.0, 1.0]) {
      for (var i = 0; i < 21; i++) {
        final x = side * (24 + rng.nextDouble() * 13);
        final y = -16 + rng.nextDouble() * 21;
        final length = 13 + rng.nextDouble() * (mark == _Mark.flowing ? 34 : 23);
        d.curve(x, y, x + side * 8, y + length * .65,
            x + side * 2, y + length,
            _alpha(i.isEven ? pale : dark, .37), .72);
      }
    }
  }

  void _clothes() {
    // PART 3: use the same body/head anchors and ordered slots for outfits.
    if (wornBySlot.isEmpty) return;
    for (final slot in const ['body', 'neck', 'head', 'eyes', 'paws']) {
      final item = wornBySlot[slot];
      if (item == null || item.isEmpty) continue;
      // No wardrobe assets are owned or equipped in Part 1.
    }
  }

  void _particles() {
    final a = life;
    if (a == null) return;
    for (final p in a.particles) {
      if (!p.active || time < p.start) continue;
      final t = _unit((time - p.start) / p.duration);
      final opacity = math.sin(t * math.pi);
      final x = p.x + p.drift * t + math.sin(p.phase + t * 5) * 3;
      final y = p.y - 36 * t + lie * 30;
      c.save();
      c.translate(x, y);
      c.scale(p.size * (.65 + .4 * opacity));
      switch (p.kind) {
        case _ParticleKind.heart:
          final heart = Path()
            ..moveTo(0, .87)
            ..cubicTo(-.38, .52, -1.1, -.02, -.82, -.55)
            ..cubicTo(-.59, -.98, -.12, -.76, 0, -.48)
            ..cubicTo(.12, -.76, .59, -.98, .82, -.55)
            ..cubicTo(1.1, -.02, .38, .52, 0, .87);
          c.drawPath(heart, d.fill(_alpha(Ui.primary, opacity)));
          break;
        case _ParticleKind.sparkle:
          c.rotate(p.phase + t * 2);
          final spark = Path()
            ..moveTo(0, -1)
            ..quadraticBezierTo(.08, -.1, .82, 0)
            ..quadraticBezierTo(.08, .12, 0, 1)
            ..quadraticBezierTo(-.08, .12, -.82, 0)
            ..quadraticBezierTo(-.08, -.1, 0, -1);
          c.drawPath(spark, d.fill(_alpha(const Color(0xFFFFE294), opacity)));
          c.drawPath(spark, d.stroke(_alpha(_white, opacity), .09));
          break;
        case _ParticleKind.sleep:
          // A drawn sleep glyph, not a caption or clock.
          final glyph = Path()
            ..moveTo(-.54, -.48)
            ..lineTo(.48, -.48)
            ..lineTo(-.5, .49)
            ..lineTo(.55, .49);
          c.rotate(-.18);
          c.drawPath(glyph, d.stroke(_alpha(_white, opacity), .18));
          break;
      }
      c.restore();
    }
  }
}

// ============================================================================
// Small shared widgets
// ============================================================================

class _Frost extends StatelessWidget {
  final Widget child;
  final double radius;
  final Color fill;
  final bool selected;
  final bool topOnly;
  final double selectedWidth;

  const _Frost({
    required this.child,
    this.radius = 20,
    this.fill = const Color(0x94FFFFFF),
    this.selected = false,
    this.topOnly = false,
    this.selectedWidth = 1.5,
  });

  @override
  Widget build(BuildContext context) {
    final shape = topOnly
        ? BorderRadius.vertical(top: Radius.circular(radius))
        : BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: shape,
        boxShadow: const [_shadow],
      ),
      child: ClipRRect(
        borderRadius: shape,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: DecoratedBox(
            decoration: BoxDecoration(color: fill, borderRadius: shape),
            child: DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: shape,
                border: Border.all(
                  color: selected ? _alpha(Ui.primary, .85) : _alpha(_white, .65),
                  width: selected ? selectedWidth : 1,
                ),
              ),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

class _Press extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback? onTap;
  final bool selected;
  final bool feedback;

  const _Press({
    required this.label,
    required this.child,
    required this.onTap,
    this.selected = false,
    this.feedback = true,
  });

  @override
  Widget build(BuildContext context) {
    void invoke() {
      if (onTap == null) return;
      if (feedback) _haptic();
      onTap!();
    }

    return Semantics(
      label: label,
      button: true,
      selected: selected,
      enabled: onTap != null,
      onTap: onTap == null ? null : invoke,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null ? null : invoke,
        child: child,
      ),
    );
  }
}

class _Primary extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _Primary({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final content = SizedBox(
      height: 52,
      width: double.infinity,
      child: Center(
        child: _text(
          label,
          size: 15,
          weight: _bold,
          color: enabled ? _white : Ui.muted,
        ),
      ),
    );
    return _Press(
      label: label,
      onTap: onTap,
      child: enabled
          ? DecoratedBox(
              decoration: BoxDecoration(
                color: Ui.primary,
                borderRadius: BorderRadius.circular(26),
                boxShadow: const [_shadow],
              ),
              child: content,
            )
          : _Frost(
              radius: 26,
              fill: const Color(0x92E9E7E5),
              child: content,
            ),
    );
  }
}

class _Secondary extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _Secondary({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => _Press(
        label: label,
        onTap: onTap,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: Center(
            child: _text(label, size: 14, weight: _semi),
          ),
        ),
      );
}

class _GoldLock extends StatelessWidget {
  final double size;

  const _GoldLock({this.size = 44});

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: _gold,
          border: Border.all(color: _alpha(_white, .65)),
          boxShadow: const [_shadow],
        ),
        child: Icon(Icons.lock_outline_rounded, color: _white, size: size * .54),
      );
}

class _Portrait extends StatelessWidget {
  final PetBreed breed;

  const _Portrait(this.breed);

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: DecoratedBox(
          decoration: const BoxDecoration(gradient: _studio),
          child: SizedBox.expand(
            child: CustomPaint(
              isComplex: true,
              painter: _AnimalPainter(breed: breed, portrait: true),
            ),
          ),
        ),
      );
}

class _CatIcon extends CustomPainter {
  final Color color;

  const _CatIcon(this.color);

  @override
  bool shouldRepaint(covariant _CatIcon oldDelegate) =>
      oldDelegate.color != color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 18, size.height / 18);
    final d = _Draw(canvas);
    final path = Path()
      ..moveTo(2, 8)
      ..lineTo(2, 2.3)
      ..lineTo(6.4, 5.1)
      ..quadraticBezierTo(9, 4.1, 11.6, 5.1)
      ..lineTo(16, 2.3)
      ..lineTo(16, 8)
      ..quadraticBezierTo(18, 15.5, 9, 16)
      ..quadraticBezierTo(0, 15.5, 2, 8);
    canvas.drawPath(path, d.stroke(color, 1.5));
    d.oval(6.3, 9.4, .8, 1, color);
    d.oval(11.7, 9.4, .8, 1, color);
    d.curve(7.6, 12, 9, 13.4, 10.4, 12, color, 1);
    canvas.restore();
  }
}

// ============================================================================
// Status bars. One shared page clock, no independent timers or tickers.
// ============================================================================

class _BarRow extends StatefulWidget {
  final double value;
  final Color color;
  final IconData icon;
  final AnimationController clock;

  const _BarRow({
    required this.value,
    required this.color,
    required this.icon,
    required this.clock,
  });

  @override
  State<_BarRow> createState() => _BarRowState();
}

class _BarRowState extends State<_BarRow> {
  late double _from;
  late double _target;
  late double _shown;
  double _start = 0;
  double _pulse = 1;
  bool _animating = false;

  double get _seconds =>
      (widget.clock.lastElapsedDuration?.inMicroseconds ?? 0) / 1000000;

  @override
  void initState() {
    super.initState();
    _from = _target = _shown = widget.value.clamp(0.0, 100.0).toDouble();
    widget.clock.addListener(_tick);
  }

  @override
  void didUpdateWidget(covariant _BarRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clock != widget.clock) {
      oldWidget.clock.removeListener(_tick);
      widget.clock.addListener(_tick);
      _start = _seconds;
    }
    final next = widget.value.clamp(0.0, 100.0).toDouble();
    if (next != _target) {
      _from = _shown;
      _target = next;
      _start = _seconds;
      _animating = true;
    }
  }

  void _tick() {
    if (!_animating && _shown >= 25 && _pulse == 1) return;
    final now = _seconds;
    if (now < _start) _start = now;
    var value = _shown;
    if (_animating) {
      final t = _unit((now - _start) / .6);
      value = _mix(_from, _target, Curves.easeOut.transform(t));
      if (t >= 1) {
        _animating = false;
        value = _target;
      }
    }
    final pulse = value < 25 ? .75 + .25 * _wave(now / .9) : 1.0;
    if (mounted && (value != _shown || pulse != _pulse)) {
      setState(() {
        _shown = value;
        _pulse = pulse;
      });
    }
  }

  @override
  void dispose() {
    widget.clock.removeListener(_tick);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = _shown < 25
        ? const Color(0xFFE5484D)
        : _shown <= 45
            ? const Color(0xFFE8A13A)
            : widget.color;
    return SizedBox(
      height: 18,
      child: Row(
        children: [
          SizedBox(
            width: 22,
            height: 18,
            child: OverflowBox(
              minWidth: 22,
              maxWidth: 22,
              minHeight: 22,
              maxHeight: 22,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: _alpha(widget.color, .16),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Icon(widget.icon, size: 16, color: widget.color),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: RepaintBoundary(
              child: SizedBox(
                height: 7,
                child: CustomPaint(
                  painter: _BarPainter(
                    _shown / 100,
                    _alpha(tint, _pulse),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          SizedBox(
            width: 34,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _text(
                '${_fa(_shown.round())}٪',
                size: 11,
                weight: _semi,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BarPainter extends CustomPainter {
  final double fraction;
  final Color color;

  const _BarPainter(this.fraction, this.color);

  @override
  bool shouldRepaint(covariant _BarPainter oldDelegate) =>
      oldDelegate.fraction != fraction || oldDelegate.color != color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final track = RRect.fromRectAndRadius(rect, const Radius.circular(4));
    canvas.drawRRect(track, Paint()..color = const Color(0x8CFFFFFF));
    canvas.save();
    canvas.clipRRect(track);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = ui.Gradient.linear(
          rect.topCenter,
          rect.bottomCenter,
          const [Color(0x14000000), Color(0x00000000)],
        ),
    );
    if (fraction > 0) {
      final fill = Rect.fromLTWH(
        size.width * (1 - fraction),
        0,
        size.width * fraction,
        size.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(fill, const Radius.circular(4)),
        Paint()..color = color,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(fill.left, .5, fill.width, size.height * .35),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0x19FFFFFF),
      );
    }
    canvas.restore();
  }
}

// ============================================================================
// Bounded particle pool, animated by the shared page timeline
// ============================================================================

class _Particle {
  bool active = false;
  _ParticleKind kind = _ParticleKind.heart;
  double start = 0;
  double duration = 1;
  double x = 0;
  double y = 0;
  double drift = 0;
  double size = 8;
  double phase = 0;
}
