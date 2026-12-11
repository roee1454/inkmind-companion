import 'package:companion/core/platform/notification_permission.dart';

/// A device whose notification permission the test controls.
class FakePermission implements NotificationPermissionService {
  FakePermission(this.current, {this.answer = NotificationPermission.granted});

  NotificationPermission current;

  /// What the system dialog resolves to.
  NotificationPermission answer;
  var requests = 0;
  var settingsOpened = 0;

  @override
  Future<NotificationPermission> status() async => current;

  @override
  Future<NotificationPermission> request() async {
    requests++;
    return current = answer;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}
