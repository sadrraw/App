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

Widget buildPetEmbed(VoidCallback onBack, {bool hidden = false}) {
  _register();
  _onBack = onBack;
  _iframe?.style.visibility = hidden ? 'hidden' : 'visible';
  _iframe?.style.pointerEvents = hidden ? 'none' : 'auto';
  // The platform-view wrapper elements can still swallow taps meant for
  // the امکانات sheet above; disable them too while hidden.
  web.Element? el = _iframe?.parentElement;
  for (var i = 0; i < 4 && el != null; i++) {
    (el as web.HTMLElement).style.pointerEvents = hidden ? 'none' : 'auto';
    (el as web.HTMLElement).style.visibility = hidden ? 'hidden' : 'visible';
    el = el.parentElement;
  }
  return const HtmlElementView(viewType: 'lavik-pet');
}
