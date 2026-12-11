import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pwa_install_stub.dart' if (dart.library.js_interop) 'pwa_install_web.dart' as impl;

/// What the app can offer for installing itself on the home screen.
enum InstallOffer {
  /// Nothing: already installed, not on a phone browser, snoozed, or not the web.
  none,

  /// Chromium on Android: the browser's own install dialog, opened from a button.
  native,

  /// iOS Safari has no install API: show the Share → Add to Home Screen steps.
  iosSteps,
}

/// Install-to-home-screen support of the web app. A seam so tests need no browser.
abstract interface class PwaInstall {
  InstallOffer get offer;

  /// Fires when [offer] may have changed (the browser announced the install prompt, or the app was installed).
  Stream<void> get changes;

  /// Opens the browser's install dialog. True when the user accepted.
  Future<bool> install();

  /// Do not offer again for [duration] ("not now").
  void snooze(Duration duration);
}

final pwaInstallProvider = Provider<PwaInstall>((ref) => impl.createPwaInstall());
