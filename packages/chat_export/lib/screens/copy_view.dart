import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../export/remaining_time.dart';
import '../widgets/phone_picture.dart';
import '../widgets/step_layout.dart';

/// The chats are on their way: how far they are, how long it still takes, and the one thing the phone may ask for.
class CopyView extends StatelessWidget {
  const CopyView({super.key, required this.session, required this.step});

  final ExportSession session;
  final CopyStep step;

  @override
  Widget build(BuildContext context) {
    final fromPhone = step.source is PhoneSource;
    final (String title, String words) = step.passcode
        ? ('הקלידו את קוד הנעילה ב־iPhone', 'ה־iPhone מבקש את הקוד כדי לאשר את ההעתקה. היא מתחילה מיד אחר כך.')
        : switch (step.stage) {
            ExportStage.connecting => ('מתחברים ל־iPhone', 'ייתכן שהוא יבקש את קוד הנעילה. השאירו אותו לידכם.'),
            ExportStage.copying => ('מעתיקים את השיחות', 'אל תנתקו את הכבל. אפשר להמשיך לעבוד במחשב, והוא לא יירדם באמצע.'),
            ExportStage.reading => (
              'מסדרים את השיחות',
              fromPhone ? 'ההעתקה הסתיימה ואפשר לנתק את ה־iPhone. הקובץ מוכן עוד רגע.' : 'הקובץ מוכן בעוד כמה דקות.',
            ),
          };
    return StepLayout(
      title: title,
      words: words,
      beside: PhonePicture(
        step.passcode
            ? PhoneScene.passcode
            : switch (step.stage) {
                ExportStage.connecting => PhoneScene.reading,
                ExportStage.copying => PhoneScene.copying,
                ExportStage.reading => PhoneScene.copied,
              },
        progress: step.percent / 100,
      ),
      actions: [
        if (!step.asksToStop)
          AppButton(
            label: step.stopping ? 'עוצרים' : 'לעצור',
            style: AppButtonStyle.secondary,
            loading: step.stopping,
            onPressed: session.askToStop,
          ),
      ],
      children: [
        const SizedBox(height: Space.xxl),
        if (step.passcode)
          const WaitingLine('מחכים לקוד')
        else if (step.stage == ExportStage.copying)
          _Progress(step: step)
        else
          WaitingLine(step.stage == ExportStage.connecting ? 'עוד רגע' : 'קוראים את ההודעות'),
        if (step.asksToStop) ...[const SizedBox(height: Space.xxl), _StopQuestion(session: session)],
      ],
    );
  }
}

class _Progress extends StatelessWidget {
  const _Progress({required this.step});

  final CopyStep step;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final percent = step.percent.floor();
    final left = step.left;
    return Semantics(
      label: 'הועתקו $percent אחוז',
      child: Column(
        children: [
          AppProgressBar(value: step.percent / 100, thick: true),
          const SizedBox(height: Space.lg),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('$percent%', style: AppText.titleLarge.copyWith(color: c.textBrand)),
              Text(left == null ? 'מחשבים כמה זמן נשאר' : remainingWords(left), style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
            ],
          ),
        ],
      ),
    );
  }
}

/// Asked in its place on the card: an hour of copying should not end on one press.
class _StopQuestion extends StatelessWidget {
  const _StopQuestion({required this.session});

  final ExportSession session;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    container: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const AppBanner(tone: FeedbackTone.warning, message: 'לעצור את ההעתקה? בפעם הבאה היא מתחילה מההתחלה.'),
        const SizedBox(height: Space.lg),
        Wrap(
          spacing: Space.md,
          runSpacing: Space.sm,
          children: [
            AppButton(label: 'להמשיך להעתיק', onPressed: session.goOn),
            AppButton(label: 'לעצור', style: AppButtonStyle.dangerSubtle, onPressed: session.stop),
          ],
        ),
      ],
    ),
  );
}
