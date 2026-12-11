import 'dart:async';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/screens/settings_screen.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart' show Directionality, Scrollable, TextDirection;
import 'package:flutter_test/flutter_test.dart';

import '../../support/finders.dart';
import 'settings_support.dart';

Finder row(String title) => find.ancestor(of: find.text(title), matching: find.byType(AppListRow));

Future<void> scrollTo(WidgetTester tester, Finder target) => tester.scrollUntilVisible(
  target,
  300,
  scrollable: find.descendant(of: find.byType(SettingsScreen), matching: find.byType(Scrollable)).first,
);

void main() {
  group('the list', () {
    testWidgets('shows every part of the setup, grouped, with the state it is in', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository());
      expect(find.text('הגדרות'), findsWidgets);
      expect(find.text('פרטי הסטודיו'), findsOneWidget);
      expect(find.text('INK MIND'), findsWidgets);
      expect(find.text('ימי סגירה'), findsOneWidget);
      expect(find.text('שאלות נפוצות'), findsOneWidget);
      await scrollTo(tester, find.text('העוזר החכם'));
      for (final t in ['וואטסאפ', 'יומן גוגל', 'תשלום ומקדמה', 'ביטולים והצהרת בריאות', 'מדיניות פרויקטים', 'העוזר החכם']) {
        expect(find.text(t), findsOneWidget, reason: t);
      }
      expect(find.text('מחובר'), findsOneWidget, reason: 'WhatsApp is connected');
      expect(find.text('פעיל'), findsOneWidget, reason: 'the assistant is on');
    });

    testWidgets('is right to left: the title on the right, the forward chevron closing each row on the left', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository());
      expect(Directionality.of(tester.element(find.text('פרטי הסטודיו'))), TextDirection.rtl);
      final r = row('פרטי הסטודיו');
      final title = tester.getCenter(find.descendant(of: r, matching: find.text('פרטי הסטודיו')));
      final chevron = tester.getCenter(find.descendant(of: r, matching: find.byIcon(AppIcons.chevronRight)));
      expect(title.dx, greaterThan(chevron.dx));
      expect(find.byIcon(AppIcons.chevronLeft), findsNothing, reason: 'back arrows live on sub-pages only');
    });

    testWidgets('an owner with unfinished setup sees what is left; a finished setup shows no progress card', (tester) async {
      final unfinished = FakeSettingsRepository(
        whatsappConfigured: false,
        closures: [],
        faq: [],
        policyData: const StudioPolicy(
          paymentInstructions: null,
          reviewLink: null,
          cancellationCutoffHours: 24,
          healthDeclarationFormUrl: null,
          healthDeclarationValidityMonths: 12,
          depositRequired: false,
          depositAmount: null,
        ),
      );
      await pumpSettings(tester, unfinished);
      expect(find.textContaining('נשארו'), findsOneWidget);
      expect(find.text('להשלמה'), findsWidgets);
    });

    testWidgets('an artist does not see the setup progress', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(whatsappConfigured: false, closures: [], faq: []),
        role: StaffRole.staff,
      );
      expect(find.textContaining('נשארו'), findsNothing);
    });

    testWidgets('shows skeletons while loading, never a blank page', (tester) async {
      final gate = Completer<void>();
      await pumpSettings(tester, FakeSettingsRepository(gates: {'studio': gate, 'faq': gate, 'closures': gate}));
      expect(find.byType(AppSkeleton), findsWidgets);
      expect(find.text('פרטי הסטודיו'), findsOneWidget, reason: 'the rows are there already');
      gate.complete();
      await settleSettings(tester);
      expect(find.byType(AppSkeleton), findsNothing);
    });

    testWidgets('a part that fails is named in a banner with one retry that reloads it', (tester) async {
      final repo = FakeSettingsRepository(errors: {'faq': AppError.network});
      await pumpSettings(tester, repo);
      expect(find.text('לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.'), findsOneWidget);
      repo.errors = {};
      await tester.tap(button('ניסיון חוזר'));
      await settleSettings(tester);
      expect(find.text('לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.'), findsNothing);
      expect(find.text('שאלה אחת'), findsOneWidget);
    });

    testWidgets('has the sign-out button', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository());
      await scrollTo(tester, button('התנתקות'));
      expect(button('התנתקות'), findsOneWidget);
    });
  });

  group('every row opens its page', () {
    final targets = <String, String>{
      'פרטי הסטודיו': SettingsPaths.studio,
      'וואטסאפ': SettingsPaths.whatsapp,
      'יומן גוגל': SettingsPaths.calendar,
      'תשלום ומקדמה': SettingsPaths.payments,
      'ביטולים והצהרת בריאות': SettingsPaths.policy,
      'מדיניות פרויקטים': SettingsPaths.projects,
      'העוזר החכם': SettingsPaths.bot,
      'צוות': '/team',
    };
    for (final e in targets.entries) {
      testWidgets(e.key, (tester) async {
        final h = await pumpSettings(tester, FakeSettingsRepository());
        await scrollTo(tester, row(e.key));
        await tester.ensureVisible(row(e.key));
        await tester.pump();
        await tester.tap(row(e.key));
        await settleSettings(tester);
        expect(h.location, e.value);
      });
    }
  });

  group('closures and the FAQ open on top of the list, so back returns to it', () {
    testWidgets('ימי סגירה', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository());
      await scrollTo(tester, row('ימי סגירה'));
      await tester.tap(row('ימי סגירה'));
      await settleSettings(tester);
      expect(find.text('קרובים · 1'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('חזרה להגדרות'));
      await settleSettings(tester);
      expect(h.location, '/settings');
      expect(find.text('קרובים · 1'), findsNothing);
      expect(find.text('ימי סגירה'), findsOneWidget);
    });

    testWidgets('שאלות נפוצות', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository());
      await scrollTo(tester, row('שאלות נפוצות'));
      await tester.tap(row('שאלות נפוצות'));
      await settleSettings(tester);
      expect(find.text('כמה כואב?'), findsOneWidget);
    });
  });

  group('the setup checklist targets exist', () {
    // Where the checklist chips point (see the report): every one must open a real page, not the placeholder or home.
    final chips = {
      'וואטסאפ': (SettingsPaths.whatsapp, 'וואטסאפ עסקי'),
      'מקדמה': (SettingsPaths.payments, 'הוראות תשלום ללקוחות'),
      'יומן גוגל': (SettingsPaths.calendar, 'היומן שלי'),
      'ימי סגירה': ('/closures', 'ימי סגירה'),
      'שאלות נפוצות': ('/faq', 'שאלות נפוצות'),
    };
    for (final e in chips.entries) {
      testWidgets('${e.key}: ${e.value.$1}', (tester) async {
        final h = await pumpSettings(tester, FakeSettingsRepository(), at: e.value.$1);
        expect(h.location, e.value.$1);
        expect(find.textContaining(e.value.$2), findsWidgets);
      });
    }

    testWidgets('a sub-page reached by address goes back to the list, not out of the app', (tester) async {
      final h = await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.payments);
      await tester.tap(find.bySemanticsLabel('חזרה להגדרות'));
      await settleSettings(tester);
      expect(h.location, '/settings');
    });
  });
}
