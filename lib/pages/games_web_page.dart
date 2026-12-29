import 'package:flutter/material.dart';

import 'games_embed_stub.dart'
    if (dart.library.js_interop) 'games_embed_web.dart'
    if (dart.library.io) 'games_embed_io.dart';

/// «بازی دونفره» — the 3D HTML games embedded inside the app shell.
class GamesWebPage extends StatelessWidget {
  const GamesWebPage(
      {super.key,
      required this.onBack,
      this.hidden = false,
      this.covered = false,
      this.onKeyboardInset});

  final VoidCallback onBack;
  final bool hidden;
  final bool covered;
  final ValueChanged<double>? onKeyboardInset;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
        color: const Color(0xFFFDF1F5),
        child: buildGamesEmbed(onBack,
            hidden: hidden,
            covered: covered,
            onKeyboardInset: onKeyboardInset));
  }
}
