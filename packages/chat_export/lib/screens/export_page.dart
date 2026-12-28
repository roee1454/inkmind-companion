import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/export_session.dart';
import '../export/export_step.dart';
import 'backups_view.dart';
import 'copy_view.dart';
import 'done_view.dart';
import 'phone_view.dart';
import 'problem_view.dart';
import 'ready_view.dart';

/// The one page: how far the person is, a card with the one thing to do now, and where the chats stay.
class ExportPage extends StatelessWidget {
  const ExportPage({super.key, required this.session});

  final ExportSession session;

  static const _stages = ['מחברים', 'מעתיקים', 'שומרים'];

  /// Wider than this the eye travels too far from the words to the picture.
  static const double _widest = 1120;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: session,
    builder: (context, _) {
      final step = session.step;
      return Scaffold(
        backgroundColor: context.colors.bgCanvas,
        body: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _widest),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Space.xxl, Space.xl, Space.xxl, Space.lg),
              child: Column(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: StageTrack(steps: _track(_stageOf(step))),
                  ),
                  const SizedBox(height: Space.lg),
                  Expanded(
                    child: AppCard.pane(
                      child: AnimatedSwitcher(
                        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 220),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        child: KeyedSubtree(key: ValueKey(_viewOf(step)), child: _view(step)),
                      ),
                    ),
                  ),
                  const SizedBox(height: Space.md),
                  const _Private(),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );

  Widget _view(ExportStep step) => switch (step) {
    PhoneStep() => PhoneView(session: session, step: step),
    BackupsStep() => BackupsView(session: session, step: step),
    ReadyStep() => ReadyView(session: session, step: step),
    CopyStep() => CopyView(session: session, step: step),
    DoneStep() => DoneView(session: session, step: step),
    ProblemStep() => ProblemView(session: session, step: step),
  };

  /// What makes one view another one: the page fades between them, and a step that only moves on stays in its place.
  static Object _viewOf(ExportStep step) => step is PhoneStep ? (PhoneStep, PhoneView.sceneOf(step)) : step.runtimeType;

  static int _stageOf(ExportStep step) => switch (step) {
    PhoneStep() || BackupsStep() || ReadyStep() || ProblemStep(source: null) => 0,
    CopyStep() || ProblemStep() => 1,
    DoneStep() => 2,
  };

  static List<TimelineStepData> _track(int current) => [
    for (final (i, label) in _stages.indexed)
      TimelineStepData(
        label: label,
        date: '',
        state: i < current
            ? TimelineState.done
            : i == current
            ? TimelineState.current
            : TimelineState.upcoming,
      ),
  ];
}

/// What whoever lends their phone wants to know, on every step.
class _Private extends StatelessWidget {
  const _Private();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        AppGlyphIcon(AppIcons.shield, size: 18, color: c.iconSecondary),
        const SizedBox(width: Space.sm),
        Flexible(
          child: Text('השיחות נשארות במחשב הזה ולא נשלחות לשום מקום', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ),
      ],
    );
  }
}
