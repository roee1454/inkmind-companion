import 'package:companion/features/projects/data/project_models.dart';
import 'package:companion/features/projects/logic/project_format.dart';
import 'package:companion/features/projects/state/projects_state.dart';
import 'package:flutter_test/flutter_test.dart';

ProjectRow row({String stage = 'in_progress', int done = 0, int? est, String? name = 'דנה לוי', String? staff}) => ProjectRow(
  projectId: 'p',
  title: 't',
  stage: stage,
  customerId: 'c',
  customerName: name,
  customerPhone: '+972501234567',
  sessionsDone: done,
  estimatedSessions: est,
  staffName: staff,
  due: 0,
  credit: 0,
);

void main() {
  final now = DateTime(2030, 12, 11, 12);

  test('when something happens: today, tomorrow, or the weekday and date', () {
    expect(whenText(DateTime(2030, 12, 11, 14, 30), now: now), 'היום · 14:30');
    expect(whenText(DateTime(2030, 12, 12, 9, 5), now: now), 'מחר · 09:05');
    expect(whenText(DateTime(2030, 12, 17, 14), now: now), 'יום שלישי 17.12 · 14:00');
  });

  test('how long ago a stage changed', () {
    expect(agoText(DateTime(2030, 12, 11, 8), now: now), 'היום');
    expect(agoText(DateTime(2030, 12, 10, 23), now: now), 'אתמול');
    expect(agoText(DateTime(2030, 12, 8), now: now), 'לפני 3 ימים');
    expect(agoText(DateTime(2030, 12, 1), now: now), 'לפני שבוע');
    expect(agoText(DateTime(2030, 11, 20), now: now), 'לפני 3 שבועות');
    expect(agoText(DateTime(2030, 10, 1), now: now), '1.10');
  });

  test('progress follows the estimate, and says something even without one', () {
    expect(progressLabel(row(done: 2, est: 4)), '2 מתוך ~4 סשנים');
    expect(progressValue(row(done: 2, est: 4)), 0.5);
    expect(progressValue(row(done: 5, est: 4)), 1, reason: 'never past full');
    expect(progressLabel(row(done: 3)), '3 סשנים הושלמו');
    expect(progressLabel(row(done: 1)), 'סשן אחד הושלם');
    expect(progressLabel(row()), isNull);
    expect(progressValue(row(done: 2)), isNull);
  });

  test('the customer is the name, or the phone when nobody gave one', () {
    expect(projectSubtitle(row(staff: 'יובל אברהם')), 'דנה לוי · יובל אברהם');
    expect(projectSubtitle(row(name: null)), '050-123-4567');
    expect(rowInitials('דנה לוי'), 'דל');
    expect(rowInitials(null), isNull);
    expect(rowInitials('050-123-4567'), isNull);
  });

  test('appointment kinds and statuses read in Hebrew', () {
    expect(kindLabel('consultation'), 'ייעוץ');
    expect(kindLabel('touch_up'), 'טאץ׳ אפ');
    expect(kindLabel('session'), 'סשן');
    expect(apptStatusLabel('no_show'), 'לא הגיע');
    expect(apptStatusLabel('pending'), 'ממתין');
  });

  test('the stage chips: consultation covers two stages, the rest one each', () {
    expect(ProjectFilter.consultation.matches('consultation_scheduled'), isTrue);
    expect(ProjectFilter.consultation.matches('consultation_done'), isTrue);
    expect(ProjectFilter.consultation.matches('quoted'), isFalse);
    expect(ProjectFilter.all.matches('anything'), isTrue);
    expect([for (final s in projectFunnel) ProjectFilter.values.where((f) => f != ProjectFilter.all && f.matches(s)).length], everyElement(1));
    expect(ProjectFilter.lost.matches('lost'), isTrue);
  });
}
