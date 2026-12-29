import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool _registered = false;
web.HTMLIFrameElement? _iframe;
VoidCallback? _onBack;
ValueChanged<double>? _onKeyboardInset;

void _register() {
  if (_registered) return;
  _registered = true;
  ui_web.platformViewRegistry.registerViewFactory('lavik-games', (int viewId) {
    final iframe = _iframe = web.HTMLIFrameElement()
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
      final text = data?.toString() ?? '';
      if (text.contains('lavik-back')) {
        _onBack?.call();
      } else if (text.startsWith('lavik-kb:')) {
        _onKeyboardInset?.call(double.tryParse(text.substring(9)) ?? 0);
      }
    }.toJS,
  );
}

Widget buildGamesEmbed(VoidCallback onBack,
    {bool hidden = false,
    bool covered = false,
    ValueChanged<double>? onKeyboardInset}) {
  _register();
  _onBack = onBack;
  _onKeyboardInset = onKeyboardInset;
  // covered (features sheet open): stay visible behind the sheet like
  // every other section, only stop taking taps.
  _iframe?.style.visibility = hidden ? 'hidden' : 'visible';
  _iframe?.style.pointerEvents = (hidden || covered) ? 'none' : 'auto';
  return IgnorePointer(
    ignoring: hidden || covered,
    child: Visibility(
      visible: !hidden,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      child: const HtmlElementView(viewType: 'lavik-games'),
    ),
  );
}
