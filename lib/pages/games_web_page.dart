import 'package:flutter/material.dart';

import 'games_embed_stub.dart'
    if (dart.library.js_interop) 'games_embed_web.dart'
    if (dart.library.io) 'games_embed_io.dart';

/// «بازی دونفره» — the 3D HTML games embedded inside the app shell.
class GamesWebPage extends StatelessWidget {
  const GamesWebPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(color: Colors.white, child: buildGamesEmbed(onBack));
  }
}
