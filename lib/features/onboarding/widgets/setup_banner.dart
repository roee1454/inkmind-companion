import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../settings/settings_paths.dart';
import '../../settings/widgets/settings_frame.dart';
import '../../settings/widgets/settings_workspace.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/setup_checklist_repository.dart';
import '../state/setup_checklist_state.dart';

/// The studio's setup reminder. The app has no home page, so a settings icon sits in the header of the main pages
/// (a dot says something is left) and opens the checklist in a sheet. It disappears once everything is done, skipped or
/// the owner hides it for good. Only owners and admins see it.
class SetupChip extends ConsumerWidget {
  const SetupChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(setupViewProvider);
    if (view == null || !view.visible) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: Space.sm),
      child: AppIconButton(icon: AppIcons.settings, badge: true, onPressed: () => showSetupSheet(context), semanticLabel: 'השלמת הגדרות הסטודיו'),
    );
  }
}

Future<void> showSetupSheet(BuildContext context) => showAdaptiveSheet<void>(
  context: context,
  useRootNavigator: true,
  isScrollControlled: true,
  useSafeArea: true,
  constraints: sheetConstraints(context),
  backgroundColor: context.colors.bgCanvas,
  builder: (_) => const _SetupSheet(),
);

class _SetupSheet extends ConsumerWidget {
  const _SetupSheet();

  /// The same mark, name and line as the item's row in the settings list, so the two read as one.
  static const _info = <SetupItemId, (Object, String, String, String, String)>{
    SetupItemId.whatsapp: (
      SettingsBrandMark('assets/brands/whatsapp.svg', 'וואטסאפ'),
      'וואטסאפ',
      'הקו שהלקוחות כותבים אליו',
      'מחובר',
      SettingsPaths.whatsapp,
    ),
    SetupItemId.depositMethod: (AppIcons.wallet, 'הוראות תשלום', 'איך הלקוחות משלמים ומה גובה המקדמה', 'הוגדר', SettingsPaths.botDeposit),
    SetupItemId.googleCalendar: (
      SettingsBrandMark('assets/brands/google_calendar.svg', 'יומן גוגל'),
      'יומן גוגל',
      'סנכרון התורים ליומן שלך',
      'מחובר',
      SettingsPaths.calendar,
    ),
    SetupItemId.team: (AppIcons.users, 'צוות', 'הזמנת אמנים ועובדים', 'הוזמן', Paths.team),
    SetupItemId.closures: (AppIcons.closures, 'סגירות', 'חגים וימים שהסטודיו סגור', 'הוגדר', Paths.closures),
    SetupItemId.faq: (AppIcons.helpCircle, 'שאלות נפוצות', 'תשובות שהבוט נותן ללקוחות', 'הוגדר', SettingsPaths.botFaq),
  };

  Widget _row(BuildContext context, WidgetRef ref, SetupItemId id, bool done, {required bool skippable}) {
    final (mark, title, subtitle, doneLabel, path) = _info[id]!;
    const open = StatusBadge(label: 'להשלמה', tone: StatusTone.warning, dot: false);
    return SettingsNavRow(
      icon: mark is IconData ? mark : null,
      leading: mark is Widget ? mark : null,
      title: title,
      subtitle: subtitle,
      status: done
          ? SettingsStateText(doneLabel)
          : skippable
          ? Row(
              mainAxisSize: MainAxisSize.min,
              spacing: Space.xs,
              children: [
                open,
                AppButton(
                  label: 'דילוג',
                  style: AppButtonStyle.tertiary,
                  size: AppButtonSize.small,
                  onPressed: () => ref.read(setupChecklistProvider.notifier).skip(id),
                ),
              ],
            )
          : open,
      onTap: () {
        Navigator.of(context).pop();
        path.startsWith(SettingsPaths.home) ? openSettingsPage(context, path) : context.push(path);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(setupViewProvider);
    // Everything done or skipped while the sheet is open: nothing is left to show.
    if (view == null || !view.visible) return const SizedBox(height: Space.xl);
    final c = context.colors;
    final doneCount = view.done.values.where((d) => d).length;
    final essentials = [for (final id in essentialItems) if (view.done.containsKey(id)) _row(context, ref, id, view.done[id]!, skippable: false)];
    final recommended = [for (final id in recommendedItems) if (view.done.containsKey(id)) _row(context, ref, id, view.done[id]!, skippable: true)];
    return SingleChildScrollView(
      padding: const EdgeInsets.only(top: Space.lg, bottom: Space.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('השלמת ההגדרות', style: AppText.titleMedium.copyWith(color: c.textPrimary)),
                      Text('$doneCount מתוך ${view.done.length} הושלמו', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                AppIconButton(icon: AppIcons.close, onPressed: () => Navigator.of(context).pop(), semanticLabel: 'סגירה'),
              ],
            ),
          ),
          if (essentials.isNotEmpty) SettingsGroup(title: 'חיוניים', margin: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), children: essentials),
          if (recommended.isNotEmpty) SettingsGroup(title: 'מומלצים', children: recommended),
          // Only once the essentials are done may the studio hide the sheet for good.
          if (view.essentialsDone)
            Padding(
              padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
              child: AppButton(
                label: 'אל תציגו שוב',
                style: AppButtonStyle.tertiary,
                expand: true,
                onPressed: () {
                  ref.read(setupChecklistProvider.notifier).hideCard();
                  Navigator.of(context).pop();
                },
              ),
            ),
        ],
      ),
    );
  }
}
