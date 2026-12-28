import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/platform/url_opener.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../onboarding/data/setup_repository.dart' show SetupStepId;
import '../../onboarding/state/setup_state.dart';
import '../../settings/widgets/settings_frame.dart';
import '../data/past_chats_repository.dart';
import '../logic/export_program.dart';
import '../logic/past_words.dart';
import '../state/import_state.dart';
import '../state/past_chats_state.dart';
import 'action_foot.dart';
import 'import_frame.dart';
import 'save_first_banner.dart';

/// The first step: what this is, what is done where, and the button that picks the file. Once chats were brought in, it
/// also says how many there are, and is the place to take them all back.
class ImportStart extends ConsumerWidget {
  const ImportStart({super.key, required this.onPick, required this.onNone});

  final ValueChanged<Rect?> onPick;

  /// There is nothing to bring: the step of the setup is skipped.
  final VoidCallback onNone;

  static const _steps = [
    ('שומרים את השיחות לקובץ', 'במחשב Windows, עם תוכנת הייצוא. היא קוראת את השיחות מהטלפון.'),
    ('בוחרים כאן את הקובץ', 'רק קוראים אותו במכשיר הזה. עדיין לא עולה כלום.'),
    ('מסמנים מה להביא', 'מאיזה חודש, ואילו שיחות. מה שלא תסמנו לא יעלה.'),
  ];

  Future<void> _removeAll(BuildContext context, WidgetRef ref, int count) async {
    final sure = await showAppDialog(
      context,
      title: 'למחוק את כל ההיסטוריה?',
      body: '${chatsCount(count)} יימחקו מהאפליקציה לכל הצוות. בוואטסאפ לא יימחק כלום, ואפשר להביא אותן שוב מהקובץ.',
      confirmLabel: 'מחיקת ההיסטוריה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true) return;
    try {
      await ref.read(pastChatsRepositoryProvider).removeAll();
      ref
        ..invalidate(pastChatsProvider)
        ..invalidate(pastCountProvider)
        ..invalidate(setupProvider);
      if (context.mounted) AppToast.show(context, 'ההיסטוריה נמחקה');
    } on AppError catch (e) {
      if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final (:reading, :error) = ref.watch(importProvider.select((s) => (reading: s.reading, error: s.error)));
    final count = ref.watch(pastCountProvider).value ?? 0;
    final open = ref.watch(setupProvider).value?.step(SetupStepId.pastChats)?.open ?? false;
    return ImportStepPage(
      foot: ActionFoot(
        label: reading ? 'קוראים את הקובץ…' : count > 0 ? 'בחירת קובץ נוסף' : 'בחירת קובץ השיחות',
        loading: reading,
        onPressed: onPick,
        otherLabel: open && count == 0 ? 'אין לי שיחות להביא' : null,
        onOther: (_) => onNone(),
      ),
      children: [
        if (error != null) ...[
          AppBanner(message: error, tone: FeedbackTone.danger),
          const SizedBox(height: Space.lg),
        ],
        const ImportHeadline(
          'השיחות מוואטסאפ, גם כאן',
          detail: 'הן יחכו בארכיון ״היסטוריה״, בלי הבוט. לקוח שיכתוב שוב יעלה למסך השיחות.',
        ),
        if (count > 0)
          Padding(
            padding: const EdgeInsets.only(top: Space.lg),
            child: SettingsGroup(
              margin: EdgeInsets.zero,
              children: [
                SettingsNavRow(
                  icon: AppIcons.archive,
                  title: 'פתיחת ההיסטוריה',
                  subtitle: '${chatsCount(count)} בארכיון',
                  onTap: () => context.go(Paths.history),
                ),
              ],
            ),
          ),
        const SaveFirstBanner(margin: EdgeInsets.only(top: Space.lg)),
        const SizedBox(height: Space.xl),
        for (final (i, (title, detail)) in _steps.indexed)
          _Step(number: i + 1, title: title, detail: detail, last: i == _steps.length - 1, action: i == 0 ? const _Program() : null),
        const SizedBox(height: Space.sm),
        Text('תמונות, הקלטות וקבצים לא עוברים. במקומם יהיה כתוב מה היה שם.', style: context.under.copyWith(color: c.textSecondary)),
        if (count > 0) ...[
          const SizedBox(height: Space.xl),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppButton(
              label: 'מחיקת כל ההיסטוריה',
              style: AppButtonStyle.dangerSubtle,
              icon: AppIcons.trash,
              expand: context.onPhone,
              onPressed: () => _removeAll(context, ref, count),
            ),
          ),
        ],
      ],
    );
  }
}

/// The program of the first step: a computer that it runs on downloads it, anything else copies its address to open on one.
class _Program extends ConsumerWidget {
  const _Program();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final file = exportProgramFor(defaultTargetPlatform);
    return AppButton(
      label: file == null ? 'העתקת הקישור לתוכנה' : 'הורדת התוכנה',
      icon: file == null ? AppIcons.copy : AppIcons.download,
      style: AppButtonStyle.secondary,
      size: AppButtonSize.small,
      onPressed: () => file == null
          ? copyText(context, exportProgramPage, done: 'הקישור הועתק. פותחים אותו במחשב Windows')
          : ref.read(urlOpenerProvider).open(file),
    );
  }
}

/// One of the things to do, by its place in the order.
class _Step extends StatelessWidget {
  const _Step({required this.number, required this.title, required this.detail, required this.last, this.action});

  final int number;
  final String title;
  final String detail;
  final bool last;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.only(bottom: last ? Space.md : Space.lg),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.md,
        children: [
          Container(
            width: 28,
            height: 28,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
            child: Text('$number', style: AppText.labelMedium.copyWith(color: c.textBrand)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(padding: const EdgeInsets.only(top: Space.xs), child: Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
                Text(detail, style: context.under.copyWith(color: c.textSecondary)),
                if (action != null) Padding(padding: const EdgeInsets.only(top: Space.sm), child: action),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
