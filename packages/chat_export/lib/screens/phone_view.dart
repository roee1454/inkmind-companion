import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../system/system_tools.dart';
import '../system/windows_tools.dart';
import '../widgets/phone_picture.dart';
import '../widgets/step_layout.dart';

/// Until there is an iPhone to read: what to do with the cable, on the phone, or on the computer itself.
class PhoneView extends StatelessWidget {
  const PhoneView({super.key, required this.session, required this.step});

  final ExportSession session;
  final PhoneStep step;

  static PhoneScene sceneOf(PhoneStep step) => switch (step.state) {
    null || DeviceState.none => PhoneScene.unplugged,
    DeviceState.several => PhoneScene.several,
    DeviceState.trust || DeviceState.denied => PhoneScene.trust,
    DeviceState.noDriver => PhoneScene.idle,
    DeviceState.locked => PhoneScene.locked,
    DeviceState.reading || DeviceState.ready => PhoneScene.reading,
  };

  @override
  Widget build(BuildContext context) => switch (step.state) {
    null || DeviceState.none => _step(
      title: 'חברו את ה־iPhone למחשב',
      words: 'בכבל, ישר למחשב ולא דרך מפצל. השאירו את ה־iPhone פתוח ולא נעול.',
      children: [
        const SizedBox(height: Space.xl),
        const WaitingLine('מחכים ל־iPhone, וממשיכים לבד כשהוא מחובר'),
        const SizedBox(height: Space.xl),
        const HelpLine(
          question: 'מחובר ולא קורה כלום?',
          answer: NumberedSteps([
            'פתחו את ה־iPhone. אם יש עליו שאלה על המחשב או על אביזר, אשרו אותה.',
            'נסו כבל אחר. יש כבלים שרק טוענים.',
            'נסו שקע אחר במחשב, או הפעילו מחדש את ה־iPhone.',
          ]),
        ),
      ],
      actions: [_otherWay],
    ),
    DeviceState.several => _step(
      title: 'השאירו רק iPhone אחד מחובר',
      words: 'מחוברים עכשיו כמה מכשירים של Apple, ואי אפשר לדעת ממי להעתיק. נתקו את האחרים.',
      children: [
        const SizedBox(height: Space.xl),
        const WaitingLine('ממשיכים לבד כשנשאר אחד'),
      ],
    ),
    DeviceState.trust => _step(
      title: 'אשרו את המחשב ב־iPhone',
      words: 'על המסך של ${step.name ?? 'ה־iPhone'} מופיעה שאלה אם לתת אמון במחשב הזה. אשרו אותה, והקלידו את קוד הנעילה.',
      children: [
        const SizedBox(height: Space.xl),
        const WaitingLine('מחכים לאישור'),
      ],
    ),
    DeviceState.denied => _step(
      title: 'ה־iPhone לא אישר את המחשב',
      words: 'בלי האישור אי אפשר לקרוא ממנו את השיחות. שאלו שוב, ואשרו על המסך של ה־iPhone.',
      actions: [AppButton(label: 'לשאול שוב', onPressed: session.lookForPhone)],
    ),
    DeviceState.locked => _step(
      title: 'פתחו את הנעילה של ה־iPhone',
      words: 'ה־iPhone מחובר אבל נעול. פתחו אותו, והשאירו אותו פתוח.',
      children: [
        const SizedBox(height: Space.xl),
        const WaitingLine('ממשיכים לבד כשהוא נפתח'),
      ],
    ),
    DeviceState.reading || DeviceState.ready => _step(
      title: 'בודקים את ${step.name ?? 'ה־iPhone'}',
      children: [
        const SizedBox(height: Space.xl),
        const WaitingLine('עוד רגע'),
      ],
    ),
    DeviceState.noDriver => _support(),
  };

  Widget _step({required String title, String? words, List<Widget> children = const [], List<Widget> actions = const []}) =>
      StepLayout(title: title, words: words, actions: actions, beside: PhonePicture(sceneOf(step)), children: children);

  Widget get _otherWay => AppButton(label: 'להשתמש בגיבוי שכבר במחשב', style: AppButtonStyle.secondary, onPressed: session.lookForBackups);

  /// The computer itself lacks what talks to an iPhone.
  Widget _support() {
    final windows = session.tools is WindowsTools, stopped = step.support == PhoneSupport.stopped;
    final byHand = session.tools.openPhoneSupportPage;
    return _step(
      title: stopped
          ? 'הרכיב של Apple לא פועל'
          : windows
          ? 'חסר ב־Windows רכיב של Apple'
          : 'חסרה במחשב התוכנה usbmuxd',
      words: stopped
          ? 'דרכו Windows מדבר עם iPhone. כשתפעילו אותו, Windows יבקש אישור.'
          : windows
          ? 'דרכו Windows מדבר עם iPhone. ההתקנה לוקחת כדקה, ו־Windows יבקש אישור. בהתקנה אתם מאשרים את תנאי השימוש של Apple.'
          : 'דרכה המחשב מדבר עם iPhone. ההתקנה לוקחת כדקה, והמערכת תבקש את הסיסמה של המחשב.',
      children: [
        if (step.fixFailed) ...[
          const SizedBox(height: Space.xl),
          AppBanner(
            tone: FeedbackTone.danger,
            message: stopped
                ? 'הרכיב לא עלה. הפעילו מחדש את המחשב ונסו שוב.'
                : byHand != null
                ? 'ההתקנה לא הצליחה. אפשר להתקין במקומה את Apple Devices מהחנות של Microsoft.'
                : 'ההתקנה לא הצליחה. התקינו את usbmuxd דרך מנהל החבילות של המחשב.',
          ),
        ],
      ],
      actions: [
        AppButton(
          label: step.fixing
              ? (stopped ? 'מפעילים' : 'מתקינים')
              : (step.fixFailed ? 'לנסות שוב' : (stopped ? 'להפעיל את הרכיב' : 'להתקין')),
          loading: step.fixing,
          onPressed: session.fixPhoneSupport,
        ),
        if (step.fixFailed && !stopped && byHand != null)
          AppButton(label: 'לפתוח את החנות', style: AppButtonStyle.secondary, icon: AppIcons.link, onPressed: byHand),
      ],
    );
  }
}
