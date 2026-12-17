import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'device_apis.dart';

DeviceApis createDeviceApis() => _WebDeviceApis();

JSObject get _nav => web.window.navigator as JSObject;

/// Calls a promise-returning browser method and swallows a refusal (the user said no, or the page is hidden).
Future<JSAny?> _call(JSObject target, String method, [List<JSAny?> args = const []]) async {
  try {
    final result = target.callMethodVarArgs<JSAny?>(method.toJS, args);
    return result.isA<JSPromise>() ? await (result as JSPromise<JSAny?>).toDart : result;
  } on Object {
    return null;
  }
}

class _WebDeviceApis implements DeviceApis {
  _WebDeviceApis() {
    web.document.addEventListener(
      'visibilitychange',
      ((web.Event _) {
        // The browser drops the wake lock when the page is hidden; take it again on return.
        if (_wantAwake && web.document.visibilityState == 'visible') _acquire();
      }).toJS,
    );
  }

  bool _wantAwake = false;
  JSObject? _lock;

  @override
  Future<void> setBadge(int count) async {
    if (!_nav.has('setAppBadge')) return;
    if (count > 0) {
      await _call(_nav, 'setAppBadge', [count.toJS]);
    } else {
      await _call(_nav, 'clearAppBadge');
    }
  }

  @override
  bool get canKeepAwake => _nav.has('wakeLock');

  Future<void> _acquire() async {
    if (_lock != null || !canKeepAwake) return;
    final lock = await _call(_nav['wakeLock'] as JSObject, 'request', ['screen'.toJS]);
    if (lock == null) return;
    _lock = lock as JSObject;
    // The browser releases it by itself (hidden page, low battery); forget it so the next return takes a new one.
    _lock!.callMethodVarArgs<JSAny?>(
      'addEventListener'.toJS,
      ['release'.toJS, ((web.Event _) => _lock = null).toJS],
    );
    if (!_wantAwake) await _release();
  }

  Future<void> _release() async {
    final lock = _lock;
    _lock = null;
    if (lock != null) await _call(lock, 'release');
  }

  @override
  Future<void> keepAwake(bool on) async {
    _wantAwake = on;
    if (on) {
      await _acquire();
    } else {
      await _release();
    }
  }

  @override
  bool get canShare => _nav.has('share');

  @override
  Future<bool> share({required String text, String? title}) async {
    if (!canShare) return false;
    try {
      final data = {'text': text, if (title != null) 'title': title}.jsify() as JSObject;
      final result = _nav.callMethodVarArgs<JSAny?>('share'.toJS, [data]);
      await (result as JSPromise<JSAny?>).toDart;
      return true;
    } on Object {
      return false; // closed by the user (AbortError) or refused
    }
  }

  @override
  bool get canPickContact => _nav.has('contacts') && (_nav['contacts'] as JSObject).has('select');

  @override
  Future<PickedContact?> pickContact() async {
    if (!canPickContact) return null;
    final picked = await _call(_nav['contacts'] as JSObject, 'select', [
      ['name', 'tel'].jsify(),
      {'multiple': false}.jsify(),
    ]);
    final list = picked.dartify();
    if (list is! List || list.isEmpty || list.first is! Map) return null;
    final contact = list.first as Map;
    String first(Object? v) => v is List && v.isNotEmpty ? '${v.first}'.trim() : '';
    final phone = first(contact['tel']);
    if (phone.isEmpty) return null;
    return (name: first(contact['name']), phone: phone);
  }
}
