import 'dart:async';

import 'package:companion/core/auth/session.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/onboarding/data/setup_repository.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/widgets/settings_frame.dart'
    show SettingsGroup;
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart'
    show Directionality, Scrollable, TextDirection;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show RefreshIndicator;

import '../../support/finders.dart';
import 'settings_support.dart';

Finder row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(AppListRow));

Future<void> scrollTo(WidgetTester tester, Finder target) =>
    tester.scrollUntilVisible(
      target,
      300,
      scrollable: find
          .descendant(
            of: find.byType(RefreshIndicator),
            matching: find.byType(Scrollable),
          )
          .first,
    );

void main() {
  group('the list', () {
    testWidgets(
      'shows every part of the setup, grouped, with the state it is in',
      (tester) async {
        await pumpSettings(tester, FakeSettingsRepository());
        expect(find.text('הגדרות'), findsWidgets);
        await scrollTo(tester, find.text('בוט לקוחות'));
        for (final t in [
          'וואטסאפ',
          'יומן גוגל',
          'בוט לקוחות',
          'מעקב לקוחות',
        ]) {
          expect(row(t), findsOneWidget, reason: t);
        }
        expect(
          find.text('מחובר'),
          findsOneWidget,
          reason: 'WhatsApp is connected',
        );
        expect(
          find.text('בפיקוח'),
          findsOneWidget,
          reason: 'the bot drafts and staff send',
        );
      },
    );

    testWidgets(
      'is right to left: the title on the right, the forward chevron closing each row on the left',
      (tester) async {
        await pumpSettings(tester, FakeSettingsRepository());
        expect(
          Directionality.of(tester.element(find.text('וואטסאפ'))),
          TextDirection.rtl,
        );
        final r = row('וואטסאפ');
        final title = tester.getCenter(
          find.descendant(of: r, matching: find.text('וואטסאפ')),
        );
        final chevron = tester.getCenter(
          find.descendant(of: r, matching: find.byIcon(AppIcons.forward)),
        );
        expect(title.dx, greaterThan(chevron.dx));
        expect(
          find.byIcon(AppIcons.back),
          findsOneWidget,
          reason: 'a page under More has a back arrow',
        );
      },
    );

    testWidgets(
      'an owner with stage 1 open sees the stages and only what is missing, by stage',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          setup: studioSetupOf({SetupStepId.whatsapp: true, SetupStepId.workHours: true}),
        );
        expect(find.text('הכנת הסטודיו'), findsOneWidget);
        expect(find.text('2 מתוך 12'), findsOneWidget);
        expect(find.text('שלב 1: נשארו 2 צעדים'), findsOneWidget);
        for (final stage in ['לפני שמתחילים', 'שהבוט יענה טוב יותר', 'לסיום']) {
          expect(find.text(stage), findsWidgets, reason: stage);
        }
        // The bot cannot book yet, so the list starts as "only what is missing": the open steps, not the groups.
        expect(find.text('חיבורים'), findsNothing);
        expect(find.text('יומן גוגל'), findsOneWidget);
        expect(find.text('תשלום ומקדמה'), findsOneWidget);
        expect(find.text('וואטסאפ'), findsOneWidget, reason: 'a done step of the open stage stays, checked');
        expect(find.text('תיק עבודות'), findsNothing, reason: 'later stages are folded');
      },
    );

    testWidgets(
      'turning off "only what is missing" shows the usual groups, with the stage on rows whose step is open',
      (tester) async {
        await pumpSettings(
          tester,
          FakeSettingsRepository(),
          setup: studioSetupOf({SetupStepId.whatsapp: true, SetupStepId.workHours: true}),
        );
        await tester.tap(find.byType(AppSwitch));
        await settleSettings(tester);
        expect(find.text('חיבורים'), findsOneWidget);
        expect(
          find.descendant(of: row('יומן גוגל'), matching: find.text('שלב 1')),
          findsOneWidget,
        );
        expect(
          find.descendant(of: row('וואטסאפ'), matching: find.text('מחובר')),
          findsOneWidget,
        );
      },
    );

    testWidgets('a finished setup shows no card and no stage badges', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        setup: studioSetupOf({for (final id in SetupStepId.values) id: true}),
      );
      expect(find.text('הכנת הסטודיו'), findsNothing);
      expect(find.textContaining('שלב '), findsNothing);
      expect(find.text('חיבורים'), findsOneWidget);
    });

    testWidgets('an artist does not see the setup progress', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(
          whatsappConfigured: false,
          closures: [],
          faq: [],
        ),
        role: StaffRole.staff,
      );
      expect(find.textContaining('נשארו'), findsNothing);
    });

    testWidgets('shows skeletons while loading, never a blank page', (
      tester,
    ) async {
      final gate = Completer<void>();
      await pumpSettings(
        tester,
        FakeSettingsRepository(gates: {'policy': gate, 'whatsapp': gate}),
      );
      expect(find.byType(AppSkeleton), findsWidgets);
      expect(
        find.text('וואטסאפ'),
        findsOneWidget,
        reason: 'the rows are there already',
      );
      gate.complete();
      await settleSettings(tester);
      expect(find.byType(AppSkeleton), findsNothing);
    });

    testWidgets(
      'a part that fails is named in a banner with one retry that reloads it',
      (tester) async {
        final repo = FakeSettingsRepository(
          errors: {'policy': AppError.network},
        );
        await pumpSettings(tester, repo);
        expect(
          find.text(
            'לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.',
          ),
          findsOneWidget,
        );
        repo.errors = {};
        await tester.tap(button('ניסיון חוזר'));
        await settleSettings(tester);
        expect(
          find.text(
            'לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.',
          ),
          findsNothing,
        );
        expect(find.text('בוט לקוחות'), findsOneWidget);
      },
    );

    testWidgets(
      'an admin has a studio section with work hours, team and closures, the pages the setup sends them to',
      (tester) async {
        final h = await pumpSettings(tester, FakeSettingsRepository());
        await scrollTo(tester, find.text('חגים וסגירות'));
        expect(find.text('הסטודיו'), findsOneWidget);
        for (final t in ['שעות עבודה', 'צוות', 'חגים וסגירות']) {
          expect(row(t), findsOneWidget, reason: t);
        }
        for (final gone in ['פרטי הסטודיו', 'שאלות נפוצות']) {
          expect(find.text(gone), findsNothing, reason: gone);
        }
        await tester.tap(find.text('שעות עבודה'));
        await settleSettings(tester);
        expect(h.location, '/team');
      },
    );

    testWidgets('an artist has no studio section', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), role: StaffRole.staff);
      expect(find.text('הסטודיו'), findsNothing);
    });

    testWidgets(
      'one System section holds the monthly costs, permissions and theme',
      (tester) async {
        await pumpSettings(tester, FakeSettingsRepository());
        await scrollTo(tester, find.text('ערכת נושא'));
        expect(find.text('מערכת'), findsOneWidget);
        expect(find.text('במכשיר הזה'), findsNothing);
        final system = find.ancestor(
          of: find.text('מערכת'),
          matching: find.byType(SettingsGroup),
        );
        for (final t in ['עלויות חודשיות', 'הרשאות', 'ערכת נושא']) {
          expect(
            find.descendant(of: system, matching: find.text(t)),
            findsOneWidget,
            reason: t,
          );
        }
        final connections = find.ancestor(
          of: find.text('חיבורים'),
          matching: find.byType(SettingsGroup),
        );
        expect(
          find.descendant(
            of: connections,
            matching: find.text('עלויות חודשיות'),
          ),
          findsNothing,
        );
      },
    );

    testWidgets('staff see permissions and theme but not the costs', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        role: StaffRole.staff,
      );
      await scrollTo(tester, find.text('ערכת נושא'));
      expect(find.text('מערכת'), findsOneWidget);
      expect(row('הרשאות'), findsOneWidget);
      expect(find.text('עלויות חודשיות'), findsNothing);
    });

    testWidgets('has the sign-out button', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository());
      await scrollTo(tester, button('התנתקות'));
      expect(button('התנתקות'), findsOneWidget);
    });
  });

  group('every row opens its page', () {
    final targets = <String, String>{
      'וואטסאפ': SettingsPaths.whatsapp,
      'יומן גוגל': SettingsPaths.calendar,
      'בוט לקוחות': SettingsPaths.customerBot,
      'מעקב לקוחות': SettingsPaths.tracking,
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

  group('the setup checklist targets exist', () {
    // Where the checklist chips point (see the report): every one must open a real page, not the placeholder or home.
    final chips = {
      'וואטסאפ': (SettingsPaths.whatsapp, 'וואטסאפ עסקי'),
      'מקדמה': (SettingsPaths.botDeposit, 'איך משלמים'),
      'יומן גוגל': (SettingsPaths.calendar, 'היומן שלי'),
      'ימי סגירה': ('/closures', 'ימי סגירה'),
      'שאלות נפוצות': (SettingsPaths.botFaq, 'שאלות נפוצות'),
    };
    for (final e in chips.entries) {
      testWidgets('${e.key}: ${e.value.$1}', (tester) async {
        final h = await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: e.value.$1,
        );
        expect(h.location, e.value.$1);
        expect(find.textContaining(e.value.$2), findsWidgets);
      });
    }

    testWidgets(
      'a sub-page reached by address goes back to the list, not out of the app',
      (tester) async {
        final h = await pumpSettings(
          tester,
          FakeSettingsRepository(),
          at: SettingsPaths.tracking,
        );
        await tester.tap(find.bySemanticsLabel('חזרה'));
        await settleSettings(tester);
        expect(h.location, '/settings');
      },
    );
  });
}
