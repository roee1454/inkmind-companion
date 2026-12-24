import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_models.dart' show ApptStatus;
import 'package:companion/features/calendar/widgets/appointment_table.dart';
import 'package:companion/features/chats/modals/sheet_frame.dart';
import 'package:companion/features/projects/data/project_models.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:companion/features/projects/widgets/project_widgets.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/finders.dart';
import 'projects_support.dart';

Finder card(String title) => find.ancestor(of: find.text(title), matching: find.byType(ProjectCard));

/// Taps a stage chip, scrolling the chip row to it first (the test font is wide, so the last chips start off screen).
Future<void> tapChip(WidgetTester tester, String label) async {
  final chip = find.widgetWithText(AppChip, label);
  final row = find.descendant(
    of: find.descendant(of: find.byType(CustomScrollView), matching: find.byWidgetPredicate((w) => w is ListView && w.scrollDirection == Axis.horizontal)),
    matching: find.byType(Scrollable),
  );
  // Build the chip (the row is lazy), then bring it on screen.
  if (chip.evaluate().isEmpty) await tester.scrollUntilVisible(chip, 120, scrollable: row);
  await tester.ensureVisible(chip);
  await tester.pump();
  await tester.tap(chip);
  await settleProjects(tester);
}

/// Opens the search field under the top bar with its icon.
Future<void> openSearch(WidgetTester tester) async {
  await tester.tap(find.bySemanticsLabel('חיפוש'));
  await settleProjects(tester);
}

/// Scrolls the list to a project's card and taps it (the list is lazy, and the test font is wide).
Future<void> openCard(WidgetTester tester, String title) async {
  final list = find.byWidgetPredicate((w) => w is Scrollable && w.axis == Axis.vertical).first;
  await tester.scrollUntilVisible(find.text(title), 200, scrollable: list);
  await tester.tap(card(title));
  await settleProjects(tester);
}

/// The n-th text input of the open sheet: name, minimum, maximum, sessions.
Finder sheetField(int n) => find.descendant(of: find.byType(SheetFrame), matching: find.byType(EditableText)).at(n);

/// Wide enough for the list and the open project side by side, and tall enough that the lazy lists build the whole panel.
const wide = Size(1280, 2600);

