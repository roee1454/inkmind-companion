import 'dart:js_interop';

import 'package:web/web.dart' as web;

int _lastPop = -1000000;
bool _listening = false;

/// True for a moment after the browser itself stepped through its history (back or forward button, the edge swipe of
/// iOS Safari or of an installed web app). The browser has already animated that step, so the app must not animate it a
/// second time; that doubled movement was the glitch on back.
bool browserHistoryMoving() {
  if (!_listening) {
    _listening = true;
    void onPop(web.Event _) => _lastPop = DateTime.now().millisecondsSinceEpoch;
    web.window.addEventListener('popstate', onPop.toJS);
  }
  return DateTime.now().millisecondsSinceEpoch - _lastPop < 800;
}
