import 'package:companion/app/app_router.dart';
import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/screens/inbox_screen.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';
import '../support/test_app.dart';

void main() {
  testWidgets('a fresh server opens the first-owner setup', (tester) async {
    final app = TestApp(auth: FakeAuthRepository()..needsBootstrapAnswer = true);
    await app.pump(tester);
    expect(app.location, '/setup');
    expect(find.text('מקימים את הסטודיו'), findsOneWidget);
  });

  testWidgets('an existing studio with nobody signed in opens login', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    expect(app.location, '/login');
    expect(find.text('כניסה לסטודיו'), findsOneWidget);
  });

  testWidgets('a remembered session with finished onboarding lands on the conversations', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await app.pump(tester);
    expect(app.location, '/chats');
    expect(find.byType(InboxScreen), findsOneWidget);
  });

  testWidgets('a remembered session with unfinished onboarding lands on onboarding', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'), studio: FakeStudioRepository(completed: false));
    await app.pump(tester);
    expect(app.location, '/onboarding');
  });

  testWidgets('a member who joined a finished studio is still asked for their own hours and portfolio', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'), studio: FakeStudioRepository(completed: true), onboarding: FakeOnboardingRepository());
    await app.pump(tester);
    expect(app.location, '/onboarding');
    expect(find.text('ברוכים הבאים לצוות'), findsOneWidget);
  });

  testWidgets('logging out from settings returns to login', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await app.pump(tester);
    app.container.read(routerProvider).go('/settings');
    await settle(tester);
    await tester.tap(find.widgetWithText(AppButton, 'התנתקות'));
    await settle(tester);
    expect(app.location, '/login');
  });

  testWidgets('a link opened while signed out stays open and a protected page remembers where it was going', (tester) async {
    final app = TestApp();
    await app.pump(tester);
    app.container.read(routerProvider).go('/invite?token=abc');
    await settle(tester);
    expect(app.location, '/invite?token=abc');
    expect(find.textContaining('הוזמנת לצוות'), findsOneWidget);

    app.container.read(routerProvider).go('/chats');
    await settle(tester);
    expect(app.location, '/login?from=%2Fchats');
  });

  testWidgets('without a connection the splash offers a retry that recovers', (tester) async {
    final auth = FakeAuthRepository()..needsBootstrapError = AppError.network;
    final app = TestApp(auth: auth);
    await app.pump(tester);
    expect(app.location, startsWith('/splash'));
    expect(find.text('אין חיבור לסטודיו'), findsOneWidget);
    expect(find.text('נסו שוב'), findsOneWidget);

    auth.needsBootstrapError = null;
    await tester.tap(find.text('נסו שוב'));
    await settle(tester);
    expect(app.location, '/login');
  });

  testWidgets('a session that ends while the app is open sends the user to login', (tester) async {
    final app = TestApp(store: MemoryTokenStore(token: 'r'));
    await app.pump(tester);
    expect(app.location, '/chats');
    app.auth.onRefresh = (_) => throw rejected;
    final refreshed = app.container.read(sessionProvider.notifier).refresh();
    await settle(tester);
    expect(await refreshed, isFalse);
    expect(app.location, '/login?from=%2Fchats');
  });
}