void main() {
  group('the list', () {
    testWidgets('shows the tabs with their counts and the newest project first', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      expect(find.text('פרויקטים'), findsWidgets);
      expect(find.text('18'), findsOneWidget, reason: 'projects tab count');
      expect(find.text('2'), findsOneWidget, reason: 'leads tab count');
      expect(find.text('ללא פרויקט'), findsOneWidget);
      expect(card('ורד קטן · צוואר'), findsOneWidget);
      expect(find.text('פנייה'), findsWidgets, reason: 'the stage and the chip');
    });

    testWidgets('a card is compact: the project and its stage, who it is for and how far along, and one line of what needs attention', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      await tapChip(tester, 'בעבודה');
      final c = card('קעקוע שרוול · זרוע ימין');
      expect(c, findsOneWidget);
      expect(find.descendant(of: c, matching: find.text('דנה לוי · 2 מתוך ~4 סשנים')), findsOneWidget);
      expect(find.descendant(of: c, matching: find.text('בעבודה')), findsOneWidget);
      expect(find.descendant(of: c, matching: find.text('חייב ₪1,100')), findsOneWidget, reason: 'what is owed is the thing worth a line');
      expect(find.descendant(of: c, matching: find.byGlyph(AppIcons.calendar)), findsOneWidget, reason: 'and so is the next appointment');
      // The quote and the progress bar moved to the project's page.
      expect(find.descendant(of: c, matching: find.text('₪1,800–2,400')), findsNothing);
      expect(find.descendant(of: c, matching: find.byType(AppProgressBar)), findsNothing);
      expect(find.descendant(of: c, matching: find.byGlyph(AppIcons.forward)), findsNothing);
    });

    testWidgets('every card has the same three lines, so a plain one is not much shorter than one with attention lines', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      await tapChip(tester, 'פנייה');
      final plain = tester.getSize(card('ורד קטן · צוואר')).height;
      expect(plain, lessThan(100), reason: 'title, who it is for, and the stage');
      expect(find.descendant(of: card('ורד קטן · צוואר'), matching: find.text('פנייה')), findsOneWidget, reason: 'the stage line is always there');
      await tapChip(tester, 'בעבודה');
      final flagged = tester.getSize(card('שרוול מלא')).height;
      expect(flagged - plain, lessThan(28), reason: 'at most a wrapped line more');
    });

    testWidgets('is right to left: avatar and title on the right, what is owed on the left, the stage under the title', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      final c = card('קעקוע שרוול · זרוע ימין');
      final avatar = tester.getCenter(find.descendant(of: c, matching: find.byType(AppAvatar)));
      final title = find.descendant(of: c, matching: find.text('קעקוע שרוול · זרוע ימין'));
      final owed = tester.getCenter(find.descendant(of: c, matching: find.text('חייב ₪1,100')));
      final stage = find.descendant(of: c, matching: find.text('בעבודה'));
      expect(avatar.dx, greaterThan(tester.getCenter(title).dx));
      expect(tester.getCenter(title).dx, greaterThan(owed.dx));
      expect(tester.getTopRight(stage).dx, closeTo(tester.getTopRight(title).dx - 14, 1), reason: 'the stage starts where the title starts, after its 8 pt dot and a 6 pt gap');
      expect(tester.getCenter(title).dy, lessThan(tester.getCenter(stage).dy));
    });

    testWidgets('the lost chip shows only lost projects, with the reason', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      await tapChip(tester, 'אבודים');
      expect(find.byType(ProjectCard), findsNWidgets(3));
      expect(find.textContaining('סיבה: המחיר היה גבוה מדי'), findsOneWidget);
      expect(find.textContaining('מצאה מחיר זול יותר'), findsOneWidget);
      expect(find.text('סיבה: בחר סטודיו אחר'), findsOneWidget);
    });

    testWidgets('the consultation chip covers both consultation stages', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      await tapChip(tester, 'ייעוץ');
      expect(find.byType(ProjectCard), findsNWidgets(2));
    });

    testWidgets('search finds by project, customer, artist or phone, and says when nothing matches', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      expect(find.byType(EditableText), findsNothing, reason: 'the field stays shut until the search icon is tapped');
      await openSearch(tester);
      await tester.enterText(find.byType(EditableText).first, 'דנה');
      await settleProjects(tester);
      expect(find.byType(ProjectCard), findsNWidgets(2));
      await tester.enterText(find.byType(EditableText).first, '054-222');
      await settleProjects(tester);
      expect(find.byType(ProjectCard), findsNWidgets(3), reason: 'noa has three projects');
      await tester.enterText(find.byType(EditableText).first, 'קקקק');
      await settleProjects(tester);
      expect(find.text('לא נמצאו תוצאות'), findsOneWidget);
      await tester.tap(find.text('ניקוי החיפוש'));
      await settleProjects(tester);
      expect(find.byType(ProjectCard), findsWidgets);
    });

    testWidgets('a filter with nothing in it offers to show everything', (tester) async {
      final r = mockProjectsRepository();
      final container = await pumpProjects(tester, r);
      container.read(projectQueryProvider.notifier).set('קקקק');
      await settleProjects(tester);
      container.read(projectQueryProvider.notifier).set('');
      await tapChip(tester, 'פנייה');
      expect(find.byType(ProjectCard), findsOneWidget);
    });

    testWidgets('the leads tab lists customers who never asked to book, a phone standing in for a missing name', (tester) async {
      await pumpProjects(tester, mockProjectsRepository());
      await tester.tap(find.text('ללא פרויקט'));
      await settleProjects(tester);
      expect(find.text('הדר מילר'), findsOneWidget);
      expect(find.text('050-777-8899'), findsOneWidget);
      expect(find.byType(ProjectCard), findsNothing);
      expect(find.widgetWithText(AppChip, 'אבודים'), findsNothing, reason: 'stage chips belong to the projects tab');
    });
  });

  group('loading, failing and offline', () {
    testWidgets('shows skeleton cards while the board loads', (tester) async {
      await pumpProjects(tester, mockProjectsRepository(), settle: false);
      await tester.pump();
      expect(find.byType(ProjectCardSkeleton), findsWidgets);
      await settleProjects(tester);
      expect(find.byType(ProjectCardSkeleton), findsNothing);
    });

    testWidgets('an unreachable server shows an error with a retry that recovers', (tester) async {
      final repo = FlakyProjectsRepository(mockProjectsRepository())..boardFailure = AppError.network;
      await pumpProjects(tester, repo);
      expect(find.text('לא הצלחנו לטעון את הפרויקטים'), findsOneWidget);
      expect(find.text('אין חיבור לשרת. בדקו את החיבור ונסו שוב.'), findsOneWidget);
      repo.boardFailure = null;
      await tester.tap(find.text('ניסיון חוזר'));
      await settleProjects(tester);
      expect(find.byType(ProjectCard), findsWidgets);
      expect(find.text('לא הצלחנו לטעון את הפרויקטים'), findsNothing);
    });

    testWidgets('a failed refresh keeps the list and says it is offline', (tester) async {
      final repo = FlakyProjectsRepository(mockProjectsRepository());
      final container = await pumpProjects(tester, repo);
      repo.boardFailure = AppError.network;
      await container.read(projectBoardProvider.notifier).refresh();
      await settleProjects(tester);
      expect(find.text('אין חיבור. מציגים פרויקטים שמורים.'), findsOneWidget);
      expect(find.byType(ProjectCard), findsWidgets);
    });
  });

  group('the project panel beside the list (desktop)', () {
    testWidgets('the cards are in pages that fit the window, under the stage filter', (tester) async {
      await pumpProjects(tester, mockProjectsRepository(), size: const Size(1280, 800));
      expectPageFits(tester);
      List<String> onPage() => [for (final e in find.byType(ProjectCard).hitTestable().evaluate()) (e.widget as ProjectCard).project.projectId];
      final pager = tester.getRect(find.byType(AppPager));
      final first = onPage();
      expect(first, isNotEmpty);
      for (final e in find.byType(ProjectCard).hitTestable().evaluate()) {
        expect(tester.getRect(find.byWidget(e.widget)).bottom, lessThanOrEqualTo(pager.top + 0.5), reason: 'a card is never cut by the pager');
      }

      await nextPage(tester);
      await settleProjects(tester);
      expectPageFits(tester);
      expect(onPage().toSet().intersection(first.toSet()), isEmpty, reason: 'no project is on two pages');
      expect(find.text('כל השלבים'), findsOneWidget, reason: 'the stage filter stays over every page');
      expect(tester.takeException(), isNull);
    });

    testWidgets('another stage starts again from the first page', (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: const Size(1280, 800));
      await nextPage(tester);
      await settleProjects(tester);
      expect(pagerOf(tester).page, 1);
      container.read(projectFilterProvider.notifier).set(ProjectFilter.lost);
      await settleProjects(tester);
      container.read(projectFilterProvider.notifier).set(ProjectFilter.all);
      await settleProjects(tester);
      expect(pagerOf(tester).page, 0);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a project opened by its address turns the list to its page, once', (tester) async {
      await pumpProjects(tester, mockProjectsRepository(), size: const Size(1280, 800), selectedId: 'p-6');
      expect(find.text('קעקוע גב').hitTestable(), findsNWidgets(2), reason: 'its row and its page');
      expect(pagerOf(tester).page, isNot(0));
      final there = pagerOf(tester).page;
      pagerOf(tester).onPage(0);
      await settleProjects(tester);
      expect(there, isNot(pagerOf(tester).page));
      expect(pagerOf(tester).page, 0, reason: 'paging away from it stays possible');
    });

    for (final size in const [Size(1024, 700), Size(1280, 800), Size(1920, 1000)]) {
      testWidgets('a very long project name fits at ${size.width.round()}', (tester) async {
        final repo = mockProjectsRepository();
        await tester.runAsync(() => repo.update('p-1', ProjectEdit(title: 'קעקוע שרוול מלא עם פרחים, עלים וציפורים ' * 3, estimatedSessions: 4)));
        await pumpProjects(tester, repo, size: size, selectedId: 'p-1');
        expect(find.textContaining('קעקוע שרוול מלא').hitTestable(), findsAtLeastNWidgets(2), reason: 'its row and its page');
        expect(tester.takeException(), isNull);
        expect(find.widgetWithText(AppButton, 'סגירת סשן 3').hitTestable(), findsOneWidget, reason: 'the name does not push the buttons out');
      });
    }

    testWidgets('the leads tab on a computer says to choose one', (tester) async {
      await pumpProjects(tester, mockProjectsRepository(), size: const Size(1280, 800));
      await tester.tap(find.text('ללא פרויקט (2)'));
      await settleProjects(tester);
      expect(find.text('בחרו פנייה'), findsOneWidget);
      expect(find.byType(StageTrack), findsNothing, reason: 'no project stays open beside them');
    });

    testWidgets('opens the first project by itself, then the one whose card is tapped', (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      expect(find.text('בחרו פרויקט'), findsNothing, reason: 'a computer never starts with an empty half');
      expect(container.read(selectedProjectProvider), container.read(visibleProjectsProvider)!.first.projectId);
      await openCard(tester, 'קעקוע שרוול · זרוע ימין');
      for (final t in ['תורים (6)', 'כספים', 'אסמכתאות (1)', 'קשור לפרויקט', 'פרטים']) {
        expect(find.text(t), findsWidgets, reason: t);
      }
      expect(find.widgetWithText(AppButton, 'עריכה'), findsOneWidget);
      expect(find.byType(StageTrack), findsOneWidget, reason: 'the stages run across the page');
      expect(find.textContaining('סגירת סשן '), findsOneWidget, reason: 'a session that started and was not closed comes first');
      expect(find.text('סימון כהושלם'), findsNothing, reason: 'marking the whole project completed moves to the menu');
    });

    testWidgets("the money block shows what was billed and paid, and what is still owed", (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      container.read(selectedProjectProvider.notifier).set('p-1');
      await settleProjects(tester);
      expect(find.text('יתרה לתשלום'), findsOneWidget);
      expect(find.text('₪1,100'), findsOneWidget);
      expect(find.text('מקדמה'), findsOneWidget);
      expect(find.text('ביט'), findsOneWidget);
      expect(find.text('ממתין לאימות'), findsOneWidget, reason: 'the transfer that nobody verified yet');
      expect(find.text('המקדמה מנוכה מהסשן הראשון'), findsOneWidget);
    });

    testWidgets('a lost project says why and offers only to reopen it', (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      container.read(selectedProjectProvider.notifier).set('p-6');
      await settleProjects(tester);
      expect(find.textContaining('סומן כאבוד · המחיר היה גבוה מדי'), findsOneWidget);
      expect(find.text('פתיחה מחדש'), findsOneWidget);
      expect(find.widgetWithText(AppButton, 'עריכה'), findsNothing);
      expect(find.byType(StageTrack), findsNothing, reason: 'a lost project has no funnel');
    });

    testWidgets('a quoted project says it is waiting for the customer', (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      container.read(selectedProjectProvider.notifier).set('p-3');
      await settleProjects(tester);
      expect(find.textContaining('ממתינים לתשובת הלקוח להצעה'), findsOneWidget);
    });

    testWidgets("an appointment of the customer in another project can be attached", (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      container.read(selectedProjectProvider.notifier).set('p-4');
      await settleProjects(tester);
      expect(find.textContaining('בפרויקט אחר.'), findsOneWidget);
      await tester.tap(find.text('שיוך תור לכאן'));
      await settleProjects(tester);
      expect(find.text('שיוך תור לפרויקט'), findsOneWidget);
      expect(find.textContaining('כרגע בפרויקט: כתובת על האמה'), findsOneWidget);
      await tester.tap(find.text('שיוך לפרויקט'));
      await settleProjects(tester);
      expect(find.text('התור שויך לפרויקט'), findsOneWidget);
      expect(find.text('תורים (5)'), findsOneWidget);
    });
  });

  group('closing a session', () {
    testWidgets('a started session shows a band on its card and a chip counts them; the chip filters to them', (tester) async {
      final container = await pumpProjects(tester, mockProjectsRepository());
      final c = card('קעקוע שרוול · זרוע ימין');
      expect(find.descendant(of: c, matching: find.text('ממתין לסגירה')), findsOneWidget);
      expect(find.descendant(of: c, matching: find.widgetWithText(AppButton, 'סגירת סשן')), findsOneWidget);
      expect(find.descendant(of: card('ורד קטן · צוואר'), matching: find.text('ממתין לסגירה')), findsNothing, reason: 'only a started session asks for it');
      expect(find.text('ממתינים לסגירה (3)'), findsOneWidget, reason: 'p-1, p-4 and p-18 each wait on one');
      expect(container.read(awaitingCloseCountProvider), 3);
      await tapChip(tester, 'ממתינים לסגירה (3)');
      expect(find.byType(ProjectCard), findsNWidgets(3));
    });
  });

  group('actions', () {
    Future<void> openProject(WidgetTester tester, String id) async {
      final container = await pumpProjects(tester, mockProjectsRepository(), size: wide);
      container.read(selectedProjectProvider.notifier).set(id);
      await settleProjects(tester);
    }

    testWidgets('the appointments are listed newest first, the next one on top', (tester) async {
      await openProject(tester, 'p-1');
      final lines = tester.widget<AppointmentTable>(find.byType(AppointmentTable)).lines;
      expect(lines.length, 6);
      expect([for (final l in lines) l.start], orderedEquals([for (final l in lines) l.start]..sort((a, b) => b.compareTo(a))));
      expect(lines.first.status, ApptStatus.confirmed, reason: 'the coming session is on top');
      expect(lines.where((l) => l.waiting), hasLength(1), reason: 'the session that started waits to be closed');
    });

    testWidgets('completing by hand asks first, then the project is completed and can be reopened', (tester) async {
      await openProject(tester, 'p-1');
      await tester.tap(find.bySemanticsLabel('פעולות'));
      await settleProjects(tester);
      await tester.tap(find.text('סימון כהושלם'));
      await settleProjects(tester);
      expect(find.text('בדרך כלל הפרויקט מושלם לבד כשסוגרים את הסשן האחרון. סימון ידני מתאים לחריגים. אפשר לפתוח אותו מחדש בכל שלב.'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'סימון כהושלם').last);
      await settleProjects(tester);
      expect(find.text('הפרויקט סומן כהושלם'), findsOneWidget);
      expect(find.text('הפרויקט הושלם.'), findsOneWidget);
      expect(find.text('פתיחה מחדש'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5)); // the toast sits over the bottom bar until it goes
      await tester.pump(const Duration(seconds: 1));

      await tester.tap(find.text('פתיחה מחדש'));
      await settleProjects(tester);
      await tester.tap(find.widgetWithText(AppButton, 'פתיחה מחדש').last);
      await settleProjects(tester);
      expect(find.text('הפרויקט נפתח מחדש'), findsOneWidget);
      expect(find.text('הפרויקט הושלם.'), findsNothing);
    });

    testWidgets('marking lost needs a reason, and a future appointment blocks it with the server message', (tester) async {
      await openProject(tester, 'p-4');
      await tester.tap(find.bySemanticsLabel('פעולות'));
      await settleProjects(tester);
      await tester.tap(find.text('סימון כאבוד'));
      await settleProjects(tester);
      expect(find.text('מה הסיבה?'), findsOneWidget);
      await tester.tap(find.text('המחיר היה גבוה מדי'));
      await tester.tap(find.widgetWithText(AppButton, 'סימון כאבוד'));
      await settleProjects(tester);
      expect(find.text('לפרויקט יש תור עתידי פעיל. יש לבטל אותו לפני שמסמנים את הפרויקט כאבוד.'), findsOneWidget);
    });

    testWidgets('marking lost with a reason and a note updates the project and the list', (tester) async {
      await openProject(tester, 'p-3');
      await tester.tap(find.bySemanticsLabel('פעולות'));
      await settleProjects(tester);
      await tester.tap(find.text('סימון כאבוד'));
      await settleProjects(tester);
      await tester.tap(find.text('הלקוח הפסיק להגיב'));
      await tester.enterText(find.byType(EditableText).last, 'ניסינו שלוש פעמים');
      await tester.tap(find.widgetWithText(AppButton, 'סימון כאבוד'));
      await settleProjects(tester);
      expect(find.text('הפרויקט סומן כאבוד'), findsOneWidget);
      expect(find.textContaining('סומן כאבוד · הלקוח הפסיק להגיב'), findsOneWidget);
      expect(find.textContaining('ניסינו שלוש פעמים'), findsWidgets);
          });

    testWidgets('editing validates the name and the price range before asking the server', (tester) async {
      await openProject(tester, 'p-3');
      await tester.tap(find.widgetWithText(AppButton, 'עריכה'));
      await settleProjects(tester);
      expect(find.text('עריכת פרויקט'), findsOneWidget);
      await tester.enterText(inputLabelled('שם הפרויקט'), '');
      await tester.tap(find.widgetWithText(AppButton, 'שמירה'));
      await settleProjects(tester);
      expect(find.text('יש לתת לפרויקט שם.'), findsOneWidget);
      await tester.enterText(inputLabelled('שם הפרויקט'), 'ציור גדול');
      await tester.enterText(sheetField(1), '2000');
      await tester.enterText(sheetField(2), '1500');
      await tester.tap(find.widgetWithText(AppButton, 'שמירה'));
      await settleProjects(tester);
      expect(find.text('המחיר המינימלי גבוה מהמקסימלי.'), findsOneWidget);
    });

    testWidgets('a saved edit shows in the panel and in the list', (tester) async {
      await openProject(tester, 'p-3');
      await tester.tap(find.widgetWithText(AppButton, 'עריכה'));
      await settleProjects(tester);
      await tester.enterText(inputLabelled('שם הפרויקט'), 'ציור גדול על הצלע');
      await tester.enterText(sheetField(1), '700');
      await tester.enterText(sheetField(2), '1000');
      await tester.tap(find.widgetWithText(AppButton, 'שמירה'));
      await settleProjects(tester);
      expect(find.text('הפרויקט עודכן'), findsOneWidget);
      expect(find.text('ציור גדול על הצלע'), findsWidgets);
      expect(find.textContaining('700–1,000'), findsWidgets);
    });

    testWidgets('moving an appointment offers the customer\'s other projects and a new one', (tester) async {
      await openProject(tester, 'p-4');
      final row = find.ancestor(of: find.text('סשן 1 מתוך 3'), matching: find.byType(Row)).first;
      await tester.tap(find.descendant(of: row, matching: find.bySemanticsLabel('אפשרויות נוספות')));
      await settleProjects(tester);
      await tester.tap(find.text('העברה לפרויקט אחר'));
      await settleProjects(tester);
      Finder inSheet(String text) => find.descendant(of: find.byType(SheetFrame), matching: find.text(text));
      expect(find.text('העברת תור'), findsOneWidget);
      expect(inSheet('כתובת על האמה'), findsOneWidget);
      expect(inSheet('קעקוע גב'), findsOneWidget);
      expect(inSheet('פרויקט חדש לתור הזה'), findsOneWidget);
      await tester.tap(inSheet('פרויקט חדש לתור הזה'));
      await tester.pump();
      await tester.tap(find.widgetWithText(AppButton, 'הפרדה לפרויקט חדש'));
      await settleProjects(tester);
      expect(find.text('התור הועבר'), findsOneWidget);
      expect(find.text('תורים (3)'), findsOneWidget, reason: 'the appointment left for a project of its own');
    });
  });
}
