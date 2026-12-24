import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

import 'push_platform.dart';

PushPlatform createPushPlatform() => _WebPushPlatform();

const _scriptUrl = 'push_sw.js';
// A scope of its own, away from the pages: this worker only ever receives pushes, so it never controls (or caches) the app.
const _scope = 'push-scope/';
const _channelName = 'inkmind-push';

class _WebPushPlatform implements PushPlatform {
  @override
  bool get supportsWebPush =>
      web.window.has('PushManager') && web.window.has('Notification') && web.window.navigator.has('serviceWorker');

  @override
  String? get launchLink {
    final link = Uri.base.queryParameters['push_open'];
    return link == null || link.isEmpty ? null : link;
  }

  @override
  Stream<String> get openedLinks {
    late StreamController<String> controller;
    web.BroadcastChannel? channel;
    controller = StreamController<String>(
      onListen: () {
        channel = web.BroadcastChannel(_channelName)
          ..onmessage = ((web.MessageEvent e) {
            final data = e.data.dartify();
            if (data is Map && data['type'] == 'open' && data['link'] is String) controller.add(data['link'] as String);
          }).toJS;
      },
      onCancel: () => channel?.close(),
    );
    return controller.stream;
  }

  Future<web.ServiceWorkerRegistration> _registration() async {
    final registration = await web.window.navigator.serviceWorker.register(_scriptUrl.toJS, web.RegistrationOptions(scope: _scope)).toDart;
    // subscribe() needs an active worker; a first registration is still installing.
    final worker = registration.installing ?? registration.waiting ?? registration.active;
    if (registration.active == null && worker != null) {
      final done = Completer<void>();
      void check(web.Event _) {
        if (worker.state == 'activated' && !done.isCompleted) done.complete();
      }

      worker.addEventListener('statechange', check.toJS);
      check(web.Event('statechange'));
      await done.future.timeout(const Duration(seconds: 15));
    }
    return registration;
  }

  @override
  Future<WebPushSubscription?> subscribe(String vapidPublicKey) async {
    if (!supportsWebPush || web.Notification.permission != 'granted') return null;
    final registration = await _registration();
    final key = _fromBase64Url(vapidPublicKey);
    var subscription = await registration.pushManager.getSubscription().toDart;
    if (subscription != null && !_sameKey(subscription, key)) {
      // The server's key changed: the old subscription cannot be used with it.
      await subscription.unsubscribe().toDart;
      subscription = null;
    }
    subscription ??= await registration.pushManager
        .subscribe(web.PushSubscriptionOptionsInit(userVisibleOnly: true, applicationServerKey: key.toJS))
        .toDart;
    final p256dh = subscription.getKey('p256dh');
    final auth = subscription.getKey('auth');
    if (p256dh == null || auth == null) return null;
    return WebPushSubscription(
      endpoint: subscription.endpoint,
      p256dh: _toBase64Url(p256dh.toDart.asUint8List()),
      auth: _toBase64Url(auth.toDart.asUint8List()),
    );
  }

  @override
  bool get supportsFcm => false;

  @override
  Future<String?> fcmToken() async => null;

  @override
  Stream<String> get renewedFcmTokens => const Stream.empty();

  @override
  Future<void> unsubscribe() async {
    if (!supportsWebPush) return;
    final registration = await web.window.navigator.serviceWorker.getRegistration(_scope).toDart;
    final subscription = await registration?.pushManager.getSubscription().toDart;
    await subscription?.unsubscribe().toDart;
  }

  bool _sameKey(web.PushSubscription subscription, Uint8List key) {
    final current = subscription.options.applicationServerKey;
    if (current == null) return false;
    final bytes = current.toDart.asUint8List();
    if (bytes.length != key.length) return false;
    for (var i = 0; i < key.length; i++) {
      if (bytes[i] != key[i]) return false;
    }
    return true;
  }
}

Uint8List _fromBase64Url(String value) => base64Url.decode(base64Url.normalize(value));

String _toBase64Url(Uint8List bytes) => base64Url.encode(bytes).replaceAll('=', '');
