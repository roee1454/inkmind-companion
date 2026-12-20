import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

class FeedbackSection extends StatelessWidget {
  const FeedbackSection({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'משוב והתקדמות',
      children: [
        PlayDemo(
          label: 'הודעת Toast',
          child: PlayWrap(
            children: [
              AppButton(
                label: 'הצלחה',
                size: AppButtonSize.small,
                style: AppButtonStyle.secondary,
                onPressed: () => AppToast.show(context, 'נשמר בהצלחה'),
              ),
              AppButton(
                label: 'שגיאה',
                size: AppButtonSize.small,
                style: AppButtonStyle.secondary,
                onPressed: () => AppToast.show(context, 'השמירה נכשלה', tone: FeedbackTone.danger),
              ),
              AppButton(
                label: 'עם פעולה',
                size: AppButtonSize.small,
                style: AppButtonStyle.secondary,
                onPressed: () => AppToast.show(
                  context,
                  'התור בוטל',
                  tone: FeedbackTone.neutral,
                  actionLabel: 'ביטול פעולה',
                  onAction: () {},
                ),
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'באנר',
          child: Column(
            spacing: 12,
            children: [
              const AppBanner(message: 'הבוט עובד על השיחה הזו. שלחו הודעה כדי להשתלט.'),
              const AppBanner(message: 'החיבור ליומן Google פג. יש להתחבר מחדש.', tone: FeedbackTone.warning),
              const AppBanner(message: 'לא ניתן לשלוח הודעה מחוץ לחלון 24 השעות.', tone: FeedbackTone.danger),
              AppBanner(message: 'תור אחד לא עודכן ביומן גוגל.', tone: FeedbackTone.danger, actionLabel: 'ניסיון חוזר', onAction: () {}),
              const AppBanner(message: 'הפיקדון אומת.', tone: FeedbackTone.success),
            ],
          ),
        ),
        PlayDemo(
          label: 'פס התקדמות',
          child: Column(
            spacing: 16,
            children: [
              const AppProgressBar(value: 0.4),
              const AppProgressBar(value: 0.7, tone: ProgressTone.accent),
              const AppProgressBar(value: 0.55, thick: true),
              const AppProgressBar(value: 0.3, thick: true, tone: ProgressTone.neutral),
              const AppProgressBar(value: 0.8, thick: true, tone: ProgressTone.warning),
              const AppProgressBar(value: 1, thick: true, tone: ProgressTone.danger),
              // On a staff bubble: a file that is still uploading.
              Builder(
                builder: (context) => Container(
                  padding: const EdgeInsets.all(Space.md),
                  decoration: BoxDecoration(
                    color: context.colors.actionPrimary,
                    borderRadius: Radii.circular(Radii.md),
                  ),
                  child: const AppProgressBar(value: 0.45, tone: ProgressTone.onPrimary),
                ),
              ),
            ],
          ),
        ),
        const PlayDemo(
          label: 'שלבים (שלב 3 מתוך 6)',
          child: AppStepper(steps: 6, current: 3),
        ),
        const PlayDemo(
          label: 'נקודות טעינה',
          child: PlayWrap(
            children: [
              AppDots(size: 6),
              AppDots(size: 8, tone: ProgressTone.accent),
              AppDots(size: 10, tone: ProgressTone.neutral),
            ],
          ),
        ),
        const PlayDemo(label: 'מסך טעינה', child: Center(child: AppLoader())),
        const PlayDemo(
          label: 'ספינר',
          child: PlayWrap(
            children: [
              AppSpinner(),
              AppSpinner(size: SpinnerSize.medium, tone: ProgressTone.accent),
              AppSpinner(size: SpinnerSize.large, tone: ProgressTone.neutral),
            ],
          ),
        ),
      ],
    );
  }
}
