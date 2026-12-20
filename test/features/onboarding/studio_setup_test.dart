import 'package:companion/features/onboarding/data/setup_repository.dart';
import 'package:flutter_test/flutter_test.dart';

StudioSetup _setup(Map<SetupStepId, bool> done, {Set<SetupStepId> skipped = const {}}) {
  const stages = {
    SetupStepId.whatsapp: 1,
    SetupStepId.workHours: 1,
    SetupStepId.googleCalendar: 1,
    SetupStepId.payment: 1,
    SetupStepId.faq: 2,
    SetupStepId.healthForm: 2,
  };
  final steps = [
    for (final e in stages.entries) SetupStepState(id: e.key, stage: e.value, done: done[e.key] ?? false, dismissed: skipped.contains(e.key)),
  ];
  final open = steps.where((s) => s.open).map((s) => s.stage);
  return StudioSetup(
    steps: steps,
    stage: open.isEmpty ? null : open.reduce((a, b) => a < b ? a : b),
    botReady: steps.where((s) => s.stage == 1).every((s) => s.done),
    cardDismissed: false,
  );
}

void main() {
  test('a skipped step is not open, and does not count as done', () {
    final s = _setup({SetupStepId.faq: false}, skipped: {SetupStepId.faq});
    expect(s.step(SetupStepId.faq)!.open, isFalse);
    expect(s.skipped.map((x) => x.id), [SetupStepId.faq]);
    expect(s.doneCount, 0);
  });

  test('open steps are listed by stage, and the next step stays in the same stage', () {
    final s = _setup({SetupStepId.whatsapp: true, SetupStepId.workHours: true});
    expect(s.openIn(1).map((x) => x.id), [SetupStepId.googleCalendar, SetupStepId.payment]);
    expect(s.nextAfter(SetupStepId.googleCalendar)?.id, SetupStepId.payment);
    expect(s.nextAfter(SetupStepId.payment)?.id, SetupStepId.googleCalendar);
    expect(s.nextAfter(SetupStepId.faq)?.id, SetupStepId.healthForm);
  });

  test('the wire names round-trip, and an unknown one is dropped', () {
    for (final id in SetupStepId.values) {
      expect(SetupStepId.fromWire(id.wire), id);
    }
    expect(SetupStepId.fromWire('links_bio'), isNull);
  });
}
