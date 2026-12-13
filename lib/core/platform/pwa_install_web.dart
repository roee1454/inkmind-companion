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

  InstallEnvironment get _env => classifyInstallEnvironment(
    userAgent: web.window.navigator.userAgent,
    maxTouchPoints: web.window.navigator.maxTouchPoints,
    hasPrompt: _prompt != null,
  );

  bool get _snoozed {
    final until = int.tryParse(web.window.localStorage.getItem(_snoozeKey) ?? '');
    return until != null && DateTime.now().millisecondsSinceEpoch < until;
  }

  @override
  InstallOffer get offer => _installed || _snoozed ? InstallOffer.none : _env.offer;

  @override
  InstallPlatform get platform => _env.platform;

  @override
  InstallBrowser get browser => _env.browser;

  @override
  bool get canPromptNative => _prompt != null;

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
