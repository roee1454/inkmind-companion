import 'local_notifier.dart';

LocalNotifier createLocalNotifier() => const _NoLocalNotifier();

class _NoLocalNotifier implements LocalNotifier {
  const _NoLocalNotifier();

  @override
  bool get available => false;

  @override
  Future<void> init({required void Function(String payload) onTap}) async {}

  @override
  Future<String?> launchPayload() async => null;

  @override
  Future<void> show({required int id, required String title, required String body, required String payload}) async {}
}
