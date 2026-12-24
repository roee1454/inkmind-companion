import 'dart:async';
import 'dart:io';

import 'package:companion/core/push/apple_push_platform.dart';
import 'package:companion/core/push/apple_push_support.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_test/flutter_test.dart';

/// Firebase on a phone, as the plugin behaves on iOS: no token and no removal before Apple has answered.
class _FakeMessaging extends Fake implements FirebaseMessaging {
  _FakeMessaging({this.apns = 'apns', this.autoInit = false, this.launch});

  String? apns;
  bool autoInit;
  RemoteMessage? launch;
  bool offline = false;
  final calls = <String>[];
  final refreshed = StreamController<String>.broadcast();

  @override
  bool get isAutoInitEnabled => autoInit;
  @override
  Future<void> setAutoInitEnabled(bool enabled) async {
    calls.add('auto $enabled');
    autoInit = enabled;
  }

  @override
  Future<String?> getAPNSToken() async => apns;
  @override
  Future<String?> getToken({String? vapidKey, String? serviceWorkerScriptPath}) async {
    if (apns == null) throw StateError('apns-token-not-set');
    calls.add('get');
    return 'token';
  }

  @override
  Future<void> deleteToken() async {
    if (apns == null) throw StateError('apns-token-not-set');
    if (offline) throw StateError('offline');
    calls.add('delete');
  }

  @override
  Stream<String> get onTokenRefresh => refreshed.stream;
  @override
  Future<RemoteMessage?> getInitialMessage() async => launch;
}

ApplePushPlatform _platform(_FakeMessaging messaging, {Stream<RemoteMessage> taps = const Stream.empty()}) =>
    ApplePushPlatform(start: () async => messaging, taps: taps, apnsWait: const Duration(milliseconds: 300));

Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 20));

void main() {
  group('the token', () {
    test('is asked for only once Firebase may register the phone', () async {
      final messaging = _FakeMessaging();
      expect(await _platform(messaging).fcmToken(), 'token');
      expect(messaging.calls, ['auto true', 'get']);
    });

    test('is not waited for without end when Apple does not answer, and may come later', () async {
      final messaging = _FakeMessaging(apns: null);
      final platform = _platform(messaging);
      final later = platform.renewedFcmTokens.first;
      expect(await platform.fcmToken(), isNull);
      messaging.refreshed.add('late');
      expect(await later, 'late');
    });

    test('is removed at sign-out, and Firebase may not make another', () async {
      final messaging = _FakeMessaging(autoInit: true);
      await _platform(messaging).unsubscribe();
      await _settle();
      expect(messaging.calls, ['delete', 'auto false']);
    });

    test('there is nothing to remove on a phone that never registered', () async {
      final messaging = _FakeMessaging();
      await _platform(messaging).unsubscribe();
      await _settle();
      expect(messaging.calls, isEmpty);
    });

    test('of a sign-out that was offline is removed before the next person gets one', () async {
      final messaging = _FakeMessaging(autoInit: true)..offline = true;
      final platform = _platform(messaging);
      await platform.unsubscribe();
      await _settle();
      // Still on: an app that starts signed out sees that there is a token to remove.
      expect(messaging.autoInit, isTrue);

      messaging.offline = false;
      expect(await platform.fcmToken(), 'token');
      expect(messaging.calls, ['delete', 'auto false', 'auto true', 'get']);
    });

    test('a sign-out during a slow registration still ends with none', () async {
      final messaging = _FakeMessaging();
      final platform = _platform(messaging);
      final asked = platform.fcmToken();
      await platform.unsubscribe();
      await asked;
      await _settle();
      expect(messaging.calls.last, 'auto false');
    });
  });

  group('a tapped notification', () {
    test('gives its link, first the one that opened the closed app', () async {
      final taps = StreamController<RemoteMessage>.broadcast();
      final platform = _platform(_FakeMessaging(launch: const RemoteMessage(data: {'url': '/conversations/1'})), taps: taps.stream);
      final links = <String>[];
      final sub = platform.openedLinks.listen(links.add);
      await _settle();
      taps.add(const RemoteMessage(data: {'url': '/conversations/2'}));
      taps.add(const RemoteMessage());
      await _settle();
      expect(links, ['/conversations/1', '/conversations/2', '/notifications']);
      await sub.cancel();
      expect(taps.hasListener, isFalse);
    });

    test('Firebase that does not start breaks nothing', () async {
      final platform = ApplePushPlatform(start: () async => throw StateError('no'), taps: const Stream.empty());
      final links = <String>[];
      final sub = platform.openedLinks.listen(links.add);
      await platform.unsubscribe();
      await _settle();
      expect(links, isEmpty);
      await sub.cancel();
    });
  });

  group('the signature', () {
    final folder = Directory.systemTemp.createTempSync('profile');
    tearDownAll(() => folder.deleteSync(recursive: true));
    File profile(String entitlements) => File('${folder.path}/embedded.mobileprovision')
      // The list sits inside binary data that is not text.
      ..writeAsBytesSync([0x30, 0x82, 0xff, 0x00, ...'<plist><dict><key>Entitlements</key><dict>$entitlements</dict></dict></plist>'.codeUnits, 0x00, 0xfe]);

    test('of a paid team with push lets pushes in', () {
      expect(signedForPush(profile('<key>aps-environment</key><string>development</string>')), isTrue);
    });

    test('of a free account does not', () => expect(signedForPush(profile('<key>get-task-allow</key><true/>')), isFalse));

    test('is not in an app from the App Store', () => expect(signedForPush(File('${folder.path}/none')), isTrue));
  });
}
