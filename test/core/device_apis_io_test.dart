import 'package:companion/app/keep_awake.dart';
import 'package:companion/core/platform/device_apis.dart';
import 'package:companion/features/chats/state/chats_state.dart';
import 'package:companion/features/shell/device_apis_sync.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const _channel = MethodChannel('inkmind/device_apis');
const _iphone = TargetPlatformVariant({TargetPlatform.iOS});

class _Unread extends Notifier<int> {
  @override
  int build() => 3;

  void set(int count) => state = count;
}

final _unread = NotifierProvider<_Unread, int>(_Unread.new);

/// What the app asked the native side for. [answers] holds the reply of each method.
List<(String, Object?)> _native([Map<String, Object?> answers = const {}]) {
  final calls = <(String, Object?)>[];
  final messenger = TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(_channel, (call) async {
    calls.add((call.method, call.arguments));
    return answers[call.method];
  });
  addTearDown(() => messenger.setMockMethodCallHandler(_channel, null));
  return calls;
}

DeviceApis _apis() {
  final container = ProviderContainer();
  addTearDown(container.dispose);
  return container.read(deviceApisProvider);
}

void main() {
  testWidgets('only the iPhone app offers these features', (_) async {
    final apis = _apis();
    final offered = defaultTargetPlatform == TargetPlatform.iOS;
    expect([apis.canShare, apis.canKeepAwake, apis.canPickContact], everyElement(offered));
  }, variant: TargetPlatformVariant.all());

  testWidgets('sharing says whether something was shared', (_) async {
    final calls = _native({'share': true});
    expect(await _apis().share(text: 'דנה\n050-123-4567', title: 'דנה'), isTrue);
    expect(calls.single.$1, 'share');
    expect(calls.single.$2, {'text': 'דנה\n050-123-4567', 'title': 'דנה'});
    _native({'share': false});
    expect(await _apis().share(text: 'x'), isFalse);
  }, variant: _iphone);

  testWidgets('a picked contact arrives with a clean number', (_) async {
    _native({
      'pickContact': {'name': ' דנה לוי ', 'phone': '\u202a+972\u00a050\u2011123-4567\u202c'},
    });
    expect(await _apis().pickContact(), (name: 'דנה לוי', phone: '+972501234567'));
  }, variant: _iphone);

  testWidgets('no contact when the picker was closed or the number is empty', (_) async {
    _native();
    expect(await _apis().pickContact(), isNull);
    _native({
      'pickContact': {'name': 'דנה', 'phone': ' - '},
    });
    expect(await _apis().pickContact(), isNull);
  }, variant: _iphone);

  testWidgets('without the native side every call is quiet', (tester) async {
    final apis = _apis();
    // The engine's "nobody answers" comes back on the real clock.
    await tester.runAsync(() async {
      await apis.setBadge(2);
      await apis.keepAwake(true);
      expect(await apis.share(text: 'x'), isFalse);
      expect(await apis.pickContact(), isNull);
    });
  }, variant: _iphone);

  testWidgets('the badge and the screen follow the app and are dropped on sign-out', (tester) async {
    final calls = _native();
    final container = ProviderContainer(overrides: [unreadTotalProvider.overrideWith((ref) => ref.watch(_unread))]);
    addTearDown(container.dispose);
    Widget app(Widget child) => UncontrolledProviderScope(container: container, child: child);
    await tester.pumpWidget(app(const DeviceApisSync(child: SizedBox())));
    expect(calls, [('setBadge', 3)]);

    calls.clear();
    container.read(_unread.notifier).set(5);
    await container.read(keepAwakeProvider.notifier).set(true);
    await tester.pump();
    expect(calls, containsAll([('setBadge', 5), ('keepAwake', true)]));

    calls.clear();
    await container.read(keepAwakeProvider.notifier).set(false);
    await tester.pump();
    expect(calls.toSet(), {('keepAwake', false)});

    calls.clear();
    await tester.pumpWidget(app(const SizedBox()));
    expect(calls, [('setBadge', 0), ('keepAwake', false)]);
  }, variant: _iphone);
}
