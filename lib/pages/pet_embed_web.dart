import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool _registered = false;
web.HTMLIFrameElement? _iframe;
VoidCallback? _onBack;

void _register() {
  if (_registered) return;
  _registered = true;
  ui_web.platformViewRegistry.registerViewFactory('lavik-pet', (int viewId) {
    final iframe = _iframe = web.HTMLIFrameElement()
      ..src = 'assets/assets/pet3d-poki-final4.html'
      ..style.border = 'none'
      ..style.width = '100%'
      ..style.height = '100%';
    return iframe;
  });
  web.window.addEventListener(
    'message',
    (web.Event event) {
      final data = (event as web.MessageEvent).data;
      if (data != null && data.toString() == 'lavik-pet-back') {
        _onBack?.call();
      }
    }.toJS,
  );
}

Widget buildPetEmbed(VoidCallback onBack,
    {bool hidden = false, bool covered = false}) {
  _register();
  _onBack = onBack;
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
      child: const HtmlElementView(viewType: 'lavik-pet'),
    ),
  );
}
