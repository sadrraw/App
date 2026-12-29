import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

bool _registered = false;
web.HTMLIFrameElement? _iframe;
VoidCallback? _onBack;
ValueChanged<double>? _onKeyboardInset;

// Some phone browsers (Samsung Browser) shrink the layout viewport when
// the keyboard opens, which lifts the app bottom navigation above the
// keyboard. Measure that shrink at the top window: full height seen so
// far minus current height. Browsers that overlay the keyboard report
// ~0 here and the iframe lifts its own chat panel instead.
double _fullH = 0;
double _fullW = 0;
void _measureKeyboard() {
  final w = web.window.innerWidth.toDouble();
  final h = web.window.innerHeight.toDouble();
  if (w != _fullW) { _fullW = w; _fullH = h; }
  if (h > _fullH) _fullH = h;
  final kb = _fullH - h;
  _onKeyboardInset?.call(kb > 100 ? kb : 0);
}
void _watchKeyboard() {
  _fullW = web.window.innerWidth.toDouble();
  _fullH = web.window.innerHeight.toDouble();
  web.window.addEventListener('resize', ((web.Event e) => _measureKeyboard()).toJS);
  web.window.visualViewport?.addEventListener(
      'resize', ((web.Event e) => _measureKeyboard()).toJS);
}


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
  _watchKeyboard();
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
      child: const HtmlElementView(viewType: 'lavik-pet'),
    ),
  );
}
