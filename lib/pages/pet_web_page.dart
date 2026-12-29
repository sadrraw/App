import 'package:flutter/material.dart';

import 'pet_embed_stub.dart'
    if (dart.library.js_interop) 'pet_embed_web.dart'
    if (dart.library.io) 'pet_embed_io.dart';

/// «پت مشترک» — the Pokipet HTML game embedded inside the app shell.
/// The bottom navigation stays visible; the game's own back button and the
/// phone back button both return through [onBack].
class PetWebPage extends StatelessWidget {
  const PetWebPage(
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
      child: buildPetEmbed(onBack,
          hidden: hidden, covered: covered, onKeyboardInset: onKeyboardInset),
    );
  }
}
