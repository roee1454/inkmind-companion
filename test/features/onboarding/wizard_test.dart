import 'dart:ui' show AppLifecycleState, Size;

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/onboarding/data/onboarding_models.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show EditableText;
import 'package:flutter_test/flutter_test.dart';

import '../../support/fakes.dart';
import '../../support/finders.dart';
import '../../support/test_app.dart';

/// A signed-in owner whose studio has not finished setup.
Future<TestApp> open(
  WidgetTester tester, {
  FakeOnboardingRepository? onboarding,
  FakeStudioRepository? studio,
  FakeUrlOpener? opener,
  Size size = const Size(900, 1600),
}) async {
  final app = TestApp(
    onboarding: onboarding,
    studio: studio ?? FakeStudioRepository(completed: false),
    opener: opener,
    store: MemoryTokenStore(token: 'r'),
  );
  await app.pump(tester, size: size);
  return app;
}

Future<void> start(WidgetTester tester) async {
  await tester.tap(button('בואו נתחיל'));
  await settle(tester);
}

Future<void> go(WidgetTester tester, String label) async {
  await tester.tap(button(label));
  await settle(tester);
}

void main() {
  group('welcome and resume', () {
    testWidgets('a studio with things to fill in starts at the welcome page', (tester) async {
      final app = await open(tester);
      expect(app.location, '/onboarding');
      expect(find.text('ברוכים הבאים'), findsOneWidget);
      expect(find.text('השם ומספר הטלפון שלכם'), findsOneWidget);
      expect(button('בואו נתחיל'), findsOneWidget);
    });

    testWidgets('only optional steps left opens the calendar step', (tester) async {
      final onboarding = FakeOnboardingRepository()..gapList = const [];
      await open(tester, onboarding: onboarding);
      expect(find.text('שלב 4 מתוך 6'), findsOneWidget);
      expect(find.text('לא מחובר'), findsOneWidget);
    });

    testWidgets('a calendar the Google sign-in already connected is not asked again', (tester) async {
      final onboarding = FakeOnboardingRepository()..calendarConnectedAnswer = true;
      await open(tester, onboarding: onboarding);
      expect(find.textContaining('חיבור יומן גוגל'), findsNothing);
      await start(tester);
      expect(find.text('שלב 1 מתוך 5'), findsOneWidget);
    });

    testWidgets('a server that cannot be reached offers a retry', (tester) async {
      final onboarding = FakeOnboardingRepository()..loadError = AppError.network;
      await open(tester, onboarding: onboarding);
      expect(find.text('לא הצלחנו לטעון את ההגדרות'), findsOneWidget);
      onboarding.loadError = null;
      await tester.tap(find.text('נסו שוב'));
      await settle(tester);
      expect(find.text('ברוכים הבאים'), findsOneWidget);
    });

    testWidgets('a wide window puts the steps beside the brand panel', (tester) async {
      await open(tester, size: const Size(1440, 900));
      expect(find.text('כל הסטודיו במקום אחד'), findsOneWidget);
      expect(button('בואו נתחיל'), findsOneWidget);
    });
  });

  group('details and portfolio', () {
    testWidgets('step 1 asks for the name and phone, prefilled', (tester) async {
      await open(tester);
      await start(tester);
      expect(find.text('הפרטים שלכם'), findsOneWidget);
      expect(find.text('שלב 1 מתוך 6'), findsOneWidget);
      expect(tester.widget<EditableText>(inputLabelled('שם מלא')).controller.text, 'דנה כהן');
      expect(tester.widget<EditableText>(inputLabelled('טלפון (רק הצוות רואה)')).controller.text, '050-1234567');
    });

    testWidgets('an empty name is marked and nothing is saved', (tester) async {
      final app = await open(tester);
      await start(tester);
      await type(tester, 'שם מלא', ' ');
      await go(tester, 'אישור והמשך');
      expect(find.text('שם מלא הוא שדה חובה'), findsOneWidget);
      expect(app.onboarding.calls, isEmpty);
    });

    testWidgets('a short phone is marked and nothing is saved', (tester) async {
      final app = await open(tester);
      await start(tester);
      await type(tester, 'טלפון (רק הצוות רואה)', '050');
      await go(tester, 'אישור והמשך');
      expect(find.text('נא להזין מספר טלפון תקין'), findsOneWidget);
      expect(app.onboarding.calls, isEmpty);
    });

    testWidgets('confirming saves the phone and moves to the portfolio', (tester) async {
      final app = await open(tester);
      await start(tester);
      await go(tester, 'אישור והמשך');
      expect(app.onboarding.calls, ['details:דנה כהן|050-1234567']);
      expect(find.text('איפה רואים את העבודות שלכם?'), findsOneWidget);
      expect(find.text('שלב 2 מתוך 6'), findsOneWidget);
    });

    testWidgets('an empty portfolio is marked, a link moves on to the hours', (tester) async {
      final app = await open(tester);
      await start(tester);
      await go(tester, 'אישור והמשך');
      await go(tester, 'המשך');
      expect(find.text('קישור לתיק עבודות או לאינסטגרם'), findsWidgets);
      expect(app.onboarding.calls, ['details:דנה כהן|050-1234567']);
      await type(tester, 'קישור לתיק עבודות או לאינסטגרם', 'instagram.com/dana.ink');
      await go(tester, 'המשך');
      expect(app.onboarding.calls.last, 'portfolio:instagram.com/dana.ink');
      expect(find.text('שעות העבודה שלכם'), findsOneWidget);
    });

    testWidgets('a server error shows its banner and stays on the step', (tester) async {
      final onboarding = FakeOnboardingRepository()..saveError = const AppError(code: 'forbidden', message: 'אין לך הרשאה.', status: 403);
      await open(tester, onboarding: onboarding);
      await start(tester);
      await go(tester, 'אישור והמשך');
      expect(find.text('אין לך הרשאה.'), findsOneWidget);
      expect(find.text('הפרטים שלכם'), findsOneWidget);
    });

    testWidgets('back returns to the previous step, and from the first step to the welcome page', (tester) async {
      await open(tester);
      await start(tester);
      await go(tester, 'אישור והמשך');
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await settle(tester);
      expect(find.text('הפרטים שלכם'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('חזרה'));
      await settle(tester);
      expect(find.text('ברוכים הבאים'), findsOneWidget);
    });
  });

  group('working hours', () {
    Future<TestApp> toHours(WidgetTester tester, {FakeOnboardingRepository? onboarding}) async {
      final app = await open(tester, onboarding: onboarding);
      await start(tester);
      await go(tester, 'אישור והמשך');
      await type(tester, 'קישור לתיק עבודות או לאינסטגרם', 'instagram.com/dana.ink');
      await go(tester, 'המשך');
      return app;
    }

    testWidgets('a new studio starts with Sunday to Friday open and Saturday closed', (tester) async {
      await toHours(tester);
      final switches = tester.widgetList<AppSwitch>(find.byType(AppSwitch)).toList();
      expect(switches.map((s) => s.value), [true, true, true, true, true, true, false]);
    });

    testWidgets('with every day off it asks for at least one', (tester) async {
      final app = await toHours(tester);
      for (var i = 0; i < 6; i++) {
        await tester.tap(find.byType(AppSwitch).at(i));
        await tester.pump();
      }
      await go(tester, 'המשך');
      expect(find.text('חובה להגדיר לפחות יום עבודה אחד פעיל'), findsOneWidget);
      expect(app.onboarding.savedHours, isEmpty);
    });

    testWidgets('saving sends one window per open day, Friday ending at 14:00', (tester) async {
      final app = await toHours(tester);
      await go(tester, 'המשך');
      expect(app.onboarding.savedHours, hasLength(6));
      final friday = app.onboarding.savedHours.last;
      expect(friday.dayOfWeek, 5);
      expect(WorkWindow.format(friday.start), '09:00');
      expect(WorkWindow.format(friday.end), '14:00');
      expect(find.text('שלב 4 מתוך 6'), findsOneWidget);
      expect(find.text('לא מחובר'), findsOneWidget);
    });

    testWidgets('hours already on the server are shown', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..profileAnswer = MemberProfile(
          phone: '050-1234567',
          portfolioUrl: 'instagram.com/dana.ink',
          workHours: [for (var d = 0; d < 5; d++) WorkWindow(dayOfWeek: d, start: WorkWindow.parse('10:00'), end: WorkWindow.parse('19:00'))],
        );
      await toHours(tester, onboarding: onboarding);
      final switches = tester.widgetList<AppSwitch>(find.byType(AppSwitch)).toList();
      expect(switches.map((s) => s.value), [true, true, true, true, true, false, false]);
      expect(find.text('10:00 – 19:00'), findsWidgets);
    });
  });

  group('calendar', () {
    Future<TestApp> toCalendar(WidgetTester tester, {FakeOnboardingRepository? onboarding, FakeUrlOpener? opener}) async {
      final app = await open(tester, onboarding: onboarding ?? (FakeOnboardingRepository()..gapList = const []), opener: opener);
      return app;
    }

    testWidgets('not connected offers connecting or skipping', (tester) async {
      await toCalendar(tester);
      expect(find.text('לא מחובר'), findsOneWidget);
      expect(find.text('תורים חדשים מופיעים ביומן אוטומטית'), findsOneWidget);
      expect(button('דלגו לבינתיים'), findsOneWidget);
      expect(button('המשך'), findsNothing);
    });

    testWidgets('connecting opens Google and waits; coming back picks up the approval', (tester) async {
      final app = await toCalendar(tester);
      await tester.tap(find.widgetWithText(AppButton, 'חיבור יומן גוגל'));
      await settle(tester);
      expect(app.opener.opened.single.toString(), 'https://accounts.google.test/consent');
      expect(find.text('ממתין לאישור'), findsOneWidget);

      app.onboarding.calendarConnectedAnswer = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await settle(tester);
      expect(find.text('מחובר'), findsOneWidget);
      expect(button('המשך'), findsOneWidget);
      expect(button('דלגו לבינתיים'), findsNothing);
    });

    testWidgets('a connection that fails says so and can be retried', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..gapList = const []
        ..connectError = const AppError(code: 'google_not_configured', message: 'חיבור גוגל לא הוגדר בשרת.', status: 409);
      await toCalendar(tester, onboarding: onboarding);
      await tester.tap(find.widgetWithText(AppButton, 'חיבור יומן גוגל'));
      await settle(tester);
      expect(find.text('החיבור נכשל'), findsOneWidget);
      expect(find.text('חיבור גוגל לא הוגדר בשרת.'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'ניסיון חוזר'), findsOneWidget);
    });

    testWidgets('a window that cannot open counts as a failure', (tester) async {
      final opener = FakeUrlOpener()..result = false;
      await toCalendar(tester, opener: opener);
      await tester.tap(find.widgetWithText(AppButton, 'חיבור יומן גוגל'));
      await settle(tester);
      expect(find.text('החיבור נכשל'), findsOneWidget);
    });

    testWidgets('skipping moves to the team step', (tester) async {
      await toCalendar(tester);
      await go(tester, 'דלגו לבינתיים');
      expect(find.text('הזמנת צוות'), findsOneWidget);
      expect(find.text('שלב 5 מתוך 6'), findsOneWidget);
    });
  });

  group('team', () {
    Future<TestApp> toTeam(WidgetTester tester, {FakeOnboardingRepository? onboarding}) async {
      final app = await open(tester, onboarding: onboarding ?? (FakeOnboardingRepository()..gapList = const []));
      await go(tester, 'דלגו לבינתיים');
      return app;
    }

    testWidgets('an empty form is marked', (tester) async {
      final app = await toTeam(tester);
      await go(tester, 'שליחת הזמנה');
      expect(find.text('השם חייב להכיל לפחות 2 תווים'), findsOneWidget);
      expect(find.text('נא להזין אימייל תקין'), findsOneWidget);
      expect(app.onboarding.invited, isEmpty);
    });

    testWidgets('sending shows the link once, and another invite starts a fresh form', (tester) async {
      final app = await toTeam(tester);
      await type(tester, 'שם מלא', 'ליאור לוי');
      await type(tester, 'אימייל', ' Lior@Studio.com ');
      await go(tester, 'שליחת הזמנה');
      expect(app.onboarding.invited, ['ליאור לוי|lior@studio.com|staff']);
      expect(find.text('ההזמנה נשלחה'), findsOneWidget);
      expect(find.text('האימייל נשלח אל lior@studio.com'), findsOneWidget);
      expect(find.text('https://app.test/invite?token=abc'), findsOneWidget);
      expect(find.text('הקישור מוצג פעם אחת בלבד. שמרו אותו לפני שתמשיכו.'), findsOneWidget);

      await go(tester, 'הזמנת עוד חבר צוות');
      expect(find.text('הזמנת צוות'), findsOneWidget);
      expect(find.text('lior@studio.com'), findsNothing);
    });

    testWidgets('copying the link puts it on the clipboard', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await toTeam(tester);
      await type(tester, 'שם מלא', 'ליאור לוי');
      await type(tester, 'אימייל', 'lior@studio.com');
      await go(tester, 'שליחת הזמנה');
      await go(tester, 'העתקת קישור');
      expect(copied, 'https://app.test/invite?token=abc');
      expect(find.text('הקישור הועתק'), findsOneWidget);
    });

    testWidgets('an email that could not be sent says to share the link', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..gapList = const []
        ..inviteAnswer = const TeamInvite(inviteUrl: 'https://app.test/invite?token=abc', emailSent: false);
      await toTeam(tester, onboarding: onboarding);
      await type(tester, 'שם מלא', 'ליאור לוי');
      await type(tester, 'אימייל', 'lior@studio.com');
      await go(tester, 'שליחת הזמנה');
      expect(find.text('לא הצלחנו לשלוח אימייל. שלחו את הקישור בעצמכם.'), findsOneWidget);
    });

    testWidgets('an email already in use shows the server message on the form', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..gapList = const []
        ..inviteError = const AppError(code: 'email_in_use', message: 'כתובת האימייל כבר בשימוש.', status: 409);
      await toTeam(tester, onboarding: onboarding);
      await type(tester, 'שם מלא', 'ליאור לוי');
      await type(tester, 'אימייל', 'lior@studio.com');
      await go(tester, 'שליחת הזמנה');
      expect(find.text('כתובת האימייל כבר בשימוש.'), findsOneWidget);
      expect(find.text('הזמנת צוות'), findsOneWidget);
    });
  });

  group('finishing', () {
    Future<TestApp> toFinish(WidgetTester tester, {FakeOnboardingRepository? onboarding, FakeStudioRepository? studio}) async {
      final app = await open(tester, onboarding: onboarding ?? (FakeOnboardingRepository()..gapList = const []), studio: studio);
      await go(tester, 'דלגו לבינתיים');
      await go(tester, 'דלגו לבינתיים');
      return app;
    }

    testWidgets('finishing shows the all-set page and then enters the app', (tester) async {
      final studio = FakeStudioRepository(completed: false);
      final app = await toFinish(tester, studio: studio);
      expect(app.onboarding.calls, contains('complete'));
      expect(find.text('הכול מוכן'), findsOneWidget);
      studio.completed = true;
      await go(tester, 'כניסה ללוח הבקרה');
      await settle(tester);
      expect(app.location, '/chats');
    });

    testWidgets('when the server says something is missing, the incomplete page names it and leads to the step', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..gapList = const []
        ..completeError = const AppError(code: 'onboarding_incomplete', message: 'לא ניתן לסיים עדיין: חסר קישור לתיק עבודות או לאינסטגרם.', status: 409);
      await toFinish(tester, onboarding: onboarding);
      // The server's own list is asked again; it now reports the portfolio.
      expect(find.text('כמעט סיימנו'), findsOneWidget);
      expect(find.text('שלב 6 מתוך 6'), findsOneWidget);
    });

    testWidgets('the incomplete page leads to the missing step', (tester) async {
      final onboarding = FakeOnboardingRepository()
        ..gapList = const []
        ..completeError = const AppError(code: 'onboarding_incomplete', message: 'לא ניתן לסיים עדיין: חסר קישור.', status: 409);
      await open(tester, onboarding: onboarding);
      onboarding.gapList = const [OnboardingGap(step: GapStep.portfolio, message: 'חסר קישור לתיק עבודות או לאינסטגרם.')];
      await go(tester, 'דלגו לבינתיים');
      await go(tester, 'דלגו לבינתיים');
      expect(find.text('לא ניתן לסיים עדיין: חסר קישור לתיק עבודות או לאינסטגרם.'), findsOneWidget);
      await go(tester, 'מעבר לשלב החסר');
      expect(find.text('איפה רואים את העבודות שלכם?'), findsOneWidget);
    });
  });
}
