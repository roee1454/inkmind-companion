import 'push_platform.dart';

PushPlatform createPushPlatform() => const _NoPushPlatform();

class _NoPushPlatform implements PushPlatform {
  const _NoPushPlatform();

  @override
  bool get supportsWebPush => false;

  @override
  Future<WebPushSubscription?> subscribe(String vapidPublicKey) async => null;

  @override
  Future<void> unsubscribe() async {}

  @override
  Stream<String> get openedLinks => const Stream.empty();

  @override
  String? get launchLink => null;
}
