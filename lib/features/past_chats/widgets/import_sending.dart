import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/settings_paths.dart';
import '../logic/past_words.dart';
import '../state/import_state.dart';
import 'action_foot.dart';
import 'import_frame.dart';

/// The chats are on their way: how many are here already, and after a failure the button that goes on from there.
class ImportSending extends ConsumerWidget {
  const ImportSending({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(importProvider);
    final error = s.error;
    return ImportStepPage(
      foot: error == null ? null : ActionFoot(label: 'המשך מאיפה שעצר', onPressed: (_) => ref.read(importProvider.notifier).send()),
      children: [
        const StageStepper(labels: importSteps, current: 4),
        const SizedBox(height: Space.xl),
        ImportHeadline(
          error == null ? 'מביאים את השיחות' : 'ההעברה נעצרה באמצע',
          detail: '${s.sent} מתוך ${s.total} כבר כאן.',
        ),
        const SizedBox(height: Space.lg),
        AppProgressBar(value: s.progress.clamp(0, 1), thick: true),
        const SizedBox(height: Space.lg),
        if (error == null)
          Text('אפשר לעבור למסך אחר באפליקציה. אל תסגרו אותה עד הסוף.', style: context.under.copyWith(color: context.colors.textSecondary))
        else
          AppBanner(message: '$error מה שכבר עבר נשמר.', tone: FeedbackTone.danger),
      ],
    );
  }
}

/// Everything is here.
class ImportDone extends ConsumerWidget {
  const ImportDone({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final s = ref.watch(importProvider);
    final waiting = s.total - s.joined;
    void leave(VoidCallback go) {
      go();
      ref.read(importProvider.notifier).finish();
    }

    return ImportStepPage(
      foot: ActionFoot(
        label: waiting > 0 ? 'פתיחת ההיסטוריה' : 'למסך השיחות',
        onPressed: (_) => leave(() => context.go(waiting > 0 ? Paths.history : Paths.chats)),
        otherLabel: 'סיום',
        onOther: (_) => leave(() => goBack(context, fallback: SettingsPaths.home)),
      ),
      children: [
        const SizedBox(height: Space.xl),
        Align(
          alignment: context.onCard ? AlignmentDirectional.centerStart : Alignment.center,
          child: InkCheck(size: 64, color: c.textSuccess),
        ),
        const SizedBox(height: Space.lg),
        Text(
          s.total == 1 ? 'השיחה כאן' : '${chatsCount(s.total)} כאן',
          textAlign: context.onCard ? TextAlign.start : TextAlign.center,
          style: AppText.titleLarge.copyWith(color: c.textPrimary),
        ),
        const SizedBox(height: Space.sm),
        Text(
          switch ((waiting, s.joined)) {
            (_, 0) => 'הן בארכיון ״היסטוריה״. משם אפשר לחדש כל שיחה בהודעת תבנית.',
            (0, _) => 'אלה לקוחות שכבר כתבו כאן, אז ההודעות הישנות נמצאות בתוך השיחה שלהם.',
            (_, 1) => '${chatsCount(waiting)} בארכיון ״היסטוריה״. אחת היא של לקוח שכבר כתב כאן, וההודעות הישנות בתוך השיחה שלו.',
            (_, final joined) => '${chatsCount(waiting)} בארכיון ״היסטוריה״. $joined הן של לקוחות שכבר כתבו כאן, וההודעות הישנות בתוך השיחה שלהם.',
          },
          textAlign: context.onCard ? TextAlign.start : TextAlign.center,
          style: AppText.bodyMedium.copyWith(color: c.textSecondary),
        ),
      ],
    );
  }
}
