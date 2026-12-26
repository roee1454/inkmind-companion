import 'dart:ui' show Size;

import 'package:companion/core/auth/google/google_sign_in_errors.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart' show biometricName;
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:companion/core/auth/passkeys/passkey_service.dart';
import 'package:companion/features/auth/state/last_member.dart';
import 'package:companion/features/auth/widgets/auth_scaffold.dart';
import 'package:companion/ui/ui.dart' show AppBanner;

import 'package:companion/features/onboarding/data/onboarding_models.dart';

import '../../support/fakes.dart';
import '../../support/google_fakes.dart';
import '../../support/passkey_fakes.dart';
import '../../support/finders.dart';
import 'package:companion/app/app_router.dart';
import '../../support/test_app.dart';

/// Taps a link under the main button (the invite's "join without Google").
Future<void> _tapLink(WidgetTester tester, String link) async {
  await tester.tap(button(link));
  await settle(tester);
}

void main() {
  group('first-owner setup', () {
    testWidgets('offers Google only: no emailed code, no form', (tester) async {
      final app = TestApp(auth: FakeAuthRepository()..needsBootstrapAnswer = true, studio: FakeStudioRepository(completed: false));
      await app.pump(tester);
      expect(app.location, '/setup');
      expect(find.text('מקימים את הסטודיו'), findsOneWidget);
      expect(googleButton('המשך עם Google'), findsOneWidget);
      expect(find.text('הקמה עם קוד במייל'), findsNothing);
      for (final label in ['שם מלא', 'אימייל', 'טלפון']) {
        expect(inputLabelled(label), findsNothing, reason: label);
      }
    });

    testWidgets('another account than the owner\'s is told whose account the page wants, and offered another try', (tester) async {
      final app = TestApp(
        auth: FakeAuthRepository()..needsBootstrapAnswer = true,
        google: FakeGoogleSignIn()..failWith = googleSignInError('not_set_up'),
      );
      await app.pump(tester);
      await tester.tap(googleButton('המשך עם Google'));
      await settle(tester);
      expect(find.text('זה לא חשבון הבעלים'), findsOneWidget);
      expect(googleButton('כניסה עם חשבון אחר'), findsOneWidget);
      expect(find.byType(AppBanner), findsNothing);
    });
  });

  group('login', () {
    testWidgets('there is no password field, no forgot-password button and no emailed code', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      expect(find.text('סיסמה'), findsNothing);
      expect(find.text('שכחתם סיסמה?'), findsNothing);
      expect(find.text('כניסה עם קוד במייל'), findsNothing);
      expect(inputLabelled('אימייל'), findsNothing);
    });

    testWidgets('a session that ended says so', (tester) async {
      final auth = FakeAuthRepository()..onRefresh = (_) => throw rejected;
      final app = TestApp(auth: auth, store: MemoryTokenStore(token: 'dead'));
      await app.pump(tester);
      expect(app.location, startsWith('/login'));
      expect(find.text('צריך להיכנס שוב'), findsOneWidget);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('someone who signed in on this device before is greeted by first name', (tester) async {
      final app = TestApp();
      app.container.read(lastMemberStoreProvider).remember('דנה לוי');
      await app.pump(tester);
      expect(find.text('היי דנה'), findsOneWidget);
    });

    testWidgets('signing in remembers the first name for the next time', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      expect(app.container.read(lastMemberStoreProvider).firstName, isNull);
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.container.read(lastMemberStoreProvider).firstName, isNotNull);
    });

    testWidgets('the words and the buttons sit at the bottom of the page, under the ink', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      final edge = tester.getBottomLeft(find.byKey(AuthScaffold.ink)).dy;
      final page = tester.getSize(find.byType(AuthScaffold)).height;
      expect(edge, greaterThan(page / 2));
      expect(tester.getTopLeft(find.text('כניסה לסטודיו')).dy, greaterThan(edge));
      expect(tester.getBottomLeft(googleButton('התחברות עם Google')).dy, greaterThan(page - 80));
    });

    testWidgets('a wide window is the same page, with the form in a narrow column under the ink', (tester) async {
      final app = TestApp();
      await app.pump(tester, size: const Size(1440, 900));
      expect(find.byKey(AuthScaffold.ink), findsOneWidget);
      expect(find.text('כניסה לסטודיו'), findsOneWidget);
      expect(tester.getSize(googleButton('התחברות עם Google')).width, lessThanOrEqualTo(380));
    });

    testWidgets('a short window scrolls instead of overflowing', (tester) async {
      final app = TestApp();
      await app.pump(tester, size: const Size(320, 420));
      expect(tester.takeException(), isNull);
      expect(googleButton('התחברות עם Google'), findsOneWidget);
    });

    testWidgets('the old password pages are gone: their addresses open home or login', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      app.container.read(routerProvider).go('/forgot-password');
      await settle(tester);
      expect(app.location, isNot('/forgot-password'));
    });
  });

  group('invite', () {
    Future<TestApp> open(WidgetTester tester, {FakeAccountRepository? accounts}) async {
      final app = TestApp(accounts: accounts);
      await app.pump(tester);
      app.container.read(routerProvider).go('/invite?token=inv1');
      await settle(tester);
      if (button('הצטרפות בלי Google').evaluate().isNotEmpty) await _tapLink(tester, 'הצטרפות בלי Google');
      return app;
    }

    testWidgets('a valid invite greets the invited person and shows the address and the role', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      app.container.read(routerProvider).go('/invite?token=inv1');
      await settle(tester);
      expect(app.accounts.calls, ['verifyInvite:inv1']);
      expect(find.text('יעל, הוזמנת לצוות'), findsOneWidget);
      expect(find.text('yael@studio.com'), findsOneWidget);
      expect(find.text('צוות'), findsOneWidget);
      expect(googleButton('הצטרפות עם Google'), findsOneWidget);
    });

    testWidgets('joining without Google asks for a phone only, and no longer promises an emailed code', (tester) async {
      await open(tester);
      expect(inputLabelled('טלפון'), findsOneWidget);
      expect(find.text('בחירת סיסמה'), findsNothing);
      expect(find.textContaining('קוד'), findsNothing);
    });

    testWidgets('an empty phone is marked', (tester) async {
      final app = await open(tester);
      await tester.tap(button('הצטרפות לצוות'));
      await settle(tester);
      expect(find.text('נא להזין מספר טלפון תקין'), findsOneWidget);
      expect(app.accounts.calls, ['verifyInvite:inv1']);
    });

    testWidgets('accepting signs in and lands on the conversations', (tester) async {
      final app = await open(tester);
      await type(tester, 'טלפון', '050-1234567');
      await tester.tap(button('הצטרפות לצוות'));
      await settle(tester);
      await settle(tester);
      expect(app.accounts.calls, ['verifyInvite:inv1', 'acceptInvite:inv1|050-1234567']);
      expect(app.location, '/chats');
    });

    for (final (problem, title) in [
      (InviteProblem.expired, 'פג תוקף ההזמנה'),
      (InviteProblem.alreadyAccepted, 'ההזמנה כבר מומשה'),
      (InviteProblem.notFound, 'ההזמנה לא נמצאה'),
    ]) {
      testWidgets('a $problem invite shows "$title"', (tester) async {
        final accounts = FakeAccountRepository()..invite = InviteCheck.invalid(problem);
        await open(tester, accounts: accounts);
        expect(find.text(title), findsOneWidget);
        expect(button('מעבר להתחברות'), findsOneWidget);
      });
    }

    testWidgets('a check that cannot reach the server offers a retry', (tester) async {
      final accounts = FakeAccountRepository()..verifyError = AppError.network;
      await open(tester, accounts: accounts);
      expect(button('נסו שוב'), findsOneWidget);
      expect(find.byKey(AuthScaffold.ink), findsOneWidget);
    });
  });

  group('biometric offer', () {
    testWidgets('login shows the biometric button when the device supports it and signs in with it', (tester) async {
      final passkeys = FakePasskeys();
      final app = TestApp(auth: FakeAuthRepository(), passkeys: passkeys);
      await app.pump(tester);
      expect(app.location, '/login');
      await tester.tap(button('כניסה עם ${biometricName()}'));
      await settle(tester);
      expect(passkeys.signedIn, 1);
      expect(app.location, isNot('/login'));
    });

    testWidgets('on a device that turned it on, the biometric button comes first', (tester) async {
      final app = TestApp(auth: FakeAuthRepository(), passkeys: FakePasskeys());
      app.container.read(passkeyDeviceStoreProvider).remember('cred-1');
      await app.pump(tester);
      final biometric = tester.getTopLeft(button('כניסה עם ${biometricName()}')).dy;
      expect(biometric, lessThan(tester.getTopLeft(googleButton('התחברות עם Google')).dy));
    });

    testWidgets('on a device that never turned it on, Google comes first', (tester) async {
      final app = TestApp(auth: FakeAuthRepository(), passkeys: FakePasskeys());
      await app.pump(tester);
      final biometric = tester.getTopLeft(button('כניסה עם ${biometricName()}')).dy;
      expect(biometric, greaterThan(tester.getTopLeft(googleButton('התחברות עם Google')).dy));
    });

    testWidgets('login without support has no biometric button', (tester) async {
      final app = TestApp(auth: FakeAuthRepository());
      await app.pump(tester);
      expect(button('כניסה עם ${biometricName()}'), findsNothing);
    });
  });

  group('sign-in with Google', () {
    const newOwner = SessionStaff(id: 's9', name: '', email: 'dana@studio.com', phone: null, role: StaffRole.owner, isAdmin: true);

    testWidgets('login leads with Google', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      expect(googleButton('התחברות עם Google'), findsOneWidget);
      expect(inputLabelled('אימייל'), findsNothing);
    });

    testWidgets('a known member signs in with Google and lands on the conversations', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.google.signedIn, 1);
      expect(app.location, '/chats');
    });

    testWidgets('an account that was not invited becomes the page, with another account one tap away', (tester) async {
      const notInvited = AppError(code: 'not_invited', message: 'החשבון הזה לא הוזמן לסטודיו.', status: 403);
      final app = TestApp(google: FakeGoogleSignIn()..failWith = notInvited);
      await app.pump(tester);
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      expect(find.text('החשבון הזה לא ברשימת הצוות'), findsOneWidget);
      expect(find.text('נסו חשבון Google אחר, או בקשו ממנהל הסטודיו להזמין את הכתובת.'), findsOneWidget);
      expect(find.byType(AppBanner), findsNothing);
      expect(googleButton('כניסה עם חשבון אחר'), findsOneWidget);
      expect(app.location, '/login');
    });

    testWidgets('closing Google\'s page is not an error', (tester) async {
      final app = TestApp(google: FakeGoogleSignIn()..failWith = googleCancelled);
      await app.pump(tester);
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      expect(find.byType(AppBanner), findsNothing);
    });

    testWidgets('the first owner signing in with Google goes straight to onboarding, which asks for the name', (tester) async {
      final app = TestApp(
        auth: FakeAuthRepository()..needsBootstrapAnswer = true,
        studio: FakeStudioRepository(completed: false),
        onboarding: FakeOnboardingRepository()
          ..gapList = const [
            OnboardingGap(step: GapStep.name, message: 'חסר שם מלא.'),
            OnboardingGap(step: GapStep.phone, message: 'חסר מספר טלפון.'),
          ]
          ..profileAnswer = const MemberProfile(phone: null, portfolioUrl: null, workHours: []),
        google: FakeGoogleSignIn(staff: newOwner),
      );
      await app.pump(tester);
      expect(app.location, '/setup');
      await tester.tap(googleButton('המשך עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.location, '/onboarding');
      expect(find.text('עוד כמה פרטים'), findsNothing);
    });

    testWidgets('an invitee joins with Google and lands in onboarding', (tester) async {
      const invitee = SessionStaff(id: 's7', name: 'יעל לוי', email: 'yael@studio.com', phone: null, role: StaffRole.staff, isAdmin: false);
      final app = TestApp(
        google: FakeGoogleSignIn(staff: invitee),
        onboarding: FakeOnboardingRepository()..gapList = const [OnboardingGap(step: GapStep.phone, message: 'חסר מספר טלפון.')],
      );
      await app.pump(tester);
      app.container.read(routerProvider).go('/invite?token=inv1');
      await settle(tester);
      expect(find.textContaining('yael@studio.com'), findsWidgets);
      expect(inputLabelled('טלפון'), findsNothing);
      await tester.tap(googleButton('הצטרפות עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.location, '/onboarding');
    });

    testWidgets('the web return page trades the code, and a refusal goes back to login with its message', (tester) async {
      const expired = AppError(code: 'google_handoff_invalid', message: 'הכניסה עם Google פגה או אינה תקינה. נסו להתחבר שוב.', status: 401);
      final app = TestApp(google: FakeGoogleSignIn()..failWith = expired);
      await app.pump(tester);
      app.container.read(routerProvider).go('/auth/google?code=abc');
      await settle(tester);
      await settle(tester);
      expect(app.google.returns, [
        {'code': 'abc'},
      ]);
      expect(app.location, '/login');
      expect(find.text(expired.message), findsOneWidget);
    });

    testWidgets('a project link opened while signed out is the page shown after Google', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      app.container.read(routerProvider).go('/projects/p1');
      await settle(tester);
      expect(app.location, '/login?from=%2Fprojects%2Fp1');
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      await settle(tester);
      expect(app.google.returnPath, '/projects/p1');
      expect(app.location, '/projects/p1');
    });

    testWidgets('the web return page goes on to the page that was asked for before Google', (tester) async {
      final app = TestApp(google: FakeGoogleSignIn()..returnPath = '/projects/p1');
      await app.pump(tester);
      app.container.read(routerProvider).go('/auth/google?code=abc');
      await settle(tester);
      await settle(tester);
      expect(app.google.returns, [
        {'code': 'abc'},
      ]);
      expect(app.location, '/projects/p1');
    });

    testWidgets('a refusal on the web keeps the page that was asked for', (tester) async {
      const refused = AppError(code: 'google_handoff_invalid', message: 'הכניסה עם Google פגה או אינה תקינה. נסו להתחבר שוב.', status: 401);
      final app = TestApp(google: FakeGoogleSignIn()
        ..failWith = refused
        ..returnPath = '/projects/p1');
      await app.pump(tester);
      app.container.read(routerProvider).go('/auth/google?code=abc');
      await settle(tester);
      await settle(tester);
      expect(app.location, '/login?from=%2Fprojects%2Fp1');
    });
  });
}
