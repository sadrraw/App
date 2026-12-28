import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class _PetEmbed extends StatefulWidget {
  const _PetEmbed({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_PetEmbed> createState() => _PetEmbedState();
}

class _PetEmbedState extends State<_PetEmbed> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.white)
    ..addJavaScriptChannel(
      'LavikBack',
      onMessageReceived: (_) => widget.onBack(),
    )
    ..loadFlutterAsset('assets/pet3d-poki-final3.html');

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}

Widget buildPetEmbed(VoidCallback onBack) => _PetEmbed(onBack: onBack);
