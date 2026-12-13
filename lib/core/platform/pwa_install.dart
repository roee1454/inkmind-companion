import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'pwa_install_stub.dart' if (dart.library.js_interop) 'pwa_install_web.dart' as impl;

/// What the app can offer for installing itself on the home screen.
enum InstallOffer {
  /// Nothing: already installed, snoozed, not the web, or a browser that cannot install.
  none,

  /// The browser's own install dialog, opened from a button (Chromium on Android and on desktop).
  native,

  /// No install API here: show the steps (iOS Safari, Android without the prompt, Safari on a Mac).
  manual,
}

enum InstallPlatform { ios, android, desktop }

enum InstallBrowser { safari, chromium, other }

/// What the user agent says about where the app runs.
class InstallEnvironment {
  const InstallEnvironment({required this.platform, required this.browser, required this.iosOtherBrowser, required this.canPromptNative});

  final InstallPlatform platform;
  final InstallBrowser browser;

  /// iOS Chrome / Firefox / Edge or an in-app browser: they cannot add to the home screen the way Safari does.
  final bool iosOtherBrowser;

  /// The browser announced its install prompt and the app holds it.
  final bool canPromptNative;

  /// What to offer, before "installed" and "snoozed" are taken into account.
  InstallOffer get offer {
    if (canPromptNative) return InstallOffer.native;
    return switch (platform) {
      InstallPlatform.ios => iosOtherBrowser ? InstallOffer.none : InstallOffer.manual,
      InstallPlatform.android => InstallOffer.manual,
      InstallPlatform.desktop => browser == InstallBrowser.safari ? InstallOffer.manual : InstallOffer.none,
    };
  }
}

/// Pure so it can be tested without a browser.
InstallEnvironment classifyInstallEnvironment({required String userAgent, required int maxTouchPoints, required bool hasPrompt}) {
  final ua = userAgent;
  final ios = RegExp(r'iPhone|iPad|iPod').hasMatch(ua) ||
      // iPadOS reports itself as a Mac.
      (ua.contains('Macintosh') && maxTouchPoints > 1);
  final android = !ios && ua.contains('Android');
  final platform = ios ? InstallPlatform.ios : (android ? InstallPlatform.android : InstallPlatform.desktop);
  final iosOther = ios && RegExp(r'CriOS|FxiOS|EdgiOS|OPiOS|FBAN|FBAV|Instagram').hasMatch(ua);
  final chromium = !ios && RegExp(r'Chrome/|Chromium/|Edg/|EdgA/|OPR/|SamsungBrowser/').hasMatch(ua);
  final safari = ua.contains('Safari/') && !chromium && !RegExp(r'Firefox|FxiOS|CriOS|EdgiOS|Android').hasMatch(ua);
  return InstallEnvironment(
    platform: platform,
    browser: chromium ? InstallBrowser.chromium : (safari ? InstallBrowser.safari : InstallBrowser.other),
    iosOtherBrowser: iosOther,
    canPromptNative: hasPrompt,
  );
}

/// Install-to-home-screen support of the web app. A seam so tests need no browser.
abstract interface class PwaInstall {
  InstallOffer get offer;

  InstallPlatform get platform;

  InstallBrowser get browser;

  /// True when the browser's install prompt is held and [install] can open it.
  bool get canPromptNative;

  /// Fires when [offer] may have changed (the browser announced the install prompt, or the app was installed).
  Stream<void> get changes;

  /// Opens the browser's install dialog. True when the user accepted.
  Future<bool> install();

  /// Do not offer again for [duration] ("not now").
  void snooze(Duration duration);
}

final pwaInstallProvider = Provider<PwaInstall>((ref) => impl.createPwaInstall());
