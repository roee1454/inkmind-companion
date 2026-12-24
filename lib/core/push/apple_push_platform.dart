import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../config/firebase_config.dart';
import 'push_platform.dart';

// Firebase now prefers installation ids to registration tokens; the server stores and sends to tokens.
// ignore_for_file: deprecated_member_use

/// Pushes on the iPhone: Firebase hands the server's message to Apple, and iOS shows it. While the app is open on screen
/// nothing is shown, as on Android: its own lists and badges already change.
///
/// Firebase's "auto init" is off in Info.plist, so nothing is registered before [fcmToken] turns it on. Firebase remembers
/// that across launches, so it also tells whether this phone still has a token to remove.
class ApplePushPlatform implements PushPlatform {
  ApplePushPlatform({this._start = _startFirebase, Stream<RemoteMessage>? taps, this.apnsWait = const Duration(seconds: 10)})
    : _taps = taps ?? FirebaseMessaging.onMessageOpenedApp;

  final Future<FirebaseMessaging> Function() _start;
  final Stream<RemoteMessage> _taps;

  /// How long Apple gets to answer with the phone's own token. A later one comes through [renewedFcmTokens].
  final Duration apnsWait;

  late final Future<FirebaseMessaging> _messaging = _start();
  Future<void> _last = Future.value();
  bool _removalFailed = false;

  static Future<FirebaseMessaging> _startFirebase() async {
    const config = FirebaseConfig.fromEnvironment;
    await Firebase.initializeApp(
      options: FirebaseOptions(appId: config.appId, apiKey: config.apiKey, projectId: config.projectId, messagingSenderId: config.senderId),
    );
    return FirebaseMessaging.instance;
  }

  @override
  bool get supportsWebPush => false;

  @override
  Future<WebPushSubscription?> subscribe(String vapidPublicKey) async => null;

  @override
  bool get supportsFcm => true;

  @override
  Future<String?> fcmToken() => _inTurn(() async {
    final messaging = await _messaging;
    // The last sign-out was offline: its token must be gone before the next person gets one.
    if (_removalFailed) await _remove(messaging);
    await messaging.setAutoInitEnabled(true);
    return await _hasApnsToken(messaging) ? await messaging.getToken() : null;
  });

  @override
  Stream<String> get renewedFcmTokens => Stream.fromFuture(_messaging).asyncExpand((messaging) => messaging.onTokenRefresh);

  /// Does not wait for the network. A removal that fails is tried again before the next token, and when the app starts
  /// signed out.
  @override
  Future<void> unsubscribe() async {
    unawaited(
      _inTurn(() async {
        final messaging = await _messaging;
        if (messaging.isAutoInitEnabled) await _remove(messaging);
      }).catchError((Object error) => debugPrint('removing the push token failed: $error')),
    );
  }

  Future<void> _remove(FirebaseMessaging messaging) async {
    _removalFailed = true;
    // Firebase refuses to delete before Apple has answered.
    await _hasApnsToken(messaging);
    await messaging.deleteToken();
    await messaging.setAutoInitEnabled(false);
    _removalFailed = false;
  }

  /// One after the other, so a sign-out during a slow registration still ends with no token.
  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _last.then((_) => work());
    _last = result.then((_) {}, onError: (Object _) {});
    return result;
  }

  Future<bool> _hasApnsToken(FirebaseMessaging messaging) async {
    const step = Duration(milliseconds: 250);
    for (var waited = Duration.zero; ; waited += step) {
      if (await messaging.getAPNSToken() != null) return true;
      if (waited >= apnsWait) return false;
      await Future<void>.delayed(step);
    }
  }

  /// Taps while the app was in the background, and first the one that opened it when it was closed.
  @override
  Stream<String> get openedLinks {
    StreamSubscription<RemoteMessage>? taps;
    late final StreamController<String> links;
    links = StreamController<String>(
      onListen: () {
        // Before Firebase starts: what iOS reported meanwhile is handed over once and only to who listens.
        taps = _taps.listen((message) => links.add(_linkOf(message)));
        unawaited(_launchMessage().then((message) => message == null ? null : links.add(_linkOf(message))));
      },
      onCancel: () => taps?.cancel(),
    );
    return links.stream;
  }

  Future<RemoteMessage?> _launchMessage() async {
    try {
      return await (await _messaging).getInitialMessage();
    } on Object catch (error, stack) {
      debugPrint('push: Firebase did not start: $error\n$stack');
      return null;
    }
  }

  String _linkOf(RemoteMessage message) {
    final link = message.data['url'];
    return link is String && link.isNotEmpty ? link : '/notifications';
  }

  /// Asked of the system, not known at once: it comes first in [openedLinks].
  @override
  String? get launchLink => null;
}
