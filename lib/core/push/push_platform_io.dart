import 'apple_push_platform.dart';
import 'apple_push_support.dart';
import 'push_platform.dart';

PushPlatform createPushPlatform() => applePushPossible ? ApplePushPlatform() : const _NoPushPlatform();

class _NoPushPlatform implements PushPlatform {
  const _NoPushPlatform();

  @override
  bool get supportsWebPush => false;

  @override
  Future<WebPushSubscription?> subscribe(String vapidPublicKey) async => null;

  @override
  bool get supportsFcm => false;

  @override
  Future<String?> fcmToken() async => null;

  @override
  Stream<String> get renewedFcmTokens => const Stream.empty();

  @override
  Future<void> unsubscribe() async {}

  @override
  Stream<String> get openedLinks => const Stream.empty();

  @override
  String? get launchLink => null;
}
