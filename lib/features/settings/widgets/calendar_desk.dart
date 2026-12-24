import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show fullDate, initialsOf;
import '../data/settings_models.dart';
import 'settings_frame.dart';

/// What the link gives: the same words on a phone.
const calendarBenefits = [
  'תורים חדשים מופיעים ביומן אוטומטית',
  'שינוי או ביטול מתעדכנים בזמן אמת',
];

/// The Google Calendar page on a computer: the member's own link, how it stands and the one thing to do about it are one
/// line at the top; under it what the link gives and, for owners and admins, who in the team linked theirs.
class CalendarDesk extends StatelessWidget {
  const CalendarDesk({
    super.key,
    required this.status,
    this.email,
    this.error,
    this.others = const [],
    this.onAction,
    this.onDisconnectOther,
    this.onRefresh,
  });

  final IntegrationStatus status;

  /// The Google account the member's calendar is linked to.
  final String? email;
  final String? error;
  final List<CalendarConnection> others;
  final VoidCallback? onAction;

  /// Null for a member who sees only their own link.
  final ValueChanged<CalendarConnection>? onDisconnectOther;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (String state, StatusTone tone) = switch (status) {
      IntegrationStatus.notConnected => ('לא מחובר', StatusTone.neutral),
      IntegrationStatus.waiting => ('ממתין לאישור', StatusTone.warning),
      IntegrationStatus.connected => ('מחובר', StatusTone.success),
      IntegrationStatus.failed => ('החיבור נכשל', StatusTone.danger),
    };
    final (String label, AppButtonStyle style, AppGlyph icon) = switch (status) {
      IntegrationStatus.notConnected => ('חיבור יומן גוגל', AppButtonStyle.primary, AppIcons.link),
      IntegrationStatus.waiting => ('בדיקת החיבור', AppButtonStyle.secondary, AppIcons.refresh),
      IntegrationStatus.connected => ('ניתוק היומן', AppButtonStyle.secondary, AppIcons.logout),
      IntegrationStatus.failed => ('ניסיון חוזר', AppButtonStyle.primary, AppIcons.refresh),
    };
    final connected = status == IntegrationStatus.connected;
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    return SettingsForm(
      onRefresh: onRefresh,
      children: [
        SettingsConnectionLine(
          asset: 'assets/brands/google_calendar.svg',
          label: 'יומן גוגל',
          title: 'היומן שלי',
          badge: StatusBadge(label: state, tone: tone, dot: false),
          note: switch (status) {
            IntegrationStatus.notConnected => Text('התורים שלך יופיעו ביומן הגוגל שלך', style: quiet),
            IntegrationStatus.waiting => Text('האישור נעשה בחלון של גוגל', style: quiet),
            IntegrationStatus.connected when email != null => LtrText(email!, style: quiet),
            IntegrationStatus.connected => Text('התורים שלך מסונכרנים', style: quiet),
            IntegrationStatus.failed => Semantics(
              liveRegion: true,
              child: Text(error ?? 'לא הצלחנו להתחבר', style: quiet.copyWith(color: c.textDanger)),
            ),
          },
          action: AppButton(label: label, icon: icon, style: style, onPressed: onAction),
        ),
        FormSection(title: connected ? 'מה מסונכרן' : 'מה תקבלו', children: const [SettingsBenefits(calendarBenefits)]),
        if (onDisconnectOther != null)
          SettingsGroup(
            title: others.isEmpty ? 'יומנים של הצוות' : 'יומנים של הצוות (${others.length})',
            margin: EdgeInsets.zero,
            children: [
              if (others.isEmpty)
                const AppListRow(
                  title: 'אף איש צוות עוד לא חיבר יומן',
                  subtitle: 'כשחברי צוות יחברו, הם יופיעו כאן ואפשר יהיה לנתק אותם.',
                  subtitleMaxLines: 2,
                  showDivider: false,
                  leading: _NobodyTile(),
                )
              else
                for (final o in others)
                  SettingsLine(
                    leading: AppAvatar(initials: initialsOf(o.staffName ?? o.email ?? '')),
                    title: o.staffName ?? o.email ?? '',
                    note: 'מחובר מאז ${fullDate(o.connectedAt)}',
                    control: SettingsLineAction('ניתוק', onPressed: () => onDisconnectOther!(o)),
                  ),
            ],
          ),
      ],
    );
  }
}

class _NobodyTile extends StatelessWidget {
  const _NobodyTile();

  @override
  Widget build(BuildContext context) => Container(
    width: 36,
    height: 36,
    decoration: BoxDecoration(color: context.colors.bgAccentSubtle, borderRadius: Radii.circular(Radii.md)),
    child: AppGlyphIcon(AppIcons.users, size: 20, color: context.colors.textBrand),
  );
}

/// The page while it loads.
class CalendarDeskSkeleton extends StatelessWidget {
  const CalendarDeskSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const SettingsForm(
    children: [
      SettingsLineSkeleton(
        titleWidth: 150,
        note: 210,
        mark: AppSkeleton(width: 48, height: 48, radius: Radii.inner),
        end: AppSkeleton(width: 140, height: 44, radius: Radii.full),
      ),
      Padding(
        padding: EdgeInsets.only(top: Space.sm),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.lg,
          children: [AppSkeleton(width: 110, height: 18), AppSkeleton(width: 290, height: 14), AppSkeleton(width: 260, height: 14)],
        ),
      ),
    ],
  );
}
