import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'pwa_install.dart';

PwaInstall createPwaInstall() => _WebPwaInstall();

// index.html catches `beforeinstallprompt` before Flutter starts and keeps it here.
@JS('__pwaPrompt')
external JSAny? get _prompt;

@JS('__pwaInstall')
external JSPromise<JSString> _runInstall();

const _snoozeKey = 'pwa_install_snooze_until';

class _WebPwaInstall implements PwaInstall {
  _WebPwaInstall() {
    void notify(web.Event _) => _changes.add(null);
    web.window.addEventListener('pwa-install-available', notify.toJS);
    web.window.addEventListener('appinstalled', notify.toJS);
  }

  final _changes = StreamController<void>.broadcast();

  @override
  Stream<void> get changes => _changes.stream;

  bool get _installed {
    if (web.window.matchMedia('(display-mode: standalone)').matches) return true;
    final standalone = (web.window.navigator as JSObject).getProperty<JSAny?>('standalone'.toJS);
    return standalone.dartify() == true;
  }

  String get _ua => web.window.navigator.userAgent;

  bool get _ios =>
      RegExp(r'iPhone|iPad|iPod').hasMatch(_ua) ||
      // iPadOS reports itself as a Mac.
      (_ua.contains('Macintosh') && web.window.navigator.maxTouchPoints > 1);

  bool get _androidPhone => _ua.contains('Android') && _ua.contains('Mobile');

  bool get _snoozed {
    final until = int.tryParse(web.window.localStorage.getItem(_snoozeKey) ?? '');
    return until != null && DateTime.now().millisecondsSinceEpoch < until;
  }

  @override
  InstallOffer get offer {
    if (_installed || _snoozed) return InstallOffer.none;
    if (_prompt != null && _androidPhone) return InstallOffer.native;
    // Other iOS browsers (Chrome, Firefox) cannot add to the home screen the same way, and in-app browsers cannot at all.
    if (_ios && !RegExp(r'CriOS|FxiOS|EdgiOS|FBAN|FBAV|Instagram').hasMatch(_ua)) return InstallOffer.iosSteps;
    return InstallOffer.none;
  }

  @override
  Future<bool> install() async {
    if (_prompt == null) return false;
    final outcome = (await _runInstall().toDart).toDart;
    _changes.add(null);
    return outcome == 'accepted';
  }

  @override
  void snooze(Duration duration) {
    web.window.localStorage.setItem(_snoozeKey, '${DateTime.now().add(duration).millisecondsSinceEpoch}');
    _changes.add(null);
  }
}
