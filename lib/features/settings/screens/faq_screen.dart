import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../settings_paths.dart';
import '../sheets/faq_sheet.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

/// The questions clients ask most and the answers the assistant gives them.
class FaqScreen extends ConsumerWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'שאלות נפוצות',
      backTo: SettingsPaths.customerBot,
      actions: [
        if (admin)
          AppIconButton(
            icon: AppIcons.plus,
            semanticLabel: 'הוספת שאלה',
            onPressed: () => showFaqSheet(context),
          ),
      ],
      body: SectionView<List<FaqEntry>>(
        value: ref.watch(faqProvider),
        onRetry: ref.read(faqProvider.notifier).retry,
        errorTitle: 'לא הצלחנו לטעון את השאלות',
        skeleton: ListView(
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
              ? 'הוסיפו את השאלות שלקוחות שואלים הכי הרבה, והעוזר ישתמש בתשובות שלכם.'
              : 'כשהבעלים או המנהלים יוסיפו שאלות, הן יופיעו כאן.',
          actionLabel: canEdit ? 'הוספת שאלה' : null,
          onAction: onAdd,
        ),
      );
    }
    final c = context.colors;
    Widget row(int i) => AppListRow(
      title: entries[i].question,
      subtitle: entries[i].answer,
      showDivider: i < entries.length - 1,
      onTap: onOpen == null ? null : () => onOpen!(entries[i]),
      trailing: AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
    );
    // On a computer a long list of questions is cut into pages that fit the window.
    if (AppMotion.isWide(context)) {
      return PagedList(count: entries.length, extent: 61, keyOf: (i) => entries[i].id, itemBuilder: (_, i) => row(i));
    }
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
