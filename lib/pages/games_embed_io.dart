import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

class _GamesEmbed extends StatefulWidget {
  const _GamesEmbed(
      {required this.onBack, this.hidden = false, this.covered = false});

  final VoidCallback onBack;
  final bool hidden;
  final bool covered;

  @override
  State<_GamesEmbed> createState() => _GamesEmbedState();
}

class _GamesEmbedState extends State<_GamesEmbed> {
  late final WebViewController _controller = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0xFFFDF1F5))
    ..addJavaScriptChannel(
      'LavikBack',
      onMessageReceived: (_) => widget.onBack(),
    )
    ..loadFlutterAsset('assets/games3d.html');

  @override
  Widget build(BuildContext context) {
    if (WebViewPlatform.instance == null) return const SizedBox.expand();
    return Visibility(
        visible: !widget.hidden,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: IgnorePointer(
            ignoring: widget.covered,
            child: WebViewWidget(controller: _controller)));
  }
}

Widget buildGamesEmbed(VoidCallback onBack,
        {bool hidden = false,
        bool covered = false,
        ValueChanged<double>? onKeyboardInset}) =>
    _GamesEmbed(onBack: onBack, hidden: hidden, covered: covered);
