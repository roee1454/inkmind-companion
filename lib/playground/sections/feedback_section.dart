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
              AppBanner(title: 'לקוח מושחר', message: 'הברזה מתור', tone: FeedbackTone.danger, icon: AppIcons.warning, actionLabel: 'פרטים', quiet: true, onAction: () {}),
              AppBanner(message: 'לדנה לוי יש תור שרשום בפרויקט אחר.', quiet: true, actionLabel: 'שיוך תור לכאן', onAction: () {}),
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
        const PlayDemo(label: 'מסך טעינה (אחרי הסרטון הפותח)', child: Center(child: AppLoader())),
        PlayDemo(
          label: 'וילון דיו (מסכי הכניסה)',
          padded: false,
          child: Builder(
            builder: (context) {
              final colors = inkCurtainColors(context);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(height: 72, color: colors.ink),
                  InkCurtainEdge(ink: colors.ink, splash: colors.splash),
                ],
              );
            },
          ),
        ),
        const PlayDemo(label: 'השלמת פעולה (ווי בדיו)', child: _CompletionDemo()),
        const PlayDemo(label: 'פס סנכרון', padded: false, child: _SyncDemo()),
        const PlayDemo(
          label: 'טעינה של מסך, וטעינה של חלק ממסך',
          padded: false,
          child: Column(children: [SizedBox(height: 220, child: AppLoading()), AppLoading.part()]),
        ),
        PlayDemo(
          label: 'משיכה לרענון',
          padded: false,
          child: SizedBox(
            height: 220,
            child: AppRefresh(
              onRefresh: () => Future<void>.delayed(const Duration(seconds: 2)),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [for (var i = 1; i <= 6; i++) AppListRow(title: 'שורה $i', subtitle: 'משכו למטה כדי לרענן')],
              ),
            ),
          ),
        ),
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

class _CompletionDemo extends StatefulWidget {
  const _CompletionDemo();

  @override
  State<_CompletionDemo> createState() => _CompletionDemoState();
}

class _CompletionDemoState extends State<_CompletionDemo> {
  bool _loading = false;
  bool _done = false;
  int _run = 0;

  Future<void> _go() async {
    setState(() {
      _loading = true;
      _done = false;
    });
    await Future<void>.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    setState(() {
      _loading = false;
      _done = true;
      _run++;
    });
    await Future<void>.delayed(const Duration(milliseconds: 2400));
    if (mounted) setState(() => _done = false);
  }

  @override
  Widget build(BuildContext context) {
    return PlayWrap(
      children: [
        AppButton(
          key: ValueKey(_run),
          label: _done ? 'התשלום נרשם' : 'רישום תשלום',
          loading: _loading,
          done: _done,
          onPressed: _loading || _done ? null : _go,
        ),
        AppButton(
          label: 'הודעה עם ווי',
          style: AppButtonStyle.secondary,
          onPressed: () => AppToast.show(context, 'הסשן נסגר', done: true),
        ),
        InkCheck(key: ValueKey('check$_run'), size: 32),
      ],
    );
  }
}

class _SyncDemo extends StatefulWidget {
  const _SyncDemo();

  @override
  State<_SyncDemo> createState() => _SyncDemoState();
}

class _SyncDemoState extends State<_SyncDemo> {
  bool _syncing = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSyncStrip(syncing: _syncing, label: 'מסנכרן עם היומן…'),
        Padding(
          padding: const EdgeInsets.all(Space.lg),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: _syncing ? 'סיום הסנכרון' : 'התחלת סנכרון',
              size: AppButtonSize.small,
              style: AppButtonStyle.secondary,
              onPressed: () => setState(() => _syncing = !_syncing),
            ),
          ),
        ),
      ],
    );
  }
}
