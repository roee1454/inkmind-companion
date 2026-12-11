@TestOn('browser')
library;

import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:companion/core/platform/notification_permission.dart';
import 'package:companion/core/platform/notification_permission_web.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;

// Run with: flutter test --platform chrome test/core/notification_permission_web_test.dart
// It drives the real browser API through a stand-in `Notification`, because headless Chrome answers "denied" at once.

@JS('eval')
external JSAny? _eval(String code);

void _fakeNotification(String permission, {String answer = 'granted'}) => _eval('''
  (function () {
    var N = function () {};
    N.permission = '$permission';
    N.calls = 0;
    N.requestPermission = function () {
      N.calls++;
      N.permission = '$answer';
      return Promise.resolve('$answer');
    };
    Object.defineProperty(window, 'Notification', { value: N, configurable: true, writable: true });
  })();
''');

int get _calls => (web.window.getProperty<JSObject>('Notification'.toJS)).getProperty<JSNumber>('calls'.toJS).toDartInt;

void main() {
  final service = createNotificationPermissionService();

  test('reads the browser state', () async {
    _fakeNotification('default');
    expect(await service.status(), NotificationPermission.undecided);
    _fakeNotification('granted');
    expect(await service.status(), NotificationPermission.granted);
    _fakeNotification('denied');
    expect(await service.status(), NotificationPermission.blocked);
  });

  test('the browser is asked in the same turn as the call, and the answer comes back', () async {
    _fakeNotification('default');
    final future = service.request();
    // Nothing was awaited yet: the call must already have reached the browser (that is what keeps the user gesture).
    expect(_calls, 1);
    expect(await future, NotificationPermission.granted);
  });

  test('a refusal comes back as blocked', () async {
    _fakeNotification('default', answer: 'denied');
    expect(await service.request(), NotificationPermission.blocked);
  });

  test('a browser without the API (desktop here) is simply unsupported', () async {
    _eval("delete window.Notification;");
    expect(await service.status(), NotificationPermission.unsupported);
  });

  test('the settings cannot be opened from a page', () async {
    expect(await service.openSettings(), isFalse);
  });
}
