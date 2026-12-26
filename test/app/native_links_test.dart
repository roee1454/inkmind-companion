import 'package:companion/app/app.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/test_app.dart';

/// Links the system hands the app: a mailed invitation (https) and `inkmind://app/<path>`. The iOS engine sends the whole
/// address in one message, after the first frame on a cold start and at once while running.
void main() {
  Future<void> tapLink(WidgetTester tester, String url) => tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'flutter/navigation',
    const JSONMethodCodec().encodeMethodCall(MethodCall('pushRouteInformation', {'location': url})),
    (_) {},
  );

  /// One frame of the app, before the session is known.
  Future<void> firstFrame(WidgetTester tester, TestApp app) async {
    addTearDown(app.container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: app.container, child: const InkmindApp()));
  }

  for (final link in ['https://studio.test/invite?token=abc', 'inkmind://app/invite?token=abc']) {
    testWidgets('$link opens the invitation while the app runs', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await tapLink(tester, link);
      await settle(tester);
      expect(app.location, '/invite?token=abc');
    });

    testWidgets('$link opens the invitation when it starts the app', (tester) async {
      final app = TestApp();
      await firstFrame(tester, app);
      await tapLink(tester, link);
      await settle(tester);
      expect(app.location, '/invite?token=abc');
    });
  }

  testWidgets('a link to a page that starts the app of a signed-in member opens the page', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await firstFrame(tester, app);
    await tapLink(tester, 'inkmind://app/customers');
    await settle(tester);
    expect(app.location, '/customers');
  });

  testWidgets('the project link of a calendar event opens the project', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await firstFrame(tester, app);
    await tapLink(tester, 'https://studio.test/projects/p1');
    await settle(tester);
    expect(app.location, '/projects/p1');
  });

  testWidgets('a link to a page is kept through sign-in', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    await tapLink(tester, 'inkmind://app/customers');
    await settle(tester);
    expect(app.location, '/login?from=%2Fcustomers');
  });
}
