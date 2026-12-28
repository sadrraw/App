import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'games_question_bank.dart';

// ─────────────────────────────────────────────────────────────
// LAVIK — GAMES
// ─────────────────────────────────────────────────────────────

const _pink = Color(0xFFE65389);
const _deepPink = Color(0xFFCD386F);
const _lightPink = Color(0xFFFFE7F0);
const _softPink = Color(0xFFFFF1F6);
const _background = Color(0xFFFFF8FB);
const _border = Color(0xFFF3D7E2);
const _ink = Color(0xFF49263B);
const _muted = Color(0xFF946F82);
const _white = Color(0xFFFFFFFF);

const _font = 'Vazirmatn';

String _fa(Object? value) {
  const digits = '۰۱۲۳۴۵۶۷۸۹';

  return value.toString().replaceAllMapped(
    RegExp(r'[0-9]'),
    (match) => digits[int.parse(match.group(0)!)],
  );
}

TextStyle _style(
  double size, {
  Color color = _ink,
  FontWeight weight = FontWeight.w700,
}) {
  return TextStyle(
    fontFamily: _font,
    fontSize: size,
    color: color,
    fontWeight: weight,
    height: 1.65,
  );
}

Widget _text(
  Object? value, {
  double size = 15,
  Color color = _ink,
  FontWeight weight = FontWeight.w700,
  TextAlign align = TextAlign.center,
  int? maxLines,
}) {
  return Text(
    _fa(value),
    textAlign: align,
    maxLines: maxLines,
    overflow: maxLines == null
        ? TextOverflow.visible
        : TextOverflow.ellipsis,
    style: _style(
      size,
      color: color,
      weight: weight,
    ),
  );
}

BoxDecoration _box({
  Color color = _white,
  double radius = 24,
  bool shadow = true,
  Color border = _border,
}) {
  return BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: border),
    boxShadow: shadow
        ? const [
            BoxShadow(
              color: Color(0x0DE65389),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ]
        : null,
  );
}

Widget _gap([double height = 14]) {
  return SizedBox(height: height);
}

Widget _panel({
  required Widget child,
  Color color = _white,
  double padding = 16,
}) {
  return Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: _box(color: color),
    child: child,
  );
}

Widget _button(
  String label,
  VoidCallback? onTap, {
  IconData? icon,
  bool soft = false,
  double fontSize = 15,
}) {
  return SizedBox(
    width: double.infinity,
    child: FilledButton(
      onPressed: onTap,
      style: FilledButton.styleFrom(
        backgroundColor: soft ? _lightPink : _pink,
        foregroundColor: soft ? _deepPink : _white,
        disabledBackgroundColor: const Color(0xFFF6DFE9),
        disabledForegroundColor: const Color(0xFFBA91A3),
        minimumSize: const Size(0, 50),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 21),
            const SizedBox(width: 7),
          ],
          Flexible(
            child: Text(
              _fa(label),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: _font,
                fontWeight: FontWeight.w800,
                fontSize: fontSize,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _pair(Widget first, Widget second) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(child: first),
      const SizedBox(width: 10),
      Expanded(child: second),
    ],
  );
}

Widget _badge(
  String label, {
  IconData? icon,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 12,
      vertical: 7,
    ),
    decoration: _box(
      color: _softPink,
      radius: 30,
      shadow: false,
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: _pink, size: 17),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: _text(
            label,
            size: 13,
            color: _deepPink,
          ),
        ),
      ],
    ),
  );
}

// ─────────────────────────────────────────────────────────────
// QUESTION BANK ADAPTER
//
// Supports:
// String questions
// List/Map question entries
// Dart positional records (String, String)
// Common named object properties
//
// The question content remains in games_question_bank.dart.
// ─────────────────────────────────────────────────────────────

class _Question {
  final String text;
  final String first;
  final String second;
  final String category;

  const _Question({
    this.text = '',
    this.first = '',
    this.second = '',
    this.category = '',
  });
}

class _Bank {
  static String _clean(dynamic value) {
    return value == null ? '' : value.toString().trim();
  }

