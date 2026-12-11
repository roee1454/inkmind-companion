import 'package:companion/features/onboarding/data/setup_checklist_repository.dart';
import 'package:companion/features/onboarding/state/setup_checklist_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SetupView', () {
    test('shows the card while something is left', () {
      const view = SetupView(done: {SetupItemId.whatsapp: true, SetupItemId.team: false}, cardDismissed: false);
      expect(view.visible, isTrue);
    });
    test('hides when everything shown is done, when skipped away or when hidden for good', () {
      expect(const SetupView(done: {SetupItemId.whatsapp: true}, cardDismissed: false).visible, isFalse);
      expect(const SetupView(done: {}, cardDismissed: false).visible, isFalse);
      expect(const SetupView(done: {SetupItemId.team: false}, cardDismissed: true).visible, isFalse);
    });
    test('the card can only be hidden once the essentials are done', () {
      expect(const SetupView(done: {SetupItemId.whatsapp: true, SetupItemId.depositMethod: false}, cardDismissed: false).essentialsDone, isFalse);
      expect(const SetupView(done: {SetupItemId.whatsapp: true, SetupItemId.depositMethod: true, SetupItemId.faq: false}, cardDismissed: false).essentialsDone, isTrue);
    });
  });
}
