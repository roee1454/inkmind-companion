import 'dart:ui' show Size;

import 'package:companion/core/auth/google/google_sign_in_errors.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart' show biometricName;
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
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
      expect(find.text('הקמת חשבון מנהל'), findsOneWidget);
      expect(googleButton('התחברות עם Google'), findsOneWidget);
      expect(find.text('הקמה עם קוד במייל'), findsNothing);
      for (final label in ['שם מלא', 'אימייל', 'טלפון']) {
        expect(inputLabelled(label), findsNothing, reason: label);
      }
      expect(find.text('עמוד ההקמה זמין רק עד שנוצר החשבון הראשון.'), findsOneWidget);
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
      expect(find.text('ההתחברות פגה. יש להתחבר מחדש.'), findsOneWidget);
    });

    testWidgets('a wide window puts the form beside the brand panel', (tester) async {
      final app = TestApp();
      await app.pump(tester, size: const Size(1440, 900));
      expect(find.text('כל הסטודיו במקום אחד'), findsOneWidget);
      expect(find.text('התחברות'), findsWidgets);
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

    testWidgets('a valid invite shows who it is for and asks for a phone only', (tester) async {
      final app = await open(tester);
      expect(app.accounts.calls, ['verifyInvite:inv1']);
      expect(find.text('יעל לוי'), findsOneWidget);
      expect(find.text('yael@studio.com'), findsOneWidget);
      expect(find.text('תפקיד: צוות'), findsOneWidget);
      expect(inputLabelled('טלפון'), findsOneWidget);
      expect(find.text('בחירת סיסמה'), findsNothing);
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
      expect(find.text('נסו שוב'), findsOneWidget);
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

    testWidgets('a refusal shows its message on login', (tester) async {
      const notInvited = AppError(code: 'not_invited', message: 'החשבון הזה לא הוזמן לסטודיו.', status: 403);
      final app = TestApp(google: FakeGoogleSignIn()..failWith = notInvited);
      await app.pump(tester);
      await tester.tap(googleButton('התחברות עם Google'));
      await settle(tester);
      expect(find.text(notInvited.message), findsOneWidget);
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
      await tester.tap(googleButton('התחברות עם Google'));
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
  });
}
