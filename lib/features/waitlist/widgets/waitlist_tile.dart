import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../bot_cards/logic/bot_card_format.dart' show botSlotLabel;
import '../../settings/widgets/settings_frame.dart' show SettingsCard;
import '../data/waitlist_models.dart';
import '../logic/waitlist_format.dart';

/// One person in line: their place, who they are, what they wait for, and the offer they hold.
class WaitlistTile extends StatelessWidget {
  const WaitlistTile({super.key, required this.entry});

  final WaitlistEntry entry;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SettingsCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.md,
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgAccentSubtle,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${entry.place}',
              style: AppText.labelLarge.copyWith(color: c.textBrand),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.sm,
              children: [
                Pressable(
                  onTap: () =>
                      context.push('${Paths.customers}/${entry.customerId}'),
                  semanticLabel: 'פתיחת הלקוח',
                  builder: (_, _) => Text(
                    entry.customerName ?? 'לקוח ללא שם',
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (entry.artistName != null)
                  Text(
                    'עם ${entry.artistName}',
                    style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                  ),
                Text(
                  waitlistWants(entry),
                  style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                ),
                if (entry.offered && entry.offeredStart != null)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Space.sm,
                        vertical: Space.xs,
                      ),
                      decoration: BoxDecoration(
                        color: c.bgWarningSubtle,
                        borderRadius: BorderRadius.circular(Radii.sm),
                      ),
                      child: Text(
                        'הוצע מקום: ${botSlotLabel(entry.offeredStart!)}',
                        style: AppText.labelSmall.copyWith(
                          color: c.textPrimary,
                        ),
                      ),
                    ),
                  ),
                Text(
                  'נכנס/ה ב־${waitlistJoined(entry.joinedAt)}',
                  style: AppText.bodySmall.copyWith(color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
