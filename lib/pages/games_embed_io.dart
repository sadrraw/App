import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class _GamesEmbed extends StatefulWidget {
  const _GamesEmbed({required this.onBack});

  final VoidCallback onBack;

  @override
  State<_GamesEmbed> createState() => _GamesEmbedState();
}

class _GamesEmbedState extends State<_GamesEmbed> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(Colors.white)
    ..addJavaScriptChannel(
      'LavikBack',
      onMessageReceived: (_) => widget.onBack(),
    )
    ..loadFlutterAsset('assets/games3d.html');

  @override
  Widget build(BuildContext context) {
    return WebViewWidget(controller: _controller);
  }
}

Widget buildGamesEmbed(VoidCallback onBack) => _GamesEmbed(onBack: onBack);
