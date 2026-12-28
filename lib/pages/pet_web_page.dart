import 'package:flutter/material.dart';

import 'pet_embed_stub.dart'
    if (dart.library.js_interop) 'pet_embed_web.dart'
    if (dart.library.io) 'pet_embed_io.dart';

/// «پت مشترک» — the Pokipet HTML game embedded inside the app shell.
/// The bottom navigation stays visible; the game's own back button and the
/// phone back button both return through [onBack].
class PetWebPage extends StatelessWidget {
  const PetWebPage({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: buildPetEmbed(onBack),
    );
  }
}
