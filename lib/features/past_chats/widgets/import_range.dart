import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/import_choice.dart';
import '../logic/past_words.dart';
import '../state/import_state.dart';
import 'action_foot.dart';
import 'import_frame.dart';

/// "How far back?": the ranges that make sense for the file, each with how many chats it brings, and a month of one's own.
class ImportRangeStep extends ConsumerWidget {
  const ImportRangeStep({super.key, required this.onOtherFile});

  final ValueChanged<Rect?> onOtherFile;

  Future<void> _month(BuildContext context, WidgetRef ref) async {
    final s = ref.read(importProvider), since = s.file!.since.toLocal(), now = DateTime.now();
    final month = await showAppMonthPicker(
      context,
      title: 'מאיזה חודש להביא?',
      initial: s.range?.from ?? since,
      firstYear: since.year,
      lastYear: now.year,
    );
    if (month != null) ref.read(importProvider.notifier).setMonth(month);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(importProvider);
    final file = s.file, range = s.range;
    if (file == null || range == null) return const SizedBox.shrink();
    final import = ref.read(importProvider.notifier);
    final own = s.ranges.contains(range) ? null : range;
    Widget count(ImportRange r) => Text(chatsCount(r.chats), style: context.under.copyWith(color: context.colors.textSecondary));
    return ImportStepPage(
      foot: ActionFoot(
        label: 'המשך לבחירת השיחות',
        onPressed: range.chats == 0 ? null : (_) => import.toChats(),
        otherLabel: 'בחירת קובץ אחר',
        onOther: onOtherFile,
      ),
      children: [
        const StageStepper(labels: importSteps, current: 2),
        const SizedBox(height: Space.xl),
        ImportHeadline('כמה אחורה להביא?', detail: 'בקובץ ${chatsCount(file.chats.length)}, ${sinceMonth(file.since.toLocal())}.'),
        const SizedBox(height: Space.lg),
        for (final r in s.ranges)
          AppPickRow(
            title: r.label,
            detail: r.from == null ? null : sinceMonth(r.from!),
            trailing: count(r),
            selected: r == range,
            onTap: () => import.setRange(r),
          ),
        AppPickRow(
          title: 'חודש אחר',
          detail: own == null ? 'בוחרים חודש ושנה' : sinceMonth(own.from!),
          trailing: own == null ? AppGlyphIcon(AppIcons.forward, size: 20, color: context.colors.iconSecondary) : count(own),
          selected: own != null,
          divider: false,
          onTap: () => _month(context, ref),
        ),
        if (range.chats == 0) ...[
          const SizedBox(height: Space.md),
          const AppBanner(message: 'אין בקובץ שיחות מהחודש הזה והלאה. בחרו חודש מוקדם יותר.', tone: FeedbackTone.warning),
        ],
        if (file.hiddenNumbers > 0) ...[
          const SizedBox(height: Space.lg),
          Text(
            file.hiddenNumbers == 1
                ? 'שיחה אחת לא נכנסה לקובץ, כי וואטסאפ מסתיר את המספר שלה.'
                : '${chatsCount(file.hiddenNumbers)} לא נכנסו לקובץ, כי וואטסאפ מסתיר את המספר שלהן.',
            style: context.under.copyWith(color: context.colors.textSecondary),
          ),
        ],
      ],
    );
  }
}
