import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../settings/widgets/settings_frame.dart' show SectionView, SettingsPageFrame;
import '../data/bot_card_models.dart';
import '../state/bot_cards_state.dart';
import '../widgets/bot_card_tile.dart';

/// "כרטיסי החלטה": what the new bot engine waits for the team to decide: an estimate, a slot to approve, a payment
/// proof, a health form with something to check. Oldest first. A decided card leaves the list, and the customer is told.
class BotCardsScreen extends ConsumerWidget {
  const BotCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SettingsPageFrame(
      title: 'כרטיסי החלטה',
      showBack: false,
      body: SectionView<List<BotCard>>(
        value: ref.watch(botCardsProvider),
        onRetry: () => ref.invalidate(botCardsProvider),
        errorTitle: 'לא הצלחנו לטעון את הכרטיסים',
        skeleton: const _CardsSkeleton(),
        builder: (context, cards) => RefreshIndicator(
          onRefresh: ref.read(botCardsProvider.notifier).refresh,
          child: cards.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: const [
                    SizedBox(height: Space.xxl),
                    AppEmptyState(
                      icon: AppIcons.check,
                      title: 'אין כרטיסים פתוחים',
                      description: 'כשהבוט יצטרך החלטה מהצוות, היא תופיע כאן.',
                    ),
                  ],
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, Space.xxl),
                  itemCount: cards.length,
                  separatorBuilder: (_, _) => const SizedBox(height: Space.md),
                  itemBuilder: (_, i) => BotCardTile(
                    key: ValueKey(cards[i].id),
                    card: cards[i],
                    now: DateTime.now(),
                    notify: (message, tone) => AppToast.show(context, message, tone: tone),
                  ),
                ),
        ),
      ),
    );
  }
}

class _CardsSkeleton extends StatelessWidget {
  const _CardsSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
    physics: const NeverScrollableScrollPhysics(),
    padding: const EdgeInsets.all(Space.lg),
    children: const [
      AppSkeleton(height: 148, radius: Radii.lg),
      SizedBox(height: Space.md),
      AppSkeleton(height: 148, radius: Radii.lg),
    ],
  );
}
