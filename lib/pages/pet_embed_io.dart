import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class _PetEmbed extends StatefulWidget {
  const _PetEmbed({required this.onBack, this.hidden = false});

  final VoidCallback onBack;
  final bool hidden;

  @override
  State<_PetEmbed> createState() => _PetEmbedState();
}

class _PetEmbedState extends State<_PetEmbed> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0xFFFDF1F5))
    ..addJavaScriptChannel(
      'LavikBack',
      onMessageReceived: (_) => widget.onBack(),
    )
    ..loadFlutterAsset('assets/pet3d-poki-final4.html');

  @override
  Widget build(BuildContext context) {
    if (WebViewPlatform.instance == null) return const SizedBox.expand();
    return Visibility(visible: !widget.hidden, maintainState: true, maintainAnimation: true, maintainSize: true, child: WebViewWidget(controller: _controller));
  }
}

Widget buildPetEmbed(VoidCallback onBack, {bool hidden = false}) => _PetEmbed(onBack: onBack, hidden: hidden);
