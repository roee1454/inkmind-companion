import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/calendar/data/calendar_repository.dart';
import 'package:companion/features/projects/data/projects_repository.dart';
import 'package:companion/features/projects/logic/project_format.dart';
import 'package:companion/features/projects/data/project_models.dart';
import 'package:flutter_test/flutter_test.dart';

import 'projects_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppError> failure(Future<void> Function() call) async {
    try {
      await call();
    } on AppError catch (e) {
      return e;
    }
    throw StateError('expected the call to fail');
  }

  group('a session waiting to be closed', () {
    test('is on the board from the moment it starts, oldest first, and closing it from the calendar clears it', () async {
      final client = mockApiClient();
      final projects = ProjectsRepository(client.api);
      final calendar = CalendarRepository(client.api);

      var board = await projects.board();
      final p1 = board.projects.firstWhere((p) => p.projectId == 'p-1');
      expect(p1.awaitingClose, isNotNull);
      expect(p1.awaitingClose!.kind, 'session');
      expect(p1.awaitingClose!.sessionNumber, 3);
      expect(board.projects.where((p) => p.awaitingClose != null).map((p) => p.projectId), unorderedEquals(['p-1', 'p-4', 'p-18']));

      // The same appointment is in the calendar, under its project.
      final a = await calendar.appointment(p1.awaitingClose!.appointmentId);
      expect(a.projectId, 'p-1');

      await calendar.closeSession(a.id, finalPrice: 1500, chargeWaived: false);
      board = await projects.board();
      expect(board.projects.firstWhere((p) => p.projectId == 'p-1').awaitingClose, isNull);
      expect(board.projects.firstWhere((p) => p.projectId == 'p-4').awaitingClose, isNotNull);
      final d = await projects.details('p-1');
      expect(d.timeline.where((t) => t.awaitingClose()), isEmpty);
    });

    test('a consultation, a future session and a cancelled one never wait', () async {
      final board = await mockProjectsRepository().board();
      final waiting = board.projects.where((p) => p.awaitingClose != null).map((p) => p.awaitingClose!.kind).toSet();
      expect(waiting, {'session'});
    });
  });

  group('order', () {
    // The server lists a project's history oldest first; the app shows every list newest first.
    test('a project\'s appointments come newest first', () async {
      for (final id in ['p-1', 'p-4', 'p-8']) {
        final t = (await mockProjectsRepository().details(id)).timeline;
        expect(t.length, greaterThan(1), reason: id);
        expect([for (final a in t) a.start], orderedEquals([for (final a in t) a.start]..sort((x, y) => y.compareTo(x))), reason: id);
      }
    });

    test("a project carries the customer's inspiration pictures and receipts (BC-072)", () async {
      final d = await mockProjectsRepository().details('p-1');
      expect(d.inspiration.map((f) => f.name), ['השראה-1.jpg', 'השראה-2.jpg', 'סקיצה-מהלקוח.jpg']);
      expect(d.inspiration.every((f) => f.isPicture && f.receivedAt != null), isTrue);
      expect(d.receipts.single.payment?.amount, 500);
      expect((await mockProjectsRepository().details('p-4')).inspiration, isEmpty);
      expect(const ProjectFile(url: 'u', downloadUrl: 'u', name: 'חוזה.pdf').isPicture, isFalse);
      expect(const ProjectFile(url: 'u', downloadUrl: 'u', name: 'x', mime: 'image/png').isPicture, isTrue);
    });

    test('payments and the finance appointments come newest first', () async {
      final f = await mockProjectsRepository().finance('p-4');
      expect(f.payments.length, greaterThan(1));
      final dates = [for (final p in f.payments) p.receivedAt!];
      expect(dates, orderedEquals([...dates]..sort((x, y) => y.compareTo(x))));
      final starts = [for (final a in f.appointments) a.start];
      expect(starts, orderedEquals([...starts]..sort((x, y) => y.compareTo(x))));
    });
  });

  group('the board', () {
    test('lists every project, newest stage change first, with the stage the server derives', () async {
      final b = await mockProjectsRepository().board();
      expect(b.projects.length, 18);
      expect(b.projects.first.projectId, 'p-14', reason: 'the project that moved an hour ago comes first');
      final byStage = <String, int>{};
      for (final p in b.projects) {
        byStage[p.stage] = (byStage[p.stage] ?? 0) + 1;
      }
      // A completed session outranks a booked one: p-4 has both, so it is "in progress", as the server derives it.
      expect(byStage, {
        'inquiry': 1,
        'consultation_scheduled': 1,
        'consultation_done': 1,
        'quoted': 2,
        'booked': 1,
        'in_progress': 5,
        'completed': 4,
        'lost': 3,
      });
      expect(b.projects.where((p) => !p.closed).length, 11);
    });

    test('a row carries the customer, the artist, progress, the next appointment and the balance', () async {
      final p = (await mockProjectsRepository().board()).projects.firstWhere((p) => p.projectId == 'p-1');
      expect(p.customerName, 'דנה לוי');
      expect(p.staffName, 'רואי חיילי');
      expect(p.stage, 'in_progress');
      expect(p.sessionsDone, 2, reason: 'the cancelled session does not count');
      expect(p.estimatedSessions, 4);
      expect(p.nextAppointmentAt!.isAfter(DateTime.now()), isTrue);
      expect(p.lastSessionAt!.isBefore(DateTime.now()), isTrue);
      expect(p.due, 1100);
      expect(p.credit, 0);
    });

    test('a lost project says why, and a paid deposit with no session yet is credit', () async {
      final b = await mockProjectsRepository().board();
      final lost = b.projects.firstWhere((p) => p.projectId == 'p-6');
      expect(lost.stage, 'lost');
      expect(lost.lostReason, 'price');
      expect(lost.lostNote, contains('מחיר'));
      expect(lost.nextAppointmentAt, isNull);
      expect(b.projects.firstWhere((p) => p.projectId == 'p-10').credit, 200, reason: 'a verified deposit before the first session');
      expect(b.projects.firstWhere((p) => p.projectId == 'p-3').credit, 0, reason: 'a deposit still awaiting verification is not counted');
    });

    test('customers who never asked to book come separately', () async {
      final leads = (await mockProjectsRepository().board()).leads;
      expect(leads.map((l) => l.customerId), ['cust-20', 'cust-21']);
      expect(leads.last.name, isNull);
    });
  });

  group('one project', () {
    test('the timeline numbers the sessions and skips the cancelled one', () async {
      final d = await mockProjectsRepository().details('p-1');
      expect(d.canManage, isTrue);
      // Newest first.
      expect(d.timeline.map((a) => a.kind), ['session', 'session', 'session', 'session', 'session', 'consultation']);
      expect(d.timeline.map((a) => a.sessionNumber), [4, 3, 2, null, 1, null]);
      expect(d.timeline.every((a) => a.sessionCount == 4), isTrue);
      expect(apptLabel(d.timeline[4]), 'סשן 1 מתוך 4');
      expect(apptLabel(d.timeline.last), 'ייעוץ');
      expect(d.reschedules.single.actor, 'רואי חיילי');
    });

    test("offers the customer's other projects and the appointments that sit in them", () async {
      final d = await mockProjectsRepository().details('p-4');
      expect(d.otherProjects.map((o) => o.id).toSet(), {'p-5', 'p-6'});
      expect(d.attachable.length, 2, reason: 'p-5 has one session and p-6 one consultation');
      expect(d.attachable.first.start.isAfter(d.attachable.last.start) || d.attachable.length == 1, isTrue, reason: 'newest first');
    });

    test('the finance adds up: billed against verified payments', () async {
      final f = await mockProjectsRepository().finance('p-8');
      expect(f.billed, 5000);
      expect(f.paid, 2500, reason: 'the rejected 300 is not money received');
      expect(f.due, 2500);
      expect(f.credit, 0);
      expect(f.payments.length, 3);
      expect(f.payments.where((p) => p.status == 'rejected').length, 1);
      final none = await mockProjectsRepository().finance('p-14');
      expect(none.hasMoney, isFalse);
    });

    test('a project that is not there is project_not_found', () async {
      expect((await failure(() => mockProjectsRepository().details('nope'))).code, 'project_not_found');
    });
  });

  group('actions', () {
    test('editing changes the name, quote and estimate but never the stage', () async {
      final r = mockProjectsRepository();
      final before = await r.details('p-3');
      final after = await r.update('p-3', const ProjectEdit(title: 'ציור גדול על הצלע', quoteMin: 700, quoteMax: 1000, estimatedSessions: 2));
      expect(after.title, 'ציור גדול על הצלע');
      expect(after.quoteMin, 700);
      expect(after.quoteMax, 1000);
      expect(after.estimatedSessions, 2);
      expect(after.stage, before.stage);
      expect((await r.details('p-3')).title, 'ציור גדול על הצלע');
    });

    test('a price range with the minimum above the maximum is refused', () async {
      expect((await failure(() => mockProjectsRepository().update('p-3', const ProjectEdit(quoteMin: 2000, quoteMax: 1500)))).code, 'quote_range_invalid');
    });

    test('lost: a future active appointment blocks it, otherwise it records the reason', () async {
      final r = mockProjectsRepository();
      expect((await failure(() => r.markLost('p-4', reason: 'price'))).code, 'project_has_active_appointments');
      final lost = await r.markLost('p-3', reason: 'no_response', note: ' לא ענה  ');
      expect(lost.stage, 'lost');
      expect(lost.lostReason, 'no_response');
      expect(lost.lostNote, 'לא ענה');
      expect((await failure(() => r.markLost('p-3', reason: 'other'))).code, 'project_already_lost');
      expect((await failure(() => r.complete('p-3'))).code, 'project_is_lost');
    });

    test('reopening a lost project puts the stage back to what the appointments say', () async {
      final r = mockProjectsRepository();
      expect((await r.details('p-6')).stage, 'lost');
      final reopened = await r.reopen('p-6');
      expect(reopened.stage, 'quoted', reason: 'a quote was sent, so it is quoted again');
      expect(reopened.lostReason, isNull);
      expect((await failure(() => r.reopen('p-6'))).code, 'project_already_open');
    });

    test('completing by hand, once', () async {
      final r = mockProjectsRepository();
      expect((await r.complete('p-1')).stage, 'completed');
      expect((await failure(() => r.complete('p-1'))).code, 'project_already_completed');
      expect((await r.reopen('p-1')).stage, 'in_progress');
    });

    test("filing an appointment moves it between the customer's projects, and only theirs", () async {
      final r = mockProjectsRepository();
      final from = await r.details('p-5');
      final moved = (await r.details('p-4')).attachable.firstWhere((a) => a.projectTitle == 'כתובת על האמה');
      await r.attach('p-4', moved.id);
      expect((await r.details('p-4')).timeline.map((a) => a.id), contains(moved.id));
      expect((await r.details('p-5')).timeline.length, from.timeline.length - 1);
      expect((await failure(() => r.attach('p-1', 'ap-999'))).code, 'appointment_not_found');
      final other = (await r.details('p-8')).timeline.first.id;
      expect((await failure(() => r.attach('p-4', other))).code, 'project_customer_mismatch');
    });

    test('splitting an appointment out makes a project of its own', () async {
      final r = mockProjectsRepository();
      final session = (await r.details('p-1')).timeline.first;
      final id = await r.split(session.id);
      final created = await r.details(id);
      expect(created.timeline.single.id, session.id);
      expect(created.customerId, 'cust-1');
      expect(created.stage, 'booked');
      expect((await r.board()).projects.any((p) => p.projectId == id), isTrue);
      expect((await r.details('p-1')).timeline.any((a) => a.id == session.id), isFalse);
    });
  });
}
