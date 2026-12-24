import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'push_platform_io.dart' if (dart.library.js_interop) 'push_platform_web.dart' as impl;

/// A browser's Web Push subscription, in the shape the server stores.
class WebPushSubscription {
  const WebPushSubscription({required this.endpoint, required this.p256dh, required this.auth});

  final String endpoint;
  final String p256dh;
  final String auth;
}

/// How a push service reaches this device: Web Push in a browser (the service worker), Firebase on the iPhone. A seam so
/// tests need neither; everywhere else (Android has its own connection) it does nothing.
abstract interface class PushPlatform {
  /// True where the app can subscribe to Web Push (a browser with service workers and the Push API; on iOS only the
  /// home-screen app has them).
  bool get supportsWebPush;

  /// Subscribes this browser to the server's VAPID key (reusing an existing subscription for the same key). Needs the
  /// notification permission to be granted. Null when it cannot.
  Future<WebPushSubscription?> subscribe(String vapidPublicKey);

  /// True where the app registers a Firebase token: the iPhone app, in a build that pushes can reach.
  bool get supportsFcm;

  /// This phone's Firebase token. Needs the notification permission to be granted. Null when Apple has not answered yet.
  Future<String?> fcmToken();

  /// Firebase tokens that arrive later or replace the one before.
  Stream<String> get renewedFcmTokens;

  /// Drops this device's subscription or token (sign-out), so the push service rejects further pushes and the server
  /// forgets it.
  Future<void> unsubscribe();

  /// Links of notifications the user tapped while the app was running (in a browser the service worker announces them).
  Stream<String> get openedLinks;

  /// The link the app was started with because a notification was tapped while it was closed (`?push_open=`).
  String? get launchLink;
}

final pushPlatformProvider = Provider<PushPlatform>((ref) => impl.createPushPlatform());