  static dynamic _read(dynamic item, String key) {
    if (item is Map) {
      return item[key];
    }

    try {
      switch (key) {
        case 'text':
          return item.text;
        case 'question':
          return item.question;
        case 'prompt':
          return item.prompt;
        case 'title':
          return item.title;
        case 'type':
          return item.type;
        case 'category':
          return item.category;
        case 'truth':
          return item.truth;
        case 'dare':
          return item.dare;
        case 'a':
          return item.a;
        case 'b':
          return item.b;
        case 'left':
          return item.left;
        case 'right':
          return item.right;
        case 'optionA':
          return item.optionA;
        case 'optionB':
          return item.optionB;
        case 'option1':
          return item.option1;
        case 'option2':
          return item.option2;
        case 'options':
          return item.options;
        case 'first':
          return item.first;
        case 'second':
          return item.second;
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  static String _field(
    dynamic item,
    List<String> keys,
  ) {
    for (final key in keys) {
      final value = _clean(_read(item, key));

      if (value.isNotEmpty) {
        return value;
      }
    }

    return '';
  }

  static String _category(String raw) {
    final value = raw.toLowerCase();

    if (value.contains('dare') ||
        value.contains('جرأت') ||
        value.contains('جرات') ||
        value.contains('جرئت')) {
      return 'dare';
    }

    if (value.contains('truth') ||
        value.contains('حقیقت')) {
      return 'truth';
    }

    return '';
  }

  static List<_Question> parse(
    dynamic bank, {
    bool choices = false,
    bool truthDare = false,
  }) {
    final result = <_Question>[];

    void add(dynamic item, [String inherited = '']) {
      if (item == null) {
        return;
      }

      if (item is String) {
        final raw = item.trim();

        if (raw.isEmpty) {
          return;
        }

        if (choices) {
          final parts = raw.split(
            RegExp(r'\s+(?:یا|or)\s+|\s*[|/]\s*'),
          );

          if (parts.length >= 2) {
            result.add(
              _Question(
                first: parts.first.trim(),
                second: parts.skip(1).join(' یا ').trim(),
              ),
            );
          }

          return;
        }

        final prefix = RegExp(
          r'^(حقیقت|جرأت|جرات|جرئت|truth|dare)\s*[:：\-]\s*',
          caseSensitive: false,
        ).firstMatch(raw);

        result.add(
          _Question(
            text: prefix == null
                ? raw
                : raw.substring(prefix.end).trim(),
            category: inherited.isNotEmpty
                ? inherited
                : _category(prefix?.group(1) ?? ''),
          ),
        );

        return;
      }

      if (item is (String, String)) {
        if (choices) {
          result.add(
            _Question(
              first: item.$1,
              second: item.$2,
            ),
          );
        } else if (truthDare) {
          final kind = _category(item.$1);

          if (kind.isNotEmpty) {
            add(item.$2, kind);
          } else {
            add(item.$1, 'truth');
            add(item.$2, 'dare');
          }
        } else {
          add(item.$1, inherited);
        }

        return;
      }

      if (item is List) {
        if (choices &&
            item.length == 2 &&
            item.every((e) => e is String)) {
          result.add(
            _Question(
              first: _clean(item[0]),
              second: _clean(item[1]),
            ),
          );

          return;
        }

        if (truthDare &&
            item.length == 2 &&
            item.every((e) => e is String)) {
          final kind = _category(_clean(item[0]));

          if (kind.isNotEmpty) {
            add(item[1], kind);
            return;
          }
        }

        for (final entry in item) {
          add(entry, inherited);
        }

        return;
      }

      if (truthDare) {
        final truth = _read(item, 'truth');
        final dare = _read(item, 'dare');

        if (truth != null || dare != null) {
          if (truth is Iterable && truth is! String) {
            for (final entry in truth) {
              add(entry, 'truth');
            }
          } else {
            add(truth, 'truth');
          }

          if (dare is Iterable && dare is! String) {
            for (final entry in dare) {
              add(entry, 'dare');
            }
          } else {
            add(dare, 'dare');
          }

          return;
        }
      }

      if (choices) {
        final first = _field(
          item,
          ['a', 'optionA', 'option1', 'first', 'left'],
        );

        final second = _field(
          item,
          ['b', 'optionB', 'option2', 'second', 'right'],
        );

        if (first.isNotEmpty && second.isNotEmpty) {
          result.add(
            _Question(
              first: first,
              second: second,
            ),
          );

          return;
        }

        final options = _read(item, 'options');

        if (options is List && options.length >= 2) {
          result.add(
            _Question(
              first: _clean(options[0]),
              second: _clean(options[1]),
            ),
          );

          return;
        }
      }

      final text = _field(
        item,
        ['text', 'question', 'prompt', 'title'],
      );

      if (text.isNotEmpty) {
        final kind = _category(
          _field(item, ['type', 'category']),
        );

        add(
          text,
          kind.isEmpty ? inherited : kind,
        );

        return;
      }

      if (item is Map) {
        for (final entry in item.entries) {
          final kind = _category(_clean(entry.key));

          if (entry.value is Iterable &&
              entry.value is! String) {
            for (final child in entry.value) {
              add(
                child,
                kind.isEmpty ? inherited : kind,
              );
            }
          }
        }
      }
    }

    if (bank is Iterable && bank is! String) {
      for (final entry in bank) {
        add(entry);
      }
    } else {
      add(bank);
    }

    return result.where((q) {
      if (choices) {
        return q.first.isNotEmpty &&
            q.second.isNotEmpty;
      }

      return q.text.isNotEmpty;
    }).toList();
  }
}

// ─────────────────────────────────────────────────────────────
// PUBLIC RANKING MODEL
// ─────────────────────────────────────────────────────────────

class LavikCoupleRank {
  final String id;
  final String name;
  final int score;

  const LavikCoupleRank({
    required this.id,
    required this.name,
    required this.score,
  });
}

// ─────────────────────────────────────────────────────────────
// GAME DEFINITIONS
// ─────────────────────────────────────────────────────────────

enum _Game {
  truth,
  know,
  choice,
  bowling,
  snakes,
  penalty,
}

class _GameInfo {
  final String title;
  final String subtitle;
  final IconData icon;

  const _GameInfo(
    this.title,
    this.subtitle,
    this.icon,
  );
}

const _games = <_Game, _GameInfo>{
  _Game.truth: _GameInfo(
    'جرئت یا حقیقت',
    'سؤال‌های جذاب و جرئت‌های بامزه',
    Icons.forum_rounded,
  ),
  _Game.know: _GameInfo(
    'چقدر می‌شناسیم؟',
    'ببین چقدر همدیگه رو می‌شناسین',
    Icons.manage_search_rounded,
  ),
  _Game.choice: _GameInfo(
    'این یا اون؟',
    'دو انتخاب، فقط یکی رو انتخاب کن!',
    Icons.style_rounded,
  ),
  _Game.bowling: _GameInfo(
    'بولینگ دونفره',
    'نشونه بگیر و همه رو بنداز!',
    Icons.sports_baseball_rounded,
  ),
  _Game.snakes: _GameInfo(
    'مار و پله',
    'یه رقابت کلاسیک و دونفره',
    Icons.casino_rounded,
  ),
  _Game.penalty: _GameInfo(
    'فوتبال پنالتی',
    'گل بزن و دروازه رو نجات بده!',
    Icons.sports_soccer_rounded,
  ),
};

// ─────────────────────────────────────────────────────────────
// MAIN PAGE
// ─────────────────────────────────────────────────────────────

class GamesPage extends StatefulWidget {
  final VoidCallback onBack;

  final String playerOne;
  final String playerTwo;

  final String coupleId;
  final String coupleName;

  final int initialScore;

  final List<LavikCoupleRank> rankings;

  /// Receives the number of newly earned couple points.
  final ValueChanged<int>? onScoreEarned;

  const GamesPage({
    super.key,
    required this.onBack,
    this.playerOne = 'بازیکن اول',
    this.playerTwo = 'بازیکن دوم',
    this.coupleId = 'current',
    this.coupleName = 'شما و عشقت',
    this.initialScore = 0,
    this.rankings = const [],
    this.onScoreEarned,
  });

  @override
  State<GamesPage> createState() => _GamesPageState();
}

class _GamesPageState extends State<GamesPage> {
  _Game? _active;
  bool _ranking = false;

  late int _score;

  int _session = 0;

  @override
  void initState() {
    super.initState();

    _score = widget.initialScore;
  }

  List<LavikCoupleRank> get _sortedRanks {
    final rows = widget.rankings
        .where((row) => row.id != widget.coupleId)
        .toList();

    rows.add(
      LavikCoupleRank(
        id: widget.coupleId,
        name: widget.coupleName,
        score: _score,
      ),
    );

    rows.sort((a, b) {
      final compare = b.score.compareTo(a.score);

      if (compare != 0) {
        return compare;
      }

      return a.name.compareTo(b.name);
    });

    return rows;
  }

  void _earn(int points) {
    if (!mounted || points <= 0) {
      return;
    }

    setState(() {
      _score += points;
    });

    widget.onScoreEarned?.call(points);
  }

  void _back() {
    FocusManager.instance.primaryFocus?.unfocus();

    if (_active != null || _ranking) {
      setState(() {
        _active = null;
        _ranking = false;
      });

      return;
    }

    widget.onBack();
  }

  void _open(_Game game) {
    setState(() {
      _active = game;
      _ranking = false;
      _session++;
    });
  }

  void _restart() {
    setState(() {
      _session++;
    });
  }

  String get _title {
    if (_ranking) {
      return 'رتبه‌بندی زوج‌ها';
    }

    if (_active != null) {
      return _games[_active]!.title;
    }

    return 'بازی دونفره';
  }

  @override
  Widget build(BuildContext context) {
    final inherited = Theme.of(context);

    return PopScope<Object?>(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _back();
        }
      },
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Theme(
          data: inherited.copyWith(
            scaffoldBackgroundColor: _background,
            colorScheme: inherited.colorScheme.copyWith(
              primary: _pink,
              secondary: _deepPink,
              surface: _white,
              onSurface: _ink,
            ),
            textTheme: inherited.textTheme.apply(
              fontFamily: _font,
              bodyColor: _ink,
              displayColor: _ink,
            ),
            sliderTheme: inherited.sliderTheme.copyWith(
              activeTrackColor: _pink,
              inactiveTrackColor: _lightPink,
              thumbColor: _deepPink,
              overlayColor: const Color(0x25E65389),
              trackHeight: 7,
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: _softPink,
              hintStyle: _style(
                14,
                color: _muted,
                weight: FontWeight.w500,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: _border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(color: _border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: const BorderSide(
                  color: _pink,
                  width: 1.5,
                ),
              ),
            ),
          ),
          child: Scaffold(
            resizeToAvoidBottomInset: true,
            body: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFFFF0F6),
                    Color(0xFFFFFBFD),
                    Color(0xFFFFF5F9),
                  ],
                ),
              ),
              child: SafeArea(
                bottom: true,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 680,
                    ),
                    child: Column(
                      children: [
                        _header(),
                        Expanded(
                          child: _active != null
                              ? _PlayRoom(
                                  key: ValueKey(
                                    '${_active!.name}-$_session',
                                  ),
                                  game: _active!,
                                  players: [
                                    widget.playerOne,
                                    widget.playerTwo,
                                  ],
                                  onEarn: _earn,
                                  onRestart: _restart,
                                  onExit: _back,
                                )
                              : _ranking
                                  ? _leaderboard()
                                  : _hub(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          _circleButton(
            Icons.arrow_forward_rounded,
            _back,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: _text(
                _title,
                size: 25,
                weight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 8),
          _circleButton(
            _active != null
                ? Icons.refresh_rounded
                : _ranking
                    ? Icons.favorite_rounded
                    : Icons.emoji_events_rounded,
            () {
              if (_active != null) {
                _restart();
              } else {
                setState(() {
                  _ranking = !_ranking;
                });
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _circleButton(
    IconData icon,
    VoidCallback onTap,
  ) {
    return DecoratedBox(
      decoration: _box(
        color: _lightPink,
        radius: 50,
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          icon,
          color: _deepPink,
          size: 24,
          textDirection: TextDirection.ltr,
        ),
      ),
    );
  }

  Widget _hub() {
    return ListView(
      key: const PageStorageKey('lavik-games-hub'),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        _text(
          'با پارتنرت بازی کن و بیشتر به هم نزدیک بشید ♡',
          size: 14,
          color: _muted,
          weight: FontWeight.w500,
        ),
        _gap(20),
        _scoreCard(),
        _gap(18),
        LayoutBuilder(
          builder: (context, constraints) {
            final singleColumn =
                constraints.maxWidth < 310 ||
                MediaQuery.textScalerOf(context)
                        .scale(16) >
                    23;

            final width = singleColumn
                ? constraints.maxWidth
                : (constraints.maxWidth - 12) / 2;

            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final game in _Game.values)
                  SizedBox(
                    width: width,
                    child: _gameCard(game),
                  ),
              ],
            );
          },
        ),
        _gap(20),
        _button(
          'مشاهده رتبه‌بندی زوج‌ها',
          () {
            setState(() {
              _ranking = true;
            });
          },
          soft: true,
          icon: Icons.emoji_events_rounded,
        ),
      ],
    );
  }

  Widget _scoreCard() {
    final ranks = _sortedRanks;

    final rank = ranks.indexWhere(
          (row) => row.id == widget.coupleId,
        ) +
        1;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            Color(0xFFFFDCEB),
            Color(0xFFFFF1F6),
          ],
        ),
        border: Border.all(
          color: const Color(0xFFF1BDD2),
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            blurRadius: 20,
            color: Color(0x15E65389),
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const Expanded(
            child: _CoupleArt(),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              children: [
                _badge(
                  'امتیاز شما',
                  icon: Icons.favorite_rounded,
                ),
                _gap(4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _text(
                    _score,
                    size: 40,
                    weight: FontWeight.w900,
                  ),
                ),
                _text(
                  'امتیاز مشترک شما',
                  size: 13,
                  color: _muted,
                ),
                _gap(6),
                if (ranks.length > 1)
                  _text(
                    'رتبه $rank از ${ranks.length}',
                    size: 12,
                    color: _deepPink,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _gameCard(_Game game) {
    final info = _games[game]!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _open(game),
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: _box(),
          padding: const EdgeInsets.fromLTRB(
            10,
            14,
            10,
            12,
          ),
          child: Column(
            children: [
              _GameArt(game: game),
              _gap(9),
              _text(
                info.title,
                size: 16,
                weight: FontWeight.w900,
              ),
              _gap(3),
              _text(
                info.subtitle,
                size: 12,
                color: _muted,
                weight: FontWeight.w500,
              ),
              _gap(12),
              _button(
                'بازی کن',
                () => _open(game),
                soft: true,
                icon: Icons.play_arrow_rounded,
                fontSize: 14,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _leaderboard() {
    final data = _sortedRanks;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
      children: [
        _panel(
          color: _softPink,
          child: Column(
            children: [
              const Icon(
                Icons.emoji_events_rounded,
                size: 65,
                color: _pink,
              ),
              _gap(8),
              _text(
                'زوج‌های برتر لاویک',
                size: 22,
                weight: FontWeight.w900,
              ),
              _text(
                'رتبه‌بندی بر اساس مجموع امتیاز زوج‌ها',
                size: 13,
                color: _muted,
              ),
            ],
          ),
        ),
        _gap(18),
        for (int i = 0; i < data.length; i++) ...[
          _rankRow(data[i], i + 1),
          _gap(10),
        ],
        if (data.length == 1)
          _text(
            'هنوز اطلاعات زوج‌های دیگر دریافت نشده است.',
            size: 13,
            color: _muted,
          ),
      ],
    );
  }

  Widget _rankRow(LavikCoupleRank row, int position) {
    final mine = row.id == widget.coupleId;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _box(
        color: mine ? _lightPink : _white,
        border: mine ? _pink : _border,
        radius: 20,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor:
                position <= 3 ? _pink : _softPink,
            child: _text(
              position,
              size: 17,
              color: position <= 3 ? _white : _deepPink,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _text(
                  row.name,
                  size: 15,
                  align: TextAlign.right,
                ),
                if (mine)
                  _text(
                    'زوج شما',
                    size: 12,
                    color: _deepPink,
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: _text(
              '${row.score} امتیاز',
              size: 15,
              color: _deepPink,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// HUB ARTWORK
// ─────────────────────────────────────────────────────────────

class _CoupleArt extends StatelessWidget {
  const _CoupleArt();

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: SizedBox(
        width: 165,
        height: 130,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: 0,
              right: 25,
              child: Icon(
                Icons.favorite_rounded,
                color: _pink.withAlpha(110),
                size: 19,
              ),
            ),
            const Positioned(
              top: 8,
              left: 22,
              child: Icon(
                Icons.auto_awesome_rounded,
                color: _pink,
                size: 17,
              ),
            ),
            Positioned(
              left: 3,
              child: _face('👦🏻'),
            ),
            Positioned(
              right: 3,
              child: _face('👩🏻'),
            ),
            const Positioned(
              bottom: 18,
              child: Icon(
                Icons.favorite_rounded,
                color: _pink,
                size: 48,
                shadows: [
                  Shadow(
                    color: _white,
                    blurRadius: 8,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _face(String emoji) {
    return Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: _white,
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFFF6B9D0),
          width: 2,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x19E65389),
            blurRadius: 14,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 49),
      ),
    );
  }
}

class _GameArt extends StatelessWidget {
  final _Game game;

  const _GameArt({
    required this.game,
  });

  @override
  Widget build(BuildContext context) {
    final info = _games[game]!;

    final emoji = switch (game) {
      _Game.bowling => '🎳',
      _Game.snakes => '🐍',
      _Game.penalty => '⚽',
      _Game.choice => '💌',
      _Game.truth => '💬',
      _Game.know => '💞',
    };

    return SizedBox(
      height: 94,
      width: 115,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            height: 87,
            width: 87,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  _lightPink,
                  _softPink,
                ],
              ),
            ),
          ),
          Text(
            emoji,
            style: const TextStyle(fontSize: 53),
          ),
          const Positioned(
            top: 3,
            right: 11,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: _pink,
              size: 15,
            ),
          ),
          const Positioned(
            bottom: 8,
            left: 9,
            child: Icon(
              Icons.favorite_rounded,
              color: _pink,
              size: 14,
            ),
          ),
          Positioned(
            bottom: 1,
            right: 8,
            child: CircleAvatar(
              radius: 15,
              backgroundColor: _lightPink,
              child: Icon(
                info.icon,
                color: _deepPink,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// PLAY ROOM
// ─────────────────────────────────────────────────────────────

class _PlayRoom extends StatefulWidget {
  final _Game game;
  final List<String> players;

  final ValueChanged<int> onEarn;
  final VoidCallback onRestart;
  final VoidCallback onExit;

  const _PlayRoom({
    super.key,
    required this.game,
    required this.players,
    required this.onEarn,
    required this.onRestart,
    required this.onExit,
  });

  @override
  State<_PlayRoom> createState() => _PlayRoomState();
}

class _ChatEntry {
  final int sender;
  final String message;

  const _ChatEntry(this.sender, this.message);
}

class _PlayRoomState extends State<_PlayRoom>
    with TickerProviderStateMixin {
  final _random = math.Random();

  final _input = TextEditingController();

  final _messages = <_ChatEntry>[];

  final _points = [0, 0];

  final _truthDeck = <_Question>[];
  final _dareDeck = <_Question>[];
  final _generalDeck = <_Question>[];

  List<_Question> _questions = [];

  late final AnimationController _motion;
  late final AnimationController _powerMotion;

  Timer? _timer;

  int _player = 0;
  int _round = 1;
  int _phase = 0;

  bool _busy = false;
  bool _finished = false;

  String _notice = '';
  String _result = '';
  String _selectedType = '';

  int _reward = 0;
  int _seconds = 30;

  String _secret = '';
  String _guess = '';

  int? _firstChoice;
  int? _secondChoice;

  int _matches = 0;

  _Question? _current;

  // Bowling
  final _bowl = [
    _BowlingPlayer(),
    _BowlingPlayer(),
  ];

  double _aim = 0;
  double _throwX = 0;
  double _throwPower = 0;

  Set<int> _standing = {
    for (int i = 0; i < 10; i++) i,
  };

  Set<int> _falling = {};

  // Snakes and ladders
  final _positions = [0, 0];

  int _dice = 1;

  // Penalty
  int _kick = 0;
  int? _shot;
  int? _save;

  final _kickHistory = [
    <bool>[],
    <bool>[],
  ];

  static const _jumps = <int, int>{
    3: 22,
    8: 30,
    15: 44,
    28: 56,
    38: 59,
    51: 74,
    65: 86,
    72: 94,
    17: 7,
    33: 14,
    47: 26,
    54: 34,
    62: 19,
    78: 57,
    88: 68,
    96: 76,
    99: 81,
  };

  String get _name => widget.players[_player];

  String get _other => widget.players[1 - _player];

  int get _totalRounds {
    return math.min(10, _questions.length);
  }

  @override
  void initState() {
    super.initState();

    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );

    _powerMotion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1150),
    );

    switch (widget.game) {
      case _Game.truth:
        final bank = _Bank.parse(
          truthDareBank,
          truthDare: true,
        );

        _truthDeck.addAll(
          bank.where((q) => q.category == 'truth'),
        );

        _dareDeck.addAll(
          bank.where((q) => q.category == 'dare'),
        );

        _generalDeck.addAll(
          bank.where((q) => q.category.isEmpty),
        );

        _truthDeck.shuffle(_random);
        _dareDeck.shuffle(_random);
        _generalDeck.shuffle(_random);

        break;

      case _Game.know:
        _questions = _Bank.parse(knowMeBank)
          ..shuffle(_random);

        break;

      case _Game.choice:
        _questions = _Bank.parse(
          thisOrThatBank,
          choices: true,
        )..shuffle(_random);

        break;

      case _Game.bowling:
        _powerMotion.repeat(reverse: true);

        break;

      case _Game.snakes:
      case _Game.penalty:
        break;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    _input.dispose();

    _motion.dispose();
    _powerMotion.dispose();

    super.dispose();
  }

  void _finish(String result, int reward) {
    if (!mounted || _finished) {
      return;
    }

    _timer?.cancel();

    _powerMotion.stop();

    setState(() {
      _finished = true;
      _busy = false;
      _result = result;
      _reward = reward;
    });

    if (reward > 0) {
      widget.onEarn(reward);
    }
  }

  String _winner() {
    if (_points[0] == _points[1]) {
      return 'بازی مساوی شد!';
    }

    return '${widget.players[_points[0] > _points[1] ? 0 : 1]} برنده شد!';
  }

  void _nextQuestion() {
    _timer?.cancel();

    FocusManager.instance.primaryFocus?.unfocus();

    if (_round >= _totalRounds) {
      if (widget.game == _Game.choice) {
        final percentage =
            (_matches * 100 / _totalRounds).round();

        _finish(
          'سلیقه‌تون $percentage درصد شبیه همه!',
          _matches * 5,
        );
      } else {
        _finish(
          _winner(),
          (_points[0] + _points[1]) * 5,
        );
      }

      return;
    }

    setState(() {
      _round++;
      _player = 1 - _player;
      _phase = 0;
      _seconds = 30;

      _firstChoice = null;
      _secondChoice = null;

      _secret = '';
      _guess = '';
      _notice = '';

      _input.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (_finished) {
      content = _finishView();
    } else {
      content = switch (widget.game) {
        _Game.truth => _truthView(),
        _Game.know => _knowView(),
        _Game.choice => _choiceView(),
        _Game.bowling => _bowlingView(),
        _Game.snakes => _snakesView(),
        _Game.penalty => _penaltyView(),
      };
    }

    return ListView(
      keyboardDismissBehavior:
          ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 30),
      children: [
        _scoreboard(),
        _gap(14),
        content,
      ],
    );
  }

  Widget _scoreboard() {
    return _pair(
      _playerScore(0),
      _playerScore(1),
    );
  }

  Widget _playerScore(int index) {
    final active = _player == index && !_finished;

    int value = _points[index];

    String suffix = 'امتیاز';

    if (widget.game == _Game.snakes) {
      value = _positions[index];
      suffix = 'خانه';
    }

    if (widget.game == _Game.bowling) {
      value = _bowl[index].score;
    }

    if (widget.game == _Game.penalty) {
      suffix = 'گل';
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.symmetric(
        vertical: 12,
        horizontal: 8,
      ),
      decoration: _box(
        color: active ? _lightPink : _white,
        border: active ? _pink : _border,
        radius: 20,
      ),
      child: Column(
        children: [
          Icon(
            index == 0
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            color: _pink,
            size: 25,
          ),
          _gap(3),
          _text(
            widget.players[index],
            size: 14,
            weight: FontWeight.w800,
          ),
          _text(
            '$value $suffix',
            size: 18,
            color: _deepPink,
            weight: FontWeight.w900,
          ),
          if (active)
            _text(
              'نوبت بازی',
              size: 11,
              color: _deepPink,
            ),
        ],
      ),
    );
  }

  Widget _turnCard(
    String title, {
    String? subtitle,
  }) {
    return _panel(
      color: _softPink,
      child: Column(
        children: [
          _text(
            title,
            size: 18,
            color: _deepPink,
            weight: FontWeight.w900,
          ),
          if (subtitle != null) ...[
            _gap(4),
            _text(
              subtitle,
              size: 13,
              color: _muted,
              weight: FontWeight.w500,
            ),
          ],
        ],
      ),
    );
  }

  Widget _questionCard(String question) {
    return _panel(
      child: Column(
        children: [
          const Icon(
            Icons.favorite_rounded,
            size: 33,
            color: _pink,
          ),
          _gap(12),
          _text(
            question,
            size: 20,
            weight: FontWeight.w800,
          ),
          _gap(10),
        ],
      ),
    );
  }

  Widget _noticeCard() {
    if (_notice.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: _panel(
        color: _softPink,
        padding: 12,
        child: _text(
          _notice,
          size: 14,
          color: _deepPink,
        ),
      ),
    );
  }

  Widget _emptyBank() {
    return _panel(
      child: Column(
        children: [
          const Icon(
            Icons.quiz_rounded,
            color: _pink,
            size: 55,
          ),
          _gap(),
          _text(
            'سؤالی برای این بازی پیدا نشد.',
            size: 17,
          ),
          _gap(6),
          _text(
            'ساختار بانک سؤال‌ها را بررسی کنید.',
            color: _muted,
            size: 13,
          ),
          _gap(18),
          _button(
            'بازگشت به بازی‌ها',
            widget.onExit,
            soft: true,
          ),
        ],
      ),
    );
  }

  Widget _finishView() {
    return _panel(
      child: Column(
        children: [
          const Icon(
            Icons.emoji_events_rounded,
            color: _pink,
            size: 90,
          ),
          _gap(),
          _text(
            'پایان بازی',
            size: 25,
            weight: FontWeight.w900,
          ),
          _gap(8),
          _text(
            _result,
            size: 19,
            color: _deepPink,
          ),
          _gap(18),
          _badge(
            '$_reward امتیاز مشترک دریافت کردید',
            icon: Icons.favorite_rounded,
          ),
          _gap(22),
          _button(
            'دوباره بازی کنیم',
            widget.onRestart,
            icon: Icons.refresh_rounded,
          ),
          _gap(10),
          _button(
            'بازگشت به بازی‌ها',
            widget.onExit,
            soft: true,
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // TRUTH OR DARE
  // ───────────────────────────────────────────────────────────

  void _drawTruth(String type) {
    final deck = type == 'truth'
        ? _truthDeck
        : _dareDeck;

    _Question? question;

    if (deck.isNotEmpty) {
      question = deck.removeLast();
    } else if (_generalDeck.isNotEmpty) {
      question = _generalDeck.removeLast();
    }

    if (question == null) {
      setState(() {
        _notice = 'سؤال دیگری از این دسته باقی نمانده.';
      });

      return;
    }

    setState(() {
      _current = question;
      _selectedType = type;
      _notice = '';
    });

    HapticFeedback.selectionClick();
  }

  void _completeTruth(bool completed) {
    if (_current == null) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    _input.clear();

    if (completed) {
      _points[_player]++;
    }

    final noQuestions = _truthDeck.isEmpty &&
        _dareDeck.isEmpty &&
        _generalDeck.isEmpty;

    if (_round >= 10 || noQuestions) {
      _finish(
        _winner(),
        (_points[0] + _points[1]) * 5,
      );

      return;
    }

    setState(() {
      _round++;
      _current = null;
      _player = 1 - _player;
      _selectedType = '';
      _notice = '';
    });
  }

  void _sendMessage() {
    final value = _input.text.trim();

    if (value.isEmpty) {
      return;
    }

    setState(() {
      _messages.add(
        _ChatEntry(_player, value),
      );

      _input.clear();
    });
  }

  Widget _truthView() {
    if (_current == null &&
        _truthDeck.isEmpty &&
        _dareDeck.isEmpty &&
        _generalDeck.isEmpty) {
      return _emptyBank();
    }

    return Column(
      children: [
        _turnCard(
          'نوبت $_name',
          subtitle: 'دور $_round از ۱۰',
        ),
        _gap(),
        if (_current == null) ...[
          _panel(
            child: Column(
              children: [
                const _GameArt(game: _Game.truth),
                _gap(8),
                _text(
                  'جرئت داری یا حقیقت رو می‌گی؟',
                  size: 18,
                ),
                _gap(20),
                _pair(
                  _button(
                    'حقیقت',
                    _truthDeck.isNotEmpty ||
                            _generalDeck.isNotEmpty
                        ? () => _drawTruth('truth')
                        : null,
                    icon: Icons.favorite_rounded,
                  ),
                  _button(
                    'جرئت',
                    _dareDeck.isNotEmpty ||
                            _generalDeck.isNotEmpty
                        ? () => _drawTruth('dare')
                        : null,
                    soft: true,
                    icon: Icons.bolt_rounded,
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          _badge(
            _selectedType == 'truth'
                ? 'حقیقت'
                : 'جرئت',
          ),
          _gap(10),
          _questionCard(_current!.text),
          _gap(),
          _pair(
            _button(
              'انجام شد',
              () => _completeTruth(true),
              icon: Icons.check_rounded,
            ),
            _button(
              'رد کردن',
              () => _completeTruth(false),
              soft: true,
            ),
          ),
        ],
        _noticeCard(),
        _gap(16),
        _chatView(),
      ],
    );
  }

  Widget _chatView() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(
                Icons.forum_rounded,
                color: _pink,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _text(
                  'گفت‌وگوی داخل بازی',
                  size: 16,
                  align: TextAlign.right,
                ),
              ),
            ],
          ),
          _gap(8),
          _text(
            'ارسال پیام به نام $_name',
            size: 12,
            color: _muted,
            align: TextAlign.right,
          ),
          _gap(12),
          Container(
            height: 210,
            padding: const EdgeInsets.all(10),
            decoration: _box(
              color: _background,
              shadow: false,
              radius: 18,
            ),
            child: _messages.isEmpty
                ? Center(
                    child: _text(
                      'اینجا با هم حرف بزنید ♡',
                      color: _muted,
                      size: 13,
                    ),
                  )
                : ListView.builder(
                    reverse: true,
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final entry = _messages[
                          _messages.length - 1 - index];

                      final mine = entry.sender == 0;

                      return Align(
                        alignment: mine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(
                            bottom: 9,
                          ),
                          padding: const EdgeInsets.all(11),
                          decoration: _box(
                            color: mine ? _lightPink : _white,
                            shadow: false,
                            radius: 15,
                          ),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _text(
                                widget.players[entry.sender],
                                size: 11,
                                color: _deepPink,
                                align: TextAlign.right,
                              ),
                              _text(
                                entry.message,
                                size: 14,
                                weight: FontWeight.w500,
                                align: TextAlign.right,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          _gap(10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _input,
                  style: _style(14),
                  minLines: 1,
                  maxLines: 4,
                  textInputAction: TextInputAction.send,
                  onSubmitted: (_) => _sendMessage(),
                  decoration: const InputDecoration(
                    hintText: 'پیامت رو بنویس...',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: _sendMessage,
                style: IconButton.styleFrom(
                  backgroundColor: _pink,
                  foregroundColor: _white,
                  minimumSize: const Size(48, 48),
                ),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // KNOW ME
  // ───────────────────────────────────────────────────────────

  void _saveSecret() {
    final value = _input.text.trim();

    if (value.isEmpty) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _secret = value;
      _phase = 1;
      _input.clear();
    });
  }

  void _beginGuess() {
    _timer?.cancel();

    setState(() {
      _phase = 2;
      _seconds = 30;
    });

    final end = DateTime.now().add(
      const Duration(seconds: 30),
    );

    _timer = Timer.periodic(
      const Duration(milliseconds: 200),
      (timer) {
        if (!mounted || _phase != 2) {
          timer.cancel();
          return;
        }

        final remaining = end
            .difference(DateTime.now())
            .inMilliseconds;

        final seconds =
            math.max(0, (remaining / 1000).ceil());

        if (seconds != _seconds) {
          setState(() {
            _seconds = seconds;
          });
        }

        if (remaining <= 0) {
          timer.cancel();
          _revealGuess(timeout: true);
        }
      },
    );
  }

  void _revealGuess({bool timeout = false}) {
    if (_phase != 2) {
      return;
    }

    final value = _input.text.trim();

    if (!timeout && value.isEmpty) {
      return;
    }

    _timer?.cancel();

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _guess = timeout ? '' : value;
      _phase = 3;
      _notice = timeout ? 'زمان تموم شد!' : '';
      _input.clear();
    });
  }

  void _judgeGuess(bool correct) {
    if (_phase != 3) {
      return;
    }

    if (correct && _guess.isNotEmpty) {
      _points[1 - _player]++;
    }

    _nextQuestion();
  }

  Widget _answerInput(
    String hint,
    VoidCallback submit, {
    bool hidden = false,
  }) {
    return TextField(
      key: ValueKey('answer-$_round-$_phase'),
      controller: _input,
      obscureText: hidden,
      enableSuggestions: !hidden,
      autocorrect: !hidden,
      maxLines: 1,
      style: _style(15),
      textInputAction: TextInputAction.done,
      onSubmitted: (_) => submit(),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(
          hidden
              ? Icons.lock_rounded
              : Icons.edit_rounded,
          color: _pink,
        ),
      ),
    );
  }

  Widget _knowView() {
    if (_questions.isEmpty) {
      return _emptyBank();
    }

    final question = _questions[_round - 1];

    return Column(
      children: [
        _turnCard(
          'سؤال $_round از $_totalRounds',
          subtitle: _phase == 0
              ? '$_name جواب واقعی رو وارد کن'
              : '$_other باید جواب رو حدس بزنه',
        ),
        _gap(),
        if (_phase != 1)
          _questionCard(question.text),
        _gap(),
        if (_phase == 0)
          _panel(
            child: Column(
              children: [
                const Icon(
                  Icons.lock_rounded,
                  color: _pink,
                  size: 38,
                ),
                _gap(8),
                _text(
                  'جوابت مخفی می‌مونه',
                  size: 15,
                ),
                _gap(12),
                _answerInput(
                  'جواب واقعی...',
                  _saveSecret,
                  hidden: true,
                ),
                _gap(),
                _button(
                  'ثبت جواب مخفی',
                  _saveSecret,
                ),
              ],
            ),
          ),
        if (_phase == 1)
          _handoff(
            _other,
            'برای حدس جواب ۳۰ ثانیه فرصت داری.',
            _beginGuess,
          ),
        if (_phase == 2)
          _panel(
            child: Column(
              children: [
                SizedBox(
                  width: 108,
                  height: 108,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: _seconds / 30,
                        strokeWidth: 8,
                        backgroundColor: _lightPink,
                        color: _pink,
                        strokeCap: StrokeCap.round,
                      ),
                      Center(
                        child: _text(
                          _seconds,
                          size: 32,
                          color: _deepPink,
                          weight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                _gap(18),
                _answerInput(
                  'حدست رو بنویس...',
                  _revealGuess,
                ),
                _gap(),
                _button(
                  'ثبت حدس',
                  _revealGuess,
                ),
              ],
            ),
          ),
        if (_phase == 3)
          _panel(
            child: Column(
              children: [
                _text(
                  'جواب واقعی $_name',
                  size: 13,
                  color: _muted,
                ),
                _text(
                  _secret,
                  size: 19,
                  color: _deepPink,
                ),
                _gap(),
                const Divider(color: _border),
                _gap(),
                _text(
                  'حدس $_other',
                  size: 13,
                  color: _muted,
                ),
                _text(
                  _guess.isEmpty
                      ? 'بدون پاسخ'
                      : _guess,
                  size: 19,
                ),
                _gap(18),
                if (_guess.isNotEmpty) ...[
                  _text(
                    'آیا مفهوم دو جواب یکی بود؟',
                    size: 14,
                  ),
                  _gap(10),
                  _pair(
                    _button(
                      'درست بود',
                      () => _judgeGuess(true),
                    ),
                    _button(
                      'اشتباه بود',
                      () => _judgeGuess(false),
                      soft: true,
                    ),
                  ),
                ] else
                  _button(
                    'سؤال بعدی',
                    () => _judgeGuess(false),
                  ),
              ],
            ),
          ),
        _noticeCard(),
      ],
    );
  }

  Widget _handoff(
    String player,
    String description,
    VoidCallback onReady,
  ) {
    return _panel(
      child: Column(
        children: [
          const Icon(
            Icons.phonelink_lock_rounded,
            color: _pink,
            size: 65,
          ),
          _gap(),
          _text(
            'گوشی رو بده به $player',
            size: 19,
            weight: FontWeight.w900,
          ),
          _gap(6),
          _text(
            description,
            size: 14,
            color: _muted,
          ),
          _gap(20),
          _button(
            'آماده‌ام',
            onReady,
            icon: Icons.play_arrow_rounded,
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // THIS OR THAT
  // ───────────────────────────────────────────────────────────

  void _choose(int value) {
    if (_phase == 0) {
      setState(() {
        _firstChoice = value;
        _phase = 1;
      });

      return;
    }

    if (_phase == 2) {
      setState(() {
        _secondChoice = value;
        _phase = 3;

        if (_firstChoice == _secondChoice) {
          _matches++;
          _points[0]++;
          _points[1]++;
        }
      });

      HapticFeedback.lightImpact();
    }
  }

  Widget _choiceView() {
    if (_questions.isEmpty) {
      return _emptyBank();
    }

    final q = _questions[_round - 1];

    final selectedName = _phase == 0
        ? _name
        : _other;

    final matched = _firstChoice == _secondChoice;

    return Column(
      children: [
        _turnCard(
          'دور $_round از $_totalRounds',
          subtitle: '$_matches انتخاب مشترک تا اینجا',
        ),
        _gap(),
        if (_phase == 1)
          _handoff(
            _other,
            'انتخاب نفر اول مخفی شده؛ حالا نوبت توئه.',
            () {
              setState(() {
                _phase = 2;
              });
            },
          ),
        if (_phase == 0 || _phase == 2)
          _panel(
            child: Column(
              children: [
                _text(
                  '$selectedName انتخاب کن',
                  size: 19,
                  weight: FontWeight.w900,
                ),
                _gap(18),
                _choiceCard(
                  q.first,
                  0,
                  Icons.favorite_border_rounded,
                ),
                _gap(10),
                _badge('یا'),
                _gap(10),
                _choiceCard(
                  q.second,
                  1,
                  Icons.favorite_rounded,
                ),
              ],
            ),
          ),
        if (_phase == 3)
          _panel(
            child: Column(
              children: [
                Icon(
                  matched
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  size: 70,
                  color: _pink,
                ),
                _gap(8),
                _text(
                  matched
                      ? 'چه سلیقه‌های شبیهی!'
                      : 'این دفعه متفاوت بودین!',
                  size: 20,
                  color: _deepPink,
                ),
                _gap(18),
                _choiceResult(
                  _name,
                  _firstChoice == 0
                      ? q.first
                      : q.second,
                ),
                _gap(10),
                _choiceResult(
                  _other,
                  _secondChoice == 0
                      ? q.first
                      : q.second,
                ),
                _gap(20),
                _button(
                  _round == _totalRounds
                      ? 'مشاهده نتیجه'
                      : 'انتخاب بعدی',
                  _nextQuestion,
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _choiceCard(
    String title,
    int value,
    IconData icon,
  ) {
    return Material(
      color: _softPink,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => _choose(value),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 28,
          ),
          decoration: _box(
            color: Colors.transparent,
            border: const Color(0xFFF3BCD2),
            radius: 22,
            shadow: false,
          ),
          child: Column(
            children: [
              Icon(icon, color: _pink, size: 35),
              _gap(8),
              _text(
                title,
                size: 20,
                color: _deepPink,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _choiceResult(String name, String choice) {
    return _panel(
      color: _softPink,
      padding: 12,
      child: Column(
        children: [
          _text(
            name,
            size: 13,
            color: _muted,
          ),
          _text(
            choice,
            size: 17,
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // BOWLING
  // ───────────────────────────────────────────────────────────

  Set<int> _calculatePins(
    double x,
    double power,
  ) {
    final hit = <int>{};

    if (x.abs() > 0.93 || power < 0.08) {
      return hit;
    }

    final pocketDistance = math.min(
      (x - 0.13).abs(),
      (x + 0.13).abs(),
    );

    // A controlled pocket hit with sufficient power.
    if (_standing.length == 10 &&
        pocketDistance < 0.09 &&
        power >= 0.76) {
      return Set<int>.from(_standing);
    }

    for (final pin in _standing) {
      final point = _BowlingPainter.pinLocations[pin];

      final lateral = (point.dx - x).abs();
      final depth = point.dy;

      final radius =
          0.15 + power * 0.33 + depth * 0.11;

      final transfer = power *
          (1 - lateral / (radius + 0.01));

      if (lateral <= radius &&
          transfer > 0.055) {
        hit.add(pin);
      }
    }

    if (power > 0.5 && hit.isNotEmpty) {
      final propagating = Set<int>.from(hit);

      for (final pin in _standing) {
        if (propagating.contains(pin)) {
          continue;
        }

        final target = _BowlingPainter.pinLocations[pin];

        for (final other in propagating) {
          final origin =
              _BowlingPainter.pinLocations[other];

          final close =
              (target - origin).distance <
                  0.36 + power * 0.09;

          final forward = target.dy >= origin.dy;

          if (close &&
              forward &&
              (target.dx - x).abs() <
                  0.28 + power * 0.46) {
            hit.add(pin);
            break;
          }
        }
      }
    }

    return hit;
  }

  Future<void> _throwBall() async {
    if (_busy || _finished) {
      return;
    }

    _powerMotion.stop();

    final power = _powerMotion.value;

    final skillError = (1 - power) * 0.12;
    final x = (_aim + _aim * skillError)
        .clamp(-1.1, 1.1)
        .toDouble();

    final knocked = _calculatePins(x, power);

    setState(() {
      _busy = true;
      _throwX = x;
      _throwPower = power;
      _falling = knocked;
      _notice = '';
    });

    try {
      await _motion.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }

    if (!mounted) {
      return;
    }

    HapticFeedback.mediumImpact();

    final current = _bowl[_player];

    final before = _standing.length;

    final count = knocked.length;

    final strike = before == 10 && count == 10;

    final spare = before < 10 &&
        count == before &&
        before > 0;

    current.roll(count);

    _standing.removeAll(knocked);

    final completedFrame = current.frameEnded;

    final freshPins = current.needsFreshPins;

    final playerName = _name;

    setState(() {
      _notice = strike
          ? 'استرایک! هر ۱۰ پین افتاد!'
          : spare
              ? 'اسپِر! همه پین‌های باقی‌مونده افتاد!'
              : count == 0
                  ? 'هیچ پینی نیفتاد!'
                  : '$playerName تعداد $count پین انداخت.';

      _falling = {};
      _busy = false;

      if (completedFrame) {
        _player = 1 - _player;

        _standing = {
          for (int i = 0; i < 10; i++) i,
        };

        _aim = 0;
      } else if (freshPins) {
        _standing = {
          for (int i = 0; i < 10; i++) i,
        };
      }
    });

    _motion.reset();

    if (_bowl.every((player) => player.finished)) {
      _points[0] = _bowl[0].score;
      _points[1] = _bowl[1].score;

      _finish(
        _winner(),
        10 + ((_points[0] + _points[1]) ~/ 15),
      );

      return;
    }

    if (_bowl[_player].finished) {
      setState(() {
        _player = 1 - _player;
      });
    }

    _powerMotion.repeat(reverse: true);
  }

  Widget _bowlingView() {
    final current = _bowl[_player];

    return Column(
      children: [
        _turnCard(
          'نوبت $_name',
          subtitle:
              'فریم ${current.frameNumber} از ۱۰ • پرتاب ${current.ballNumber}',
        ),
        _gap(),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 0.98,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, child) {
                return CustomPaint(
                  painter: _BowlingPainter(
                    aim: _aim,
                    target: _throwX,
                    progress: _motion.value,
                    power: _throwPower,
                    standing: Set<int>.from(_standing),
                    falling: Set<int>.from(_falling),
                    throwing: _busy,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
        _noticeCard(),
        _gap(),
        _panel(
          child: Column(
            children: [
              _text(
                'جهت پرتاب',
                size: 15,
              ),
              Directionality(
                textDirection: TextDirection.ltr,
                child: Slider(
                  value: _aim,
                  min: -1,
                  max: 1,
                  divisions: 100,
                  onChanged: _busy
                      ? null
                      : (value) {
                          setState(() {
                            _aim = value;
                          });
                        },
                ),
              ),
              _text(
                'قدرت پرتاب',
                size: 15,
              ),
              _gap(8),
              AnimatedBuilder(
                animation: _powerMotion,
                builder: (context, child) {
                  return Column(
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(15),
                        child: LinearProgressIndicator(
                          value: _powerMotion.value,
                          minHeight: 15,
                          backgroundColor: _lightPink,
                          color: _pink,
                        ),
                      ),
                      _gap(5),
                      _text(
                        '${(_powerMotion.value * 100).round()}٪',
                        color: _deepPink,
                      ),
                    ],
                  );
                },
              ),
              _gap(10),
              _button(
                _busy ? 'در حال پرتاب...' : 'پرتاب توپ',
                _busy ? null : _throwBall,
                icon: Icons.sports_baseball_rounded,
              ),
              _gap(12),
              _text(
                'توپ را کمی کنار پین وسط هدف بگیر و در قدرت بالا پرتاب کن.',
                size: 12,
                color: _muted,
              ),
            ],
          ),
        ),
        _gap(),
        _bowlingScores(),
      ],
    );
  }

  Widget _bowlingScores() {
    return _panel(
      child: Column(
        children: [
          _text(
            'جدول فریم‌ها',
            size: 17,
          ),
          _gap(12),
          for (int i = 0; i < 2; i++) ...[
            _text(
              widget.players[i],
              color: _deepPink,
              size: 14,
            ),
            _gap(8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Row(
                  children: [
                    for (int j = 0; j < 10; j++)
                      Container(
                        width: 65,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 3,
                        ),
                        padding: const EdgeInsets.all(7),
                        decoration: _box(
                          color: _softPink,
                          radius: 12,
                          shadow: false,
                        ),
                        child: Column(
                          children: [
                            _text(
                              j + 1,
                              size: 11,
                              color: _muted,
                            ),
                            _text(
                              _bowl[i].frameLabel(j),
                              size: 14,
                              color: _deepPink,
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
            _gap(12),
          ],
          _text(
            '× استرایک   •   / اسپِر   •   ـ بدون امتیاز',
            size: 12,
            color: _muted,
          ),
        ],
      ),
    );
  }

  // ───────────────────────────────────────────────────────────
  // SNAKES AND LADDERS
  // ───────────────────────────────────────────────────────────

  Future<void> _rollDice() async {
    if (_busy || _finished) {
      return;
    }

    setState(() {
      _busy = true;
      _notice = '';
    });

    for (int i = 0; i < 9; i++) {
      await Future<void>.delayed(
        const Duration(milliseconds: 65),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _dice = _random.nextInt(6) + 1;
      });
    }

    final roll = _dice;
    final player = _player;

    final destination = _positions[player] + roll;

    if (destination > 100) {
      setState(() {
        _notice = 'برای رسیدن به ۱۰۰ باید عدد دقیق بیاری.';

        if (roll != 6) {
          _player = 1 - _player;
        }

        _busy = false;
      });

      return;
    }

    for (int step = 0; step < roll; step++) {
      await Future<void>.delayed(
        const Duration(milliseconds: 170),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _positions[player]++;
      });

      HapticFeedback.selectionClick();
    }

    final landed = _positions[player];
    final jump = _jumps[landed];

    String message = 'تاس $roll اومد.';

    if (jump != null) {
      await Future<void>.delayed(
        const Duration(milliseconds: 450),
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _positions[player] = jump;
      });

      message = jump > landed
          ? 'از نردبون رفتی بالا! از $landed به $jump'
          : 'مار نیشت زد! از $landed به $jump';
    }

    if (_positions[player] == 100) {
      _finish(
        '${widget.players[player]} به خانه ۱۰۰ رسید و برنده شد!',
        30,
      );

      return;
    }

    setState(() {
      if (roll == 6) {
        message += ' دوباره تاس بنداز!';
      } else {
        _player = 1 - _player;
      }

      _notice = message;
      _busy = false;
    });
  }

  Widget _snakesView() {
    return Column(
      children: [
        _turnCard(
          'نوبت $_name',
          subtitle: 'اولین نفری که به خانه ۱۰۰ برسه برنده‌ست.',
        ),
        _gap(),
        _panel(
          padding: 7,
          child: AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: CustomPaint(
                painter: _SnakesPainter(
                  positions: List<int>.from(_positions),
                  jumps: _jumps,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ),
        ),
        _noticeCard(),
        _gap(),
        _panel(
          child: Column(
            children: [
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 100),
                child: Container(
                  key: ValueKey(_dice),
                  width: 83,
                  height: 83,
                  padding: const EdgeInsets.all(12),
                  decoration: _box(
                    color: _lightPink,
                    radius: 20,
                    border: const Color(0xFFF1AEC9),
                  ),
                  child: CustomPaint(
                    painter: _DicePainter(_dice),
                  ),
                ),
              ),
              _gap(10),
              _text(
                'عدد تاس: $_dice',
                color: _deepPink,
              ),
              _gap(12),
              _button(
                _busy ? 'در حال حرکت...' : 'تاس بنداز',
                _busy ? null : _rollDice,
                icon: Icons.casino_rounded,
              ),
            ],
          ),
        ),
        _gap(),
        _panel(
          color: _softPink,
          child: Column(
            children: [
              _text(
                'قوانین بازی',
                size: 16,
              ),
              _gap(8),
              _text(
                '• بازی از خانه صفر شروع می‌شه.\n'
                '• با آوردن عدد ۶ دوباره تاس می‌ندازی.\n'
                '• پایین نردبون، به بالای اون منتقل می‌شی.\n'
                '• روی سر مار، به دم اون برمی‌گردی.\n'
                '• برای برد باید دقیقاً به ۱۰۰ برسی.',
                size: 13,
                color: _muted,
                align: TextAlign.right,
                weight: FontWeight.w500,
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ───────────────────────────────────────────────────────────
  // PENALTY FOOTBALL
  // ───────────────────────────────────────────────────────────

  void _selectShot(int direction) {
    if (_busy || _phase != 0) {
      return;
    }

    setState(() {
      _shot = direction;
      _phase = 1;
      _notice = '';
    });
  }

  Future<void> _selectSave(int direction) async {
    if (_busy || _phase != 2 || _shot == null) {
      return;
    }

    setState(() {
      _save = direction;
      _busy = true;
      _phase = 3;
    });

    try {
      await _motion.forward(from: 0).orCancel;
    } on TickerCanceled {
      return;
    }

    if (!mounted) {
      return;
    }

    final goal = _shot != _save;
    final shooter = _player;

    if (goal) {
      _points[shooter]++;
    }

    _kickHistory[shooter].add(goal);

    HapticFeedback.mediumImpact();

    setState(() {
      _kick++;

      _notice = goal
          ? 'گل! ${widget.players[shooter]} گل زد!'
          : 'مهار فوق‌العاده توسط ${widget.players[1 - shooter]}!';

      _busy = false;
      _phase = 4;
    });
  }

  bool get _penaltyEnded {
    final takenA = _kickHistory[0].length;
    final takenB = _kickHistory[1].length;

    if (takenA <= 5 && takenB <= 5) {
      final remainingA = 5 - takenA;
      final remainingB = 5 - takenB;

      if (_points[0] > _points[1] + remainingB ||
          _points[1] > _points[0] + remainingA) {
        return true;
      }
    }

    return takenA >= 5 &&
        takenB >= 5 &&
        takenA == takenB &&
        _points[0] != _points[1];
  }

  void _nextKick() {
    if (_phase != 4) {
      return;
    }

    if (_penaltyEnded) {
      _finish(
        _winner(),
        15 + (_points[0] + _points[1]) * 2,
      );

      return;
    }

    _motion.reset();

    setState(() {
      // Shooter and keeper swap after EVERY kick.
      _player = 1 - _player;

      _phase = 0;
      _shot = null;
      _save = null;
      _notice = '';
    });
  }

  Widget _penaltyView() {
    final shootout = _kick >= 10;

    return Column(
      children: [
        _turnCard(
          shootout
              ? 'مرگ ناگهانی'
              : 'ضربه ${math.min(10, _kick + (_phase == 4 ? 0 : 1))} از ۱۰',
          subtitle: 'شوت‌زن: $_name  •  دروازه‌بان: $_other',
        ),
        _gap(),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: AspectRatio(
            aspectRatio: 1.15,
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, child) {
                return CustomPaint(
                  painter: _PenaltyPainter(
                    progress: _motion.value,
                    shot: _phase >= 3 ? _shot : null,
                    save: _phase >= 3 ? _save : null,
                  ),
                  child: const SizedBox.expand(),
                );
              },
            ),
          ),
        ),
        _noticeCard(),
        _gap(),
        _penaltyHistory(),
        _gap(),
        if (_phase == 0)
          _directionPanel(
            title: '$_name جهت شوت رو انتخاب کن',
            subtitle: 'انتخابت از دروازه‌بان مخفی می‌مونه.',
            onSelect: _selectShot,
          ),
        if (_phase == 1)
          _handoff(
            _other,
            'حالا باید جهت شیرجه رو انتخاب کنی.',
            () {
              setState(() {
                _phase = 2;
              });
            },
          ),
        if (_phase == 2)
          _directionPanel(
            title: '$_other جهت شیرجه رو انتخاب کن',
            subtitle: 'جهت درست رو حدس بزن و توپ رو مهار کن.',
            onSelect: _selectSave,
          ),
        if (_phase == 3)
          _panel(
            child: _text(
              'در حال شوت...',
              color: _deepPink,
              size: 18,
            ),
          ),
        if (_phase == 4)
          _button(
            _penaltyEnded
                ? 'مشاهده نتیجه'
                : 'ضربه بعدی و تعویض نقش‌ها',
            _nextKick,
            icon: Icons.sports_soccer_rounded,
          ),
        _gap(),
        _text(
          'هر نفر ۵ ضربه دارد. بعد از هر ضربه جای شوت‌زن و دروازه‌بان عوض می‌شود. در تساوی، بازی به مرگ ناگهانی می‌رسد.',
          size: 12,
          color: _muted,
        ),
      ],
    );
  }

  Widget _directionPanel({
    required String title,
    required String subtitle,
    required ValueChanged<int> onSelect,
  }) {
    return _panel(
      child: Column(
        children: [
          _text(title, size: 17),
          _gap(5),
          _text(
            subtitle,
            size: 12,
            color: _muted,
          ),
          _gap(15),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Row(
              children: [
                Expanded(
                  child: _button(
                    'چپ',
                    () => onSelect(0),
                    soft: true,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'وسط',
                    () => onSelect(1),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _button(
                    'راست',
                    () => onSelect(2),
                    soft: true,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _penaltyHistory() {
    return _panel(
      padding: 13,
      child: Column(
        children: [
          for (int p = 0; p < 2; p++) ...[
            _text(
              widget.players[p],
              size: 13,
            ),
            _gap(7),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 7,
              runSpacing: 7,
              children: [
                for (int i = 0;
                    i < math.max(5, _kickHistory[p].length);
                    i++)
                  CircleAvatar(
                    radius: 14,
                    backgroundColor:
                        i >= _kickHistory[p].length
                            ? _softPink
                            : _kickHistory[p][i]
                                ? _pink
                                : _lightPink,
                    child: i >= _kickHistory[p].length
                        ? _text(
                            i + 1,
                            size: 11,
                            color: _muted,
                          )
                        : Icon(
                            _kickHistory[p][i]
                                ? Icons.check_rounded
                                : Icons.close_rounded,
                            color: _kickHistory[p][i]
                                ? _white
                                : _deepPink,
                            size: 18,
                          ),
                  ),
              ],
            ),
            if (p == 0) _gap(12),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// BOWLING — STANDARD TEN-FRAME SCORE ENGINE
// ─────────────────────────────────────────────────────────────

class _BowlingPlayer {
  final List<List<int>> frames = [
    for (int i = 0; i < 10; i++) <int>[],
  ];

  int _frame = 0;

  bool frameEnded = false;
  bool needsFreshPins = false;

  bool get finished => _frame >= 10;

  int get frameNumber => math.min(10, _frame + 1);

  int get ballNumber {
    if (finished) {
      return 1;
    }

    return frames[_frame].length + 1;
  }

  void roll(int pins) {
    if (finished) {
      return;
    }

    frameEnded = false;
    needsFreshPins = false;

    final frame = frames[_frame];

    frame.add(pins);

    if (_frame < 9) {
      if (pins == 10 || frame.length == 2) {
        _frame++;
        frameEnded = true;
        needsFreshPins = true;
      }

      return;
    }

    // Tenth frame: strike or spare earns bonus throws.

    if (frame.length == 1) {
      needsFreshPins = frame[0] == 10;
      return;
    }

    if (frame.length == 2) {
      if (frame[0] == 10) {
        needsFreshPins = frame[1] == 10;
        return;
      }

      if (frame[0] + frame[1] == 10) {
        needsFreshPins = true;
        return;
      }

      _frame++;
      frameEnded = true;
      return;
    }

    if (frame.length == 3) {
      _frame++;
      frameEnded = true;
      needsFreshPins = true;
    }
  }

  int get score {
    int total = 0;

    final rolls = frames.expand((frame) => frame).toList();

    int index = 0;

    for (int frame = 0; frame < 10; frame++) {
      if (index >= rolls.length) {
        break;
      }

      if (frame == 9) {
        for (int j = index; j < rolls.length; j++) {
          total += rolls[j];
        }

        break;
      }

      final first = rolls[index];

      if (first == 10) {
        total += 10;

        if (index + 1 < rolls.length) {
          total += rolls[index + 1];
        }

        if (index + 2 < rolls.length) {
          total += rolls[index + 2];
        }

        index++;
      } else {
        total += first;

        if (index + 1 >= rolls.length) {
          break;
        }

        final second = rolls[index + 1];

        total += second;

        if (first + second == 10 &&
            index + 2 < rolls.length) {
          total += rolls[index + 2];
        }

        index += 2;
      }
    }

    return total;
  }

  String frameLabel(int index) {
    final frame = frames[index];

    if (frame.isEmpty) {
      return 'ـ';
    }

    final labels = <String>[];

    int available = 10;

    for (final pins in frame) {
      if (available == 10 && pins == 10) {
        labels.add('×');
      } else if (pins == available &&
          available != 10) {
        labels.add('/');
      } else if (pins == 0) {
        labels.add('ـ');
      } else {
        labels.add(_fa(pins));
      }

      available -= pins;

      if (available == 0) {
        available = 10;
      }
    }

    return labels.join(' ');
  }
}

// ─────────────────────────────────────────────────────────────
// BOWLING — ANIMATED LANE
// ─────────────────────────────────────────────────────────────

class _BowlingPainter extends CustomPainter {
  final double aim;
  final double target;
  final double progress;
  final double power;

  final Set<int> standing;
  final Set<int> falling;

  final bool throwing;

  const _BowlingPainter({
    required this.aim,
    required this.target,
    required this.progress,
    required this.power,
    required this.standing,
    required this.falling,
    required this.throwing,
  });

  static const pinLocations = <Offset>[
    Offset(0, 0),
    Offset(-0.2, 0.25),
    Offset(0.2, 0.25),
    Offset(-0.4, 0.50),
    Offset(0, 0.50),
    Offset(0.4, 0.50),
    Offset(-0.6, 0.75),
    Offset(-0.2, 0.75),
    Offset(0.2, 0.75),
    Offset(0.6, 0.75),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final rect = Offset.zero & size;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF44263E),
            Color(0xFF87506A),
            Color(0xFFDC94AD),
          ],
        ).createShader(rect),
    );

    final lane = Path()
      ..moveTo(w * 0.21, h * 0.07)
      ..lineTo(w * 0.79, h * 0.07)
      ..lineTo(w * 0.96, h)
      ..lineTo(w * 0.04, h)
      ..close();

    canvas.drawPath(
      lane,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFF1B991),
            Color(0xFFFFE1BA),
            Color(0xFFFFD4A8),
          ],
        ).createShader(rect),
    );

    canvas.drawPath(
      lane,
      Paint()
        ..color = const Color(0xFFB77476)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5,
    );

    for (int i = 1; i < 10; i++) {
      final ratio = i / 10;

      canvas.drawLine(
        Offset(
          w * (0.21 + ratio * 0.58),
          h * 0.07,
        ),
        Offset(
          w * (0.04 + ratio * 0.92),
          h,
        ),
        Paint()
          ..color = const Color(0x35B57450)
          ..strokeWidth = 1,
      );
    }

    for (int i = -3; i <= 3; i++) {
      final x = w * (0.5 + i * 0.085);
      final y = h * (0.60 + i.abs() * 0.017);

      final arrow = Path()
        ..moveTo(x, y - 7)
        ..lineTo(x - 4, y + 4)
        ..lineTo(x + 4, y + 4)
        ..close();

      canvas.drawPath(
        arrow,
        Paint()..color = const Color(0xFFB67B73),
      );
    }

    final start = Offset(
      w * (0.5 + aim * 0.30),
      h * 0.88,
    );

    final end = Offset(
      w * (0.5 + target * 0.28),
      h * 0.26,
    );

    if (!throwing) {
      final desired = Offset(
        w * (0.5 + aim * 0.28),
        h * 0.26,
      );

      for (int i = 1; i < 12; i++) {
        canvas.drawCircle(
          Offset.lerp(start, desired, i / 12)!,
          2.3,
          Paint()
            ..color = const Color(0xB3D84980),
        );
      }
    }

    final fallProgress =
        ((progress - 0.71) / 0.29)
            .clamp(0.0, 1.0)
            .toDouble();

    for (int i = pinLocations.length - 1;
        i >= 0;
        i--) {
      if (!standing.contains(i)) {
        continue;
      }

      final pin = pinLocations[i];

      final x = w * (0.5 + pin.dx * 0.28);
      final y = h * (0.33 - pin.dy * 0.245);

      final falls = falling.contains(i);

      final direction = pin.dx >= target ? 1 : -1;

      canvas.save();

      canvas.translate(
        x + (falls ? direction * fallProgress * 17 : 0),
        y - (falls ? fallProgress * 10 : 0),
      );

      if (falls) {
        canvas.rotate(
          direction * fallProgress * 1.42,
        );
      }

      _drawPin(
        canvas,
        w * 0.048,
        h * 0.112,
      );

      canvas.restore();
    }

    final t = throwing
        ? Curves.easeIn.transform(
            (progress / 0.83)
                .clamp(0.0, 1.0)
                .toDouble(),
          )
        : 0.0;

    final ball = Offset.lerp(start, end, t)!;

    final radius = w * (0.073 - t * 0.033);

    canvas.drawOval(
      Rect.fromCenter(
        center: ball + Offset(0, radius * 0.77),
        width: radius * 2.1,
        height: radius * 0.65,
      ),
      Paint()..color = const Color(0x35000000),
    );

    canvas.drawCircle(
      ball,
      radius,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-0.4, -0.5),
          colors: [
            Color(0xFFFFA2C4),
            Color(0xFFE14381),
            Color(0xFF8E2454),
          ],
        ).createShader(
          Rect.fromCircle(
            center: ball,
            radius: radius,
          ),
        ),
    );

    canvas.save();

    canvas.translate(ball.dx, ball.dy);
    canvas.rotate(t * math.pi * (3 + power));

    for (final hole in const [
      Offset(-0.27, -0.25),
      Offset(0.22, -0.35),
      Offset(0.02, 0.12),
    ]) {
      canvas.drawCircle(
        Offset(
          hole.dx * radius,
          hole.dy * radius,
        ),
        radius * 0.13,
        Paint()..color = const Color(0xFF722044),
      );
    }

    canvas.restore();
  }

  void _drawPin(
    Canvas canvas,
    double width,
    double height,
  ) {
    final path = Path()
      ..moveTo(-width * 0.38, 0)
      ..quadraticBezierTo(
        -width * 0.70,
        -height * 0.28,
        -width * 0.20,
        -height * 0.58,
      )
      ..lineTo(-width * 0.20, -height * 0.76)
      ..quadraticBezierTo(
        -width * 0.50,
        -height,
        0,
        -height,
      )
      ..quadraticBezierTo(
        width * 0.50,
        -height,
        width * 0.20,
        -height * 0.76,
      )
      ..lineTo(width * 0.20, -height * 0.58)
      ..quadraticBezierTo(
        width * 0.70,
        -height * 0.28,
        width * 0.38,
        0,
      )
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = _white,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFFB77A8D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    canvas.drawLine(
      Offset(-width * 0.22, -height * 0.63),
      Offset(width * 0.22, -height * 0.63),
      Paint()
        ..color = _pink
        ..strokeWidth = height * 0.095,
    );
  }

  @override
  bool shouldRepaint(
    covariant _BowlingPainter oldDelegate,
  ) {
    return true;
  }
}

// ─────────────────────────────────────────────────────────────
// SNAKES AND LADDERS — BOARD
// ─────────────────────────────────────────────────────────────

class _SnakesPainter extends CustomPainter {
  final List<int> positions;
  final Map<int, int> jumps;

  const _SnakesPainter({
    required this.positions,
    required this.jumps,
  });

  Offset _center(int number, double cell) {
    final index = number - 1;
    final row = index ~/ 10;
    final local = index % 10;

    final column = row.isEven
        ? local
        : 9 - local;

    return Offset(
      (column + 0.5) * cell,
      (9 - row + 0.5) * cell,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 10;

    for (int n = 1; n <= 100; n++) {
      final center = _center(n, cell);

      final rect = Rect.fromCenter(
        center: center,
        width: cell,
        height: cell,
      );

      final row = (n - 1) ~/ 10;
      final column = (n - 1) % 10;

      final light = (row + column).isEven;

      canvas.drawRect(
        rect,
        Paint()
          ..color = n == 100
              ? const Color(0xFFFFC3DA)
              : light
                  ? const Color(0xFFFFF5F9)
                  : const Color(0xFFFFE2EE),
      );

      canvas.drawRect(
        rect,
        Paint()
          ..color = const Color(0xFFE9B8CE)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.65,
      );
    }

    for (final entry in jumps.entries) {
      final from = _center(entry.key, cell);
      final to = _center(entry.value, cell);

      if (entry.value > entry.key) {
        _ladder(canvas, from, to, cell);
      } else {
        _snake(canvas, from, to, cell);
      }
    }

    for (int n = 1; n <= 100; n++) {
      final center = _center(n, cell);

      final painter = TextPainter(
        text: TextSpan(
          text: _fa(n),
          style: TextStyle(
            fontFamily: _font,
            color: _ink,
            fontWeight: FontWeight.w800,
            fontSize: cell * 0.30,
            shadows: const [
              Shadow(
                color: Colors.white,
                blurRadius: 2,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: cell * 0.95);

      painter.paint(
        canvas,
        Offset(
          center.dx - cell * 0.43,
          center.dy - cell * 0.45,
        ),
      );
    }

    for (int i = 0; i < positions.length; i++) {
      if (positions[i] == 0) {
        continue;
      }

      final center = _center(positions[i], cell);

      final same = positions[0] == positions[1];

      final offset = Offset(
        same
            ? (i == 0 ? -cell * 0.18 : cell * 0.18)
            : cell * 0.10,
        cell * 0.15,
      );

      final point = center + offset;

      canvas.drawCircle(
        point,
        cell * 0.245,
        Paint()..color = _white,
      );

      canvas.drawCircle(
        point,
        cell * 0.20,
        Paint()
          ..color = i == 0
              ? const Color(0xFFE42A73)
              : const Color(0xFF74416D),
      );

      canvas.drawCircle(
        point - Offset(cell * 0.045, cell * 0.06),
        cell * 0.052,
        Paint()..color = _white,
      );
    }
  }

  void _ladder(
    Canvas canvas,
    Offset from,
    Offset to,
    double cell,
  ) {
    final delta = to - from;
    final length = delta.distance;

    final unit = delta / length;

    final side = Offset(-unit.dy, unit.dx) *
        (cell * 0.115);

    final paint = Paint()
      ..color = const Color(0xCEB67743)
      ..strokeWidth = cell * 0.055
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(from + side, to + side, paint);
    canvas.drawLine(from - side, to - side, paint);

    final count = math.max(
      3,
      (length / (cell * 0.36)).round(),
    );

    for (int i = 1; i < count; i++) {
      final middle = Offset.lerp(
        from,
        to,
        i / count,
      )!;

      canvas.drawLine(
        middle - side,
        middle + side,
        paint,
      );
    }
  }

  void _snake(
    Canvas canvas,
    Offset from,
    Offset to,
    double cell,
  ) {
    final delta = to - from;

    final normal = Offset(
      -delta.dy,
      delta.dx,
    ) / delta.distance;

    final middle = Offset.lerp(from, to, 0.5)!;

    final path = Path()
      ..moveTo(from.dx, from.dy)
      ..quadraticBezierTo(
        from.dx + delta.dx * 0.25 +
            normal.dx * cell * 0.65,
        from.dy + delta.dy * 0.25 +
            normal.dy * cell * 0.65,
        middle.dx,
        middle.dy,
      )
      ..quadraticBezierTo(
        from.dx + delta.dx * 0.75 -
            normal.dx * cell * 0.65,
        from.dy + delta.dy * 0.75 -
            normal.dy * cell * 0.65,
        to.dx,
        to.dy,
      );

    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xC66BA47D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = cell * 0.15
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(
      from,
      cell * 0.18,
      Paint()..color = const Color(0xFF629873),
    );

    for (final side in [-1, 1]) {
      final eye = from +
          Offset(
            side * cell * 0.065,
            -cell * 0.04,
          );

      canvas.drawCircle(
        eye,
        cell * 0.043,
        Paint()..color = _white,
      );

      canvas.drawCircle(
        eye,
        cell * 0.02,
        Paint()..color = _ink,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _SnakesPainter oldDelegate,
  ) {
    return oldDelegate.positions[0] != positions[0] ||
        oldDelegate.positions[1] != positions[1];
  }
}

// ─────────────────────────────────────────────────────────────
// DICE
// ─────────────────────────────────────────────────────────────

class _DicePainter extends CustomPainter {
  final int value;

  const _DicePainter(this.value);

  static const _dots = <int, List<int>>{
    1: [4],
    2: [0, 8],
    3: [0, 4, 8],
    4: [0, 2, 6, 8],
    5: [0, 2, 4, 6, 8],
    6: [0, 2, 3, 5, 6, 8],
  };

  @override
  void paint(Canvas canvas, Size size) {
    for (final index in _dots[value]!) {
      final row = index ~/ 3;
      final col = index % 3;

      final x = size.width * (0.18 + col * 0.32);
      final y = size.height * (0.18 + row * 0.32);

      canvas.drawCircle(
        Offset(x, y),
        size.width * 0.081,
        Paint()..color = _deepPink,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _DicePainter oldDelegate,
  ) {
    return oldDelegate.value != value;
  }
}

// ─────────────────────────────────────────────────────────────
// PENALTY FOOTBALL — ANIMATED SCENE
// ─────────────────────────────────────────────────────────────

class _PenaltyPainter extends CustomPainter {
  final double progress;
  final int? shot;
  final int? save;

  const _PenaltyPainter({
    required this.progress,
    required this.shot,
    required this.save,
  });

  double _direction(int? value) {
    if (value == 0) {
      return -1;
    }

    if (value == 2) {
      return 1;
    }

    return 0;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bounds = Offset.zero & size;

    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF553A66),
            Color(0xFFA85B83),
            Color(0xFFFFB8CE),
          ],
        ).createShader(bounds),
    );

    // Stadium lights.
    for (int side = 0; side < 2; side++) {
      final start = side == 0 ? w * 0.12 : w * 0.76;

      for (int i = 0; i < 4; i++) {
        canvas.drawCircle(
          Offset(
            start + i * w * 0.04,
            h * 0.055,
          ),
          w * 0.012,
          Paint()..color = const Color(0xFFFFF5D9),
        );
      }
    }

    // Crowd.
    for (int row = 0; row < 4; row++) {
      for (int i = 0; i < 24; i++) {
        final colors = [
          const Color(0xFFFFA6C8),
          const Color(0xFFFFE7F0),
          const Color(0xFFC47CA0),
          const Color(0xFFEDE1FF),
        ];

        canvas.drawCircle(
          Offset(
            w * ((i + 0.5) / 24),
            h * (0.12 + row * 0.034),
          ),
          w * 0.012,
          Paint()
            ..color = colors[(i + row) % colors.length],
        );
      }
    }

    // Grass.
    final grass = Rect.fromLTWH(
      0,
      h * 0.26,
      w,
      h * 0.74,
    );

    canvas.drawRect(
      grass,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF73AC83),
            Color(0xFF3B855D),
          ],
        ).createShader(grass),
    );

    for (int i = 0; i < 7; i++) {
      if (i.isEven) {
        canvas.drawRect(
          Rect.fromLTWH(
            0,
            h * (0.26 + i * 0.106),
            w,
            h * 0.106,
          ),
          Paint()..color = const Color(0x0FFFFFFF),
        );
      }
    }

    final fieldLine = Paint()
      ..color = const Color(0xD9FFFFFF)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final penaltyBox = Path()
      ..moveTo(w * 0.20, h * 0.48)
      ..lineTo(w * 0.025, h * 0.83)
      ..lineTo(w * 0.975, h * 0.83)
      ..lineTo(w * 0.80, h * 0.48);

    canvas.drawPath(penaltyBox, fieldLine);

    final goal = Rect.fromLTRB(
      w * 0.11,
      h * 0.19,
      w * 0.89,
      h * 0.51,
    );

    canvas.drawRect(
      goal,
      Paint()..color = const Color(0x42513555),
    );

    final net = Paint()
      ..color = const Color(0x86FFFFFF)
      ..strokeWidth = 0.85;

    for (int i = 0; i <= 16; i++) {
      final x = goal.left + goal.width * i / 16;

      canvas.drawLine(
        Offset(x, goal.top),
        Offset(x, goal.bottom),
        net,
      );
    }

    for (int i = 0; i <= 7; i++) {
      final y = goal.top + goal.height * i / 7;

      canvas.drawLine(
        Offset(goal.left, y),
        Offset(goal.right, y),
        net,
      );
    }

    final post = Paint()
      ..color = _white
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.018;

    canvas.drawLine(
      goal.topLeft,
      goal.bottomLeft,
      post,
    );

    canvas.drawLine(
      goal.topRight,
      goal.bottomRight,
      post,
    );

    canvas.drawLine(
      goal.topLeft,
      goal.topRight,
      post,
    );

    // Goalkeeper.
    final keeperDirection = _direction(save);

    final dive = Curves.easeOutCubic.transform(
      (progress / 0.78)
          .clamp(0.0, 1.0)
          .toDouble(),
    );

    final keeper = Offset(
      w * (0.5 + keeperDirection * 0.245 * dive),
      h * (0.395 - 0.045 * dive),
    );

    canvas.save();

    canvas.translate(keeper.dx, keeper.dy);

    canvas.rotate(
      keeperDirection * dive * 0.92,
    );

    _drawKeeper(canvas, w);

    canvas.restore();

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.89),
        width: w * 0.105,
        height: h * 0.023,
      ),
      Paint()..color = const Color(0x48000000),
    );

    final shooterDirection = _direction(shot);

    final start = Offset(
      w * 0.5,
      h * 0.84,
    );

    final end = Offset(
      w * (0.5 + shooterDirection * 0.255),
      h * 0.332,
    );

    final t = Curves.easeOut.transform(progress);

    Offset ball = Offset.lerp(start, end, t)!;

    ball = ball.translate(
      0,
      -math.sin(t * math.pi) * h * 0.10,
    );

    if (shot != null &&
        shot == save &&
        progress > 0.78) {
      final bounce = (progress - 0.78) / 0.22;

      ball = Offset.lerp(
        end,
        Offset(
          end.dx - shooterDirection * w * 0.10,
          h * 0.58,
        ),
        bounce,
      )!;
    }

    final radius = w * (0.057 - t * 0.027);

    _drawFootball(
      canvas,
      ball,
      radius,
      t * math.pi * 4,
    );
  }

  void _drawKeeper(Canvas canvas, double width) {
    final line = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = width * 0.032
      ..color = const Color(0xFFFFD0A8);

    // Legs.
    canvas.drawLine(
      Offset(-width * 0.018, width * 0.032),
      Offset(-width * 0.041, width * 0.089),
      Paint()
        ..color = const Color(0xFF44263E)
        ..strokeWidth = width * 0.027
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      Offset(width * 0.018, width * 0.032),
      Offset(width * 0.041, width * 0.089),
      Paint()
        ..color = const Color(0xFF44263E)
        ..strokeWidth = width * 0.027
        ..strokeCap = StrokeCap.round,
    );

    // Arms.
    for (final side in [-1, 1]) {
      canvas.drawLine(
        Offset(side * width * 0.027, -width * 0.024),
        Offset(side * width * 0.092, -width * 0.067),
        line,
      );

      canvas.drawCircle(
        Offset(side * width * 0.092, -width * 0.067),
        width * 0.02,
        Paint()..color = _white,
      );
    }

    // Jersey.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset.zero,
          width: width * 0.083,
          height: width * 0.10,
        ),
        Radius.circular(width * 0.018),
      ),
      Paint()..color = const Color(0xFFF04F94),
    );

    // Head.
    canvas.drawCircle(
      Offset(0, -width * 0.077),
      width * 0.033,
      Paint()..color = const Color(0xFFFFD0A8),
    );

    canvas.drawArc(
      Rect.fromCircle(
        center: Offset(0, -width * 0.082),
        radius: width * 0.033,
      ),
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFF513442),
    );
  }

  void _drawFootball(
    Canvas canvas,
    Offset center,
    double radius,
    double rotation,
  ) {
    canvas.save();

    canvas.translate(center.dx, center.dy);
    canvas.rotate(rotation);

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()..color = _white,
    );

    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..color = _ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    final middle = Path();

    for (int i = 0; i < 5; i++) {
      final angle =
          -math.pi / 2 + i * math.pi * 2 / 5;

      final point = Offset(
        math.cos(angle) * radius * 0.39,
        math.sin(angle) * radius * 0.39,
      );

      if (i == 0) {
        middle.moveTo(point.dx, point.dy);
      } else {
        middle.lineTo(point.dx, point.dy);
      }

      canvas.drawLine(
        point,
        Offset(
          math.cos(angle) * radius * 0.92,
          math.sin(angle) * radius * 0.92,
        ),
        Paint()
          ..color = _ink
          ..strokeWidth = 1,
      );

      canvas.drawCircle(
        Offset(
          math.cos(angle) * radius * 0.83,
          math.sin(angle) * radius * 0.83,
        ),
        radius * 0.15,
        Paint()..color = _ink,
      );
    }

    middle.close();

    canvas.drawPath(
      middle,
      Paint()..color = _ink,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(
    covariant _PenaltyPainter oldDelegate,
  ) {
    return oldDelegate.progress != progress ||
        oldDelegate.shot != shot ||
        oldDelegate.save != save;
  }
}
