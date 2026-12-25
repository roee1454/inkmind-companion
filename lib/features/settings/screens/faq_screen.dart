import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../settings_paths.dart';
import '../sheets/faq_sheet.dart';
import '../state/settings_state.dart';
import '../widgets/bot_desk.dart';
import '../widgets/settings_frame.dart';

/// The questions clients ask most and the answers the assistant gives them.
class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final desk = context.onCard;
    final value = ref.watch(faqProvider);
    // With no questions the page's middle says what they are and holds the one button.
    final bare = value.hasValue ? value.requireValue.isEmpty : value.hasError;
    return SettingsPageFrame(
      title: 'שאלות נפוצות',
      subtitle: bare ? null : 'תשובות קבועות, נשלחות ללקוח כמו שנכתבו.${admin ? '' : ' רק בעלים ומנהלים יכולים לשנות שאלות.'}',
      fill: true,
      backTo: SettingsPaths.customerBot,
      actions: [
        // In a narrow window the words would cut the page's own name.
        if (desk && MediaQuery.sizeOf(context).width >= Breakpoints.wide) ...[
          if (admin && !bare) AppButton(label: 'הוספת שאלה', icon: AppIcons.plus, size: AppButtonSize.small, onPressed: () => showFaqSheet(context)),
        ] else if (admin && !(desk && bare))
          AppIconButton(
            icon: AppIcons.plus,
            semanticLabel: 'הוספת שאלה',
            onPressed: () => showFaqSheet(context),
          ),
      ],
      body: SectionView<List<FaqEntry>>(
        value: value,
        onRetry: ref.read(faqProvider.notifier).retry,
        errorTitle: 'לא הצלחנו לטעון את השאלות',
        skeleton: desk
            ? SettingsForm(
                children: [
                  SettingsGroup(margin: EdgeInsets.zero, children: [for (var i = 0; i < 6; i++) BotTextLineSkeleton(at: i, minHeight: 62)]),
                ],
              )
            : ListView(
                physics: const NeverScrollableScrollPhysics(),
                children: [for (var i = 0; i < 6; i++) const ListRowSkeleton()],
              ),
        builder: (context, entries) => FaqList(
          entries: entries,
          canEdit: admin,
          onRefresh: ref.read(faqProvider.notifier).refresh,
          onOpen: (e) => showFaqSheet(context, entry: e, canEdit: admin),
          onAdd: () => showFaqSheet(context),
        ),
      ),
    );
  }
}

/// The list without any loading of its own.
class FaqList extends StatelessWidget {
  const FaqList({
    super.key,
    required this.entries,
    required this.canEdit,
    this.onOpen,
    this.onAdd,
    this.onRefresh,
  });

  final List<FaqEntry> entries;
  final bool canEdit;
  final ValueChanged<FaqEntry>? onOpen;
  final VoidCallback? onAdd;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return Center(
        child: AppEmptyState(
          icon: AppIcons.helpCircle,
          title: 'אין עדיין שאלות נפוצות',
          description: canEdit
              ? 'הוסיפו את השאלות שלקוחות שואלים הכי הרבה, והבוט ישתמש בתשובות שלכם.'
              : 'כשהבעלים או המנהלים יוסיפו שאלות, הן יופיעו כאן.',
          actionLabel: canEdit ? 'הוספת שאלה' : null,
          onAction: onAdd,
        ),
      );
    }
    final c = context.colors;
    // On a computer the answer is read on its line, and a long list is cut into pages that fit the window.
    if (context.onCard) {
      return PagedList(
        count: entries.length,
        extent: 63,
        keyOf: (i) => entries[i].id,
        itemBuilder: (_, i) => SettingsColumn(
          child: DecoratedBox(
            decoration: BoxDecoration(border: i == entries.length - 1 ? null : Border(bottom: BorderSide(color: c.borderHair))),
            child: BotTextLine(
              title: entries[i].question,
              text: entries[i].answer.replaceAll(RegExp(r'\s*\n\s*'), ' '),
              lines: 2,
              minHeight: 62,
              end: entries[i].pin == null ? null : const SettingsLineValue('עם סיכת מיקום'),
              onTap: onOpen == null ? null : () => onOpen!(entries[i]),
            ),
          ),
        ),
      );
    }
    Widget row(int i) => AppListRow(
      title: entries[i].question,
      subtitle: entries[i].pin == null ? entries[i].answer : 'עם סיכת מיקום · ${entries[i].answer}',
      showDivider: i < entries.length - 1,
      onTap: onOpen == null ? null : () => onOpen!(entries[i]),
      trailing: AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
    );
    final list = ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      itemCount: entries.length,
      itemBuilder: (_, i) => row(i),
    );
    return onRefresh == null
        ? list
        : AppRefresh(onRefresh: onRefresh!, child: list);
  }
}
