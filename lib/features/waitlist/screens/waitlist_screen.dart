import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart'
    show SectionView, SettingsPageFrame;
import '../data/waitlist_models.dart';
import '../state/waitlist_state.dart';
import '../widgets/waitlist_tile.dart';

/// "רשימת המתנה": who waits for a place, in line order, and who was already offered one. Read only.
class WaitlistScreen extends ConsumerWidget {
  const WaitlistScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // On a computer the line is a table: one row per person, the same fields in columns.
    final wide = AppMotion.isWide(context);
    return SettingsPageFrame(
      title: 'רשימת המתנה',
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      maxWidth: wide ? double.infinity : 720,
      body: SectionView<List<WaitlistEntry>>(
        value: ref.watch(waitlistProvider),
        onRetry: () => ref.invalidate(waitlistProvider),
        errorTitle: 'לא הצלחנו לטעון את רשימת ההמתנה',
        skeleton: const _Skeleton(),
        builder: (context, entries) => RefreshIndicator(
          onRefresh: ref.read(waitlistProvider.notifier).refresh,
          child: entries.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: Space.xxl),
                    AppEmptyState(
                      icon: AppIcons.clock,
                      title: 'אין אף אחד ברשימת ההמתנה',
                      description:
                          'כשלקוח יבקש להיכנס לרשימה, הוא יופיע כאן לפי הסדר.',
                    ),
                  ],
                )
              : wide
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(Space.xl, Space.lg, Space.xl, Space.xxl),
                  children: [WaitlistTable(entries: entries)],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(
                    Space.lg,
                    Space.lg,
                    Space.lg,
                    Space.xxl,
                  ),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                  itemBuilder: (_, i) => WaitlistTile(
                    key: ValueKey(entries[i].id),
                    entry: entries[i],
                  ),
                ),
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(Space.lg),
    children: const [
      AppSkeleton(height: 112, radius: Radii.lg),
      SizedBox(height: Space.md),
      AppSkeleton(height: 112, radius: Radii.lg),
    ],
  );
}
