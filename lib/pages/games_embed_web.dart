import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool _registered = false;
VoidCallback? _onBack;

void _register() {
  if (_registered) return;
  _registered = true;
  ui_web.platformViewRegistry.registerViewFactory('lavik-games', (int viewId) {
    final iframe = web.HTMLIFrameElement()
      ..src = 'assets/assets/games3d.html'
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%';
    return iframe;
  });
  web.window.addEventListener(
    'message',
    (web.Event event) {
      final data = (event as web.MessageEvent).data;
      if (data != null && data.toString().contains('lavik-back')) {
        _onBack?.call();
      }
    }.toJS,
  );
}

Widget buildGamesEmbed(VoidCallback onBack) {
  _register();
  _onBack = onBack;
  return const HtmlElementView(viewType: 'lavik-games');
}
