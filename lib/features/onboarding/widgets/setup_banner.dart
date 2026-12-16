import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../settings/settings_paths.dart';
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

Future<void> showSetupSheet(BuildContext context) => showModalBottomSheet<void>(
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

  static const _info = {
    SetupItemId.whatsapp: (AppIcons.phone, 'חיבור וואטסאפ', 'הלקוחות כותבים לך ישירות', SettingsPaths.whatsapp),
    SetupItemId.depositMethod: (AppIcons.wallet, 'מקדמה ואופן תשלום', 'איך הלקוחות משלמים ומה גובה המקדמה', SettingsPaths.botDeposit),
    SetupItemId.googleCalendar: (AppIcons.calendar, 'יומן גוגל', 'תורים מסונכרנים ליומן שלך', SettingsPaths.calendar),
    SetupItemId.team: (AppIcons.users, 'צוות', 'הזמנת אמנים ועובדים', Paths.team),
    SetupItemId.closures: (AppIcons.closures, 'סגירות', 'חגים וימים שהסטודיו סגור', Paths.closures),
    SetupItemId.faq: (AppIcons.helpCircle, 'שאלות נפוצות', 'תשובות שהבוט נותן ללקוחות', SettingsPaths.botFaq),
  };

  ChecklistEntry _entry(BuildContext context, WidgetRef ref, SetupItemId id, bool done, {required bool skippable}) {
    final (icon, title, description, path) = _info[id]!;
    return ChecklistEntry(
      icon: icon,
      title: title,
      description: description,
      done: done,
      onTap: () {
        Navigator.of(context).pop();
        context.push(path);
      },
      onSkip: skippable ? () => ref.read(setupChecklistProvider.notifier).skip(id) : null,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(setupViewProvider);
    // Everything done or skipped while the sheet is open: nothing is left to show.
    if (view == null || !view.visible) return const SizedBox(height: Space.xl);
    final sections = <ChecklistSection>[
      ChecklistSection('חיוניים', [for (final id in essentialItems) if (view.done.containsKey(id)) _entry(context, ref, id, view.done[id]!, skippable: false)]),
      ChecklistSection('מומלצים', [for (final id in recommendedItems) if (view.done.containsKey(id)) _entry(context, ref, id, view.done[id]!, skippable: true)]),
    ].where((s) => s.entries.isNotEmpty).toList();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(Space.lg),
      child: SetupChecklist(
        title: 'השלמת ההגדרות',
        expanded: true,
        // The chevron closes the sheet.
        onToggle: () => Navigator.of(context).pop(),
        sections: sections,
        // Only once the essentials are done may the studio hide the card for good.
        onDismiss: view.essentialsDone
            ? () {
                ref.read(setupChecklistProvider.notifier).hideCard();
                Navigator.of(context).pop();
              }
            : null,
      ),
    );
  }
}
