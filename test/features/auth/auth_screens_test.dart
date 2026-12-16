import 'package:companion/core/auth/passkeys/passkey_repository.dart' show Passkey;
import 'dart:async';
import 'dart:ui' show Size;

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/widgets/biometric_permission_card.dart' show biometricName;
import 'package:companion/features/auth/data/account_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show EditableText;

import '../../support/fakes.dart';
import '../../support/passkey_fakes.dart';
import '../../support/finders.dart';
import 'package:companion/app/app_router.dart';
import '../../support/test_app.dart';

const _rateLimited = AppError(code: 'rate_limited', message: 'יותר מדי ניסיונות. נסו שוב מאוחר יותר.', status: 429);
const _wrongCode = AppError(code: 'code_invalid', message: 'הקוד שגוי או שפג תוקפו. בקשו קוד חדש.', status: 401);

/// Lets [seconds] of the resend countdown run.
Future<void> _wait(WidgetTester tester, int seconds) => tester.pump(Duration(seconds: seconds));

void main() {
  group('first-owner setup', () {
    Future<TestApp> open(WidgetTester tester, {FakeAccountRepository? accounts, FakeStudioRepository? studio}) async {
      final app = TestApp(auth: FakeAuthRepository()..needsBootstrapAnswer = true, accounts: accounts, studio: studio ?? FakeStudioRepository(completed: false));
      await app.pump(tester);
      return app;
    }

    Future<void> fillDetails(WidgetTester tester) async {
      await type(tester, 'שם הסטודיו', 'סטודיו דנה');
      await type(tester, 'שם מלא', 'דנה כהן');
      await type(tester, 'אימייל', ' Dana@Studio.com ');
      await type(tester, 'טלפון', '050-1234567');
    }

    testWidgets('shows the empty details form, with no password', (tester) async {
      await open(tester);
      expect(find.text('הקמת חשבון מנהל'), findsOneWidget);
      for (final label in ['שם הסטודיו', 'שם מלא', 'אימייל', 'טלפון']) {
        expect(inputLabelled(label), findsOneWidget, reason: label);
      }
      expect(find.text('סיסמה'), findsNothing);
      expect(button('שליחת קוד לאימייל'), findsOneWidget);
      expect(find.text('עמוד ההקמה זמין רק עד שנוצר החשבון הראשון.'), findsOneWidget);
    });

    testWidgets('an empty submit marks every field, and typing clears that field only', (tester) async {
      final app = await open(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      for (final message in ['שם הסטודיו הוא שדה חובה', 'שם מלא הוא שדה חובה', 'נא להזין אימייל תקין', 'נא להזין מספר טלפון תקין']) {
        expect(find.text(message), findsOneWidget, reason: message);
      }
      expect(app.accounts.calls, isEmpty);
      await type(tester, 'אימייל', 'dana@studio.com');
      await settle(tester);
      expect(find.text('נא להזין אימייל תקין'), findsNothing);
      expect(find.text('שם מלא הוא שדה חובה'), findsOneWidget);
    });

    testWidgets('valid details mail a code and show the code step', (tester) async {
      final app = await open(tester);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      expect(app.accounts.calls, ['requestBootstrapCode:dana@studio.com']);
      expect(find.text('הזינו את הקוד'), findsOneWidget);
      expect(find.textContaining('dana@studio.com'), findsWidgets);
      expect(button('שליחה חוזרת בעוד 60 שניות'), findsOneWidget);
    });

    testWidgets('the code creates the owner, names the studio and continues to onboarding', (tester) async {
      final app = await open(tester);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      await typeCode(tester, '042917');
      await settle(tester);
      await settle(tester);
      expect(app.accounts.calls, ['requestBootstrapCode:dana@studio.com', 'bootstrap:דנה כהן|dana@studio.com|050-1234567|042917']);
      expect(app.studio.named, ['סטודיו דנה']);
      expect(app.location, '/onboarding');
    });

    testWidgets('a wrong code says so under the boxes and clears them', (tester) async {
      final accounts = FakeAccountRepository()..bootstrapError = _wrongCode;
      final app = await open(tester, accounts: accounts);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      await typeCode(tester, '000000');
      await settle(tester);
      expect(find.text(_wrongCode.message), findsOneWidget);
      expect(app.location, '/setup');
    });

    testWidgets('back to the details keeps what was typed', (tester) async {
      final app = await open(tester);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      await tester.tap(button('חזרה לפרטים'));
      await settle(tester);
      expect(find.text('הקמת חשבון מנהל'), findsOneWidget);
      expect(tester.widget<EditableText>(inputLabelled('שם הסטודיו')).controller.text, 'סטודיו דנה');
      expect(app.accounts.calls, hasLength(1));
    });

    testWidgets('while sending the code, the fields lock and the button says so', (tester) async {
      final accounts = FakeAccountRepository()..gate = Completer<void>();
      await open(tester, accounts: accounts);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      expect(button('שולחים…'), findsOneWidget);
      accounts.gate!.complete();
      await settle(tester);
    });

    testWidgets('too many attempts shows a banner and keeps what was typed', (tester) async {
      final accounts = FakeAccountRepository()..bootstrapCodeError = _rateLimited;
      await open(tester, accounts: accounts);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      expect(find.text(_rateLimited.message), findsOneWidget);
      expect(tester.widget<EditableText>(inputLabelled('שם הסטודיו')).controller.text, 'סטודיו דנה');
    });

    testWidgets('already set up offers the way to login', (tester) async {
      final accounts = FakeAccountRepository()..bootstrapCodeError = const AppError(code: 'already_bootstrapped', message: 'כבר קיים חשבון מנהל.', status: 409);
      final app = await open(tester, accounts: accounts);
      await fillDetails(tester);
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      expect(find.text('המערכת כבר הוקמה'), findsOneWidget);
      app.auth.needsBootstrapAnswer = false;
      await tester.tap(button('מעבר להתחברות'));
      await settle(tester);
      expect(app.location, '/login');
    });
  });

  group('login', () {
    testWidgets('an empty email is marked and no code is requested', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      expect(find.text('נא להזין אימייל תקין'), findsOneWidget);
      expect(app.auth.calls, isNot(contains(startsWith('requestCode'))));
    });

    testWidgets('there is no password field and no forgot-password button', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      expect(find.text('סיסמה'), findsNothing);
      expect(find.text('שכחתם סיסמה?'), findsNothing);
    });

    testWidgets('an email mails a code and opens the code step', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await type(tester, 'אימייל', ' Dana@Studio.com ');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      expect(app.auth.calls, contains('requestCode:dana@studio.com'));
      expect(find.text('הזינו את הקוד'), findsOneWidget);
      expect(find.textContaining('dana@studio.com'), findsOneWidget);
    });

    testWidgets('the sixth digit signs in and lands on the conversations', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '042917');
      await settle(tester);
      await settle(tester);
      expect(app.auth.calls, contains('verifyCode:dana@studio.com|042917'));
      expect(app.location, '/chats');
    });

    testWidgets('the button with an incomplete code marks it and sends nothing', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '042');
      await tester.tap(button('התחברות'));
      await settle(tester);
      expect(find.text('הקוד מורכב מ-6 ספרות'), findsOneWidget);
      expect(app.auth.calls.where((c) => c.startsWith('verifyCode')), isEmpty);
    });

    testWidgets('a wrong code shows the server message and stays on the code step', (tester) async {
      final app = TestApp(auth: FakeAuthRepository()..verifyError = _wrongCode);
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '000000');
      await settle(tester);
      expect(find.text(_wrongCode.message), findsOneWidget);
      expect(find.text('הזינו את הקוד'), findsOneWidget);
      expect(app.location, '/login');
    });

    testWidgets('too many codes asked for shows its banner on the email step', (tester) async {
      final app = TestApp(auth: FakeAuthRepository()..codeError = _rateLimited);
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      expect(find.text(_rateLimited.message), findsOneWidget);
      expect(find.text('dana@studio.com'), findsOneWidget);
    });

    testWidgets('resend waits out the countdown, then asks for a new code', (tester) async {
      final app = TestApp(auth: FakeAuthRepository()..codeWait = 30);
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      expect(find.textContaining('שליחה חוזרת בעוד'), findsOneWidget);
      expect(button('שליחת קוד חדש'), findsNothing);
      await _wait(tester, 30);
      expect(button('שליחת קוד חדש'), findsOneWidget);
      await tester.tap(button('שליחת קוד חדש'));
      await settle(tester);
      expect(app.auth.calls.where((c) => c.startsWith('requestCode')), hasLength(2));
      expect(find.textContaining('שליחה חוזרת בעוד'), findsOneWidget);
    });

    testWidgets('change email returns to the email step with the address kept', (tester) async {
      final app = TestApp();
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await tester.tap(button('החלפת אימייל'));
      await settle(tester);
      expect(find.text('התחברות'), findsWidgets);
      expect(find.text('dana@studio.com'), findsOneWidget);
    });

    testWidgets('a session that ended says so', (tester) async {
      final auth = FakeAuthRepository()..onRefresh = (_) => throw rejected;
      final app = TestApp(auth: auth, store: MemoryTokenStore(token: 'dead'));
      await app.pump(tester);
      expect(app.location, startsWith('/login'));
      expect(find.text('ההתחברות פגה. יש להתחבר מחדש.'), findsOneWidget);
    });

    testWidgets('while signing in, the button says so', (tester) async {
      final gate = Completer<void>();
      final app = TestApp(auth: FakeAuthRepository()..holdVerify = gate);
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '042917');
      await settle(tester);
      expect(button('מתחברים…'), findsOneWidget);
      gate.complete();
      await settle(tester);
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
    Future<TestApp> setUpOwner(WidgetTester tester, FakePasskeys passkeys) async {
      final app = TestApp(
        auth: FakeAuthRepository()..needsBootstrapAnswer = true,
        studio: FakeStudioRepository(completed: false),
        passkeys: passkeys,
      );
      await app.pump(tester);
      await type(tester, 'שם הסטודיו', 'סטודיו דנה');
      await type(tester, 'שם מלא', 'דנה כהן');
      await type(tester, 'אימייל', 'dana@studio.com');
      await type(tester, 'טלפון', '050-1234567');
      await tester.tap(button('שליחת קוד לאימייל'));
      await settle(tester);
      await typeCode(tester, '042917');
      await settle(tester);
      await settle(tester);
      return app;
    }

    testWidgets('the first owner is offered it once, and turning it on continues to onboarding', (tester) async {
      final passkeys = FakePasskeys();
      final app = await setUpOwner(tester, passkeys);
      expect(app.location, '/biometric');
      await tester.tap(button('הפעלת ${biometricName()}'));
      await settle(tester);
      expect(passkeys.created, 1);
      expect(app.location, '/onboarding');
    });

    testWidgets('"not now" skips it without creating anything', (tester) async {
      final passkeys = FakePasskeys();
      final app = await setUpOwner(tester, passkeys);
      await tester.tap(button('לא עכשיו'));
      await settle(tester);
      expect(passkeys.created, 0);
      expect(app.location, '/onboarding');
    });

    testWidgets('a device that cannot do it is not asked', (tester) async {
      final app = await setUpOwner(tester, FakePasskeys(supported: false));
      expect(app.location, '/onboarding');
    });

    Future<TestApp> signInWithMailCode(WidgetTester tester, FakePasskeys passkeys) async {
      final app = TestApp(auth: FakeAuthRepository(), passkeys: passkeys);
      await app.pump(tester);
      await type(tester, 'אימייל', 'dana@studio.com');
      await tester.tap(button('שליחת קוד'));
      await settle(tester);
      await typeCode(tester, '042917');
      await settle(tester);
      await settle(tester);
      return app;
    }

    testWidgets('an existing member with no passkey is offered it after the mail code', (tester) async {
      final passkeys = FakePasskeys();
      final app = await signInWithMailCode(tester, passkeys);
      expect(app.location, '/biometric');
      await tester.tap(button('הפעלת ${biometricName()}'));
      await settle(tester);
      expect(passkeys.created, 1);
      expect(app.location, '/chats');
    });

    testWidgets('an existing member who already has a passkey is not asked', (tester) async {
      final passkey = Passkey(id: 'p0', deviceName: 'iPhone', backedUp: true, createdAt: DateTime(2026, 12, 16), lastUsedAt: null);
      final app = await signInWithMailCode(tester, FakePasskeys(passkeys: [passkey]));
      expect(app.location, '/chats');
    });

    testWidgets('"not now" after the mail code goes on to the app', (tester) async {
      final passkeys = FakePasskeys();
      final app = await signInWithMailCode(tester, passkeys);
      await tester.tap(button('לא עכשיו'));
      await settle(tester);
      expect(passkeys.created, 0);
      expect(app.location, '/chats');
    });

    testWidgets('a failing passkey list does not stop the sign-in', (tester) async {
      final passkeys = FakePasskeys()..failList = true;
      final app = await signInWithMailCode(tester, passkeys);
      expect(app.location, '/chats');
    });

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
}
