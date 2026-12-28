import 'package:flutter/services.dart';
import 'package:inkmind_ui/theme/app_theme.dart';
import 'package:inkmind_ui/ui/ui.dart';
import 'package:material_ui/material_ui.dart';

import '../export/engine_events.dart';
import '../export/export_session.dart';
import '../export/export_step.dart';
import '../export/problem.dart';
import '../widgets/phone_picture.dart';
import '../widgets/step_layout.dart';
import 'problem_words.dart';

/// It stopped: what happened, and what to do so that it works.
class ProblemView extends StatelessWidget {
  const ProblemView({super.key, required this.session, required this.step});

  final ExportSession session;
  final ProblemStep step;

  @override
  Widget build(BuildContext context) {
    final fromBackup = step.source is BackupSource;
    final (:title, :words, :steps) = problemWords(step.problem, fromBackup: fromBackup);
    final settings = step.problem == ExportProblem.noAccess ? session.tools.openFileAccess : null;
    return StepLayout(
      title: title,
      words: words,
      beside: PhonePicture(_scene, plugged: fromBackup ? false : null),
      actions: [
        if (settings != null) AppButton(label: 'לפתוח את ההגדרות', onPressed: settings),
        AppButton(
          label: fromBackup ? 'לבחור גיבוי אחר' : 'לנסות שוב',
          style: settings == null ? AppButtonStyle.primary : AppButtonStyle.secondary,
          onPressed: fromBackup ? session.lookForBackups : session.lookForPhone,
        ),
        if (fromBackup) AppButton(label: 'לחבר iPhone', style: AppButtonStyle.tertiary, onPressed: session.lookForPhone),
        if (step.problem == ExportProblem.unexpected && step.detail.isNotEmpty) _CopyDetails(step.detail),
      ],
      children: [
        if (steps.isNotEmpty) ...[const SizedBox(height: Space.xl), NumberedSteps(steps)],
      ],
    );
  }

  /// What the phone should show for it to work, where the phone is what the person has to see to.
  PhoneScene get _scene => switch (step.problem) {
    ExportProblem.unplugged => PhoneScene.unplugged,
    ExportProblem.notTrusted => PhoneScene.trust,
    ExportProblem.locked => PhoneScene.locked,
    ExportProblem.cancelledOnPhone => PhoneScene.passcode,
    ExportProblem.noSpace => PhoneScene.idle,
    _ => PhoneScene.refused,
  };
}

/// The engine's own words, for whoever helps. They say what broke and hold nothing of the chats.
class _CopyDetails extends StatefulWidget {
  const _CopyDetails(this.detail);

  final String detail;

  @override
  State<_CopyDetails> createState() => _CopyDetailsState();
}

class _CopyDetailsState extends State<_CopyDetails> {
  bool _copied = false;

  @override
  Widget build(BuildContext context) => AppButton(
    label: _copied ? 'הפרטים הועתקו' : 'להעתיק את פרטי התקלה',
    icon: _copied ? AppIcons.check : AppIcons.copy,
    style: AppButtonStyle.tertiary,
    onPressed: () async {
      await Clipboard.setData(ClipboardData(text: widget.detail));
      if (mounted) setState(() => _copied = true);
    },
  );
}
