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

/// The whole line as a table, for a computer: place, who, with whom, what they wait for, the offer they hold, since when.
/// A click opens the customer; a right click also copies the phone.
class WaitlistTable extends StatelessWidget {
  const WaitlistTable({super.key, required this.entries});

  final List<WaitlistEntry> entries;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Text text(String s, {Color? color, TextStyle? style}) =>
        Text(s, maxLines: 2, overflow: TextOverflow.ellipsis, style: (style ?? AppText.bodySmall).copyWith(color: color ?? c.textPrimary));
    return AppTable(
      columns: const [
        AppTableColumn('מקום', flex: 1),
        AppTableColumn('לקוח', flex: 4),
        AppTableColumn('מקעקע/ת', flex: 3),
        AppTableColumn('מחכה ל', flex: 6),
        AppTableColumn('הצעה', flex: 4),
        AppTableColumn('נכנס/ה', flex: 2),
      ],
      rows: [
        for (final e in entries)
          AppTableRow(
            semanticLabel: e.customerName ?? 'לקוח ללא שם',
            onTap: () => context.push('${Paths.customers}/${e.customerId}'),
            menu: [
              AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () => context.push('${Paths.customers}/${e.customerId}')),
              if (e.customerPhone != null)
                AppMenuEntry(label: 'העתקת הטלפון', icon: AppIcons.copy, onSelected: () => copyText(context, e.customerPhone!, done: 'הטלפון הועתק')),
            ],
            cells: [
              Text('${e.place}', style: AppText.labelLarge.copyWith(color: c.textBrand)),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  text(e.customerName ?? 'לקוח ללא שם', style: AppText.labelMedium),
                  if (e.customerPhone != null)
                    Text(e.customerPhone!, textDirection: TextDirection.ltr, style: AppText.caption.copyWith(color: c.textSecondary)),
                ],
              ),
              text(e.artistName ?? 'כל אמן', color: e.artistName == null ? c.textTertiary : null),
              // The wanted time and the booked one on their own lines, so neither is cut in the middle.
              e.wantedStart != null && e.currentAppointmentStart != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        text('מעדיף/ה ${botSlotLabel(e.wantedStart!)}'),
                        text('יש תור ב־${botSlotLabel(e.currentAppointmentStart!)}', color: c.textSecondary, style: AppText.caption),
                      ],
                    )
                  : text(waitlistWants(e)),
              e.offered && e.offeredStart != null
                  ? text(botSlotLabel(e.offeredStart!), color: c.textWarning, style: AppText.labelSmall)
                  : text('עוד לא', color: c.textTertiary),
              text(waitlistJoined(e.joinedAt), color: c.textSecondary),
            ],
          ),
      ],
    );
  }
}
