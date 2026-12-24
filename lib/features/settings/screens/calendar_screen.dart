import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show fullDate, initialsOf;
import '../data/settings_models.dart';
import '../state/settings_state.dart';
import '../widgets/calendar_desk.dart';
import '../widgets/settings_frame.dart';

/// Google Calendar: link the signed-in member's calendar so appointments land in it, and (for admins) see who else did.
class CalendarSettingsScreen extends ConsumerStatefulWidget {
  const CalendarSettingsScreen({super.key});

  @override
  ConsumerState<CalendarSettingsScreen> createState() =>
      _CalendarSettingsScreenState();
}

class _CalendarSettingsScreenState extends ConsumerState<CalendarSettingsScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Coming back from Google's page is the cue to ask whether the member approved.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        ref.read(calendarLinkProvider).status == CalendarLinkStatus.waiting) {
      ref.read(calendarLinkProvider.notifier).check();
    }
  }

  Future<void> _disconnect(
    CalendarConnection connection, {
    required bool mine,
  }) async {
    final name = connection.staffName ?? connection.email ?? 'העובד';
    final sure = await showAppDialog(
      context,
      title: mine ? 'ניתוק היומן שלי' : 'ניתוק היומן של $name',
      // On a computer this is where the approval is mentioned; a phone says it under the button.
      body:
          'התורים יפסיקו להופיע ביומן הגוגל ${mine ? 'שלך' : 'שלו'}${mine && AppMotion.isWide(context) ? ', וההרשאה בגוגל תבוטל' : ''}. אפשר לחבר שוב בכל רגע.',
      confirmLabel: 'ניתוק',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    try {
      await ref
          .read(calendarLinkProvider.notifier)
          .disconnect(connection.staffId);
      if (mounted)
        AppToast.show(context, mine ? 'היומן שלך נותק' : 'היומן של $name נותק');
    } on AppError catch (e) {
      if (mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewer = ref.watch(settingsViewerProvider);
    final link = ref.watch(calendarLinkProvider);
    final notifier = ref.read(calendarLinkProvider.notifier);
    return SettingsPageFrame(
      title: 'יומן גוגל',
      fill: true,
      body: SectionView<List<CalendarConnection>>(
        value: ref.watch(calendarConnectionsProvider),
        onRetry: ref.read(calendarConnectionsProvider.notifier).retry,
        skeleton: context.onCard ? const CalendarDeskSkeleton() : const FormSkeleton(fields: 1),
        builder: (context, connections) {
          final mine = connections
              .where((c) => c.staffId == viewer.id)
              .firstOrNull;
          final others = [
            for (final c in connections)
              if (c.staffId != viewer.id) c,
          ];
          final status = mine != null
              ? IntegrationStatus.connected
              : switch (link.status) {
                  CalendarLinkStatus.waiting => IntegrationStatus.waiting,
                  CalendarLinkStatus.failed => IntegrationStatus.failed,
                  CalendarLinkStatus.idle => IntegrationStatus.notConnected,
                };
          final refresh = ref.read(calendarConnectionsProvider.notifier).refresh;
          final onAction = switch (status) {
            IntegrationStatus.notConnected ||
            IntegrationStatus.failed => notifier.connect,
            IntegrationStatus.waiting => notifier.check,
            IntegrationStatus.connected => () => _disconnect(
              mine!,
              mine: true,
            ),
          };
          final onDisconnectOther = viewer.isAdmin
              ? (CalendarConnection c) => _disconnect(c, mine: false)
              : null;
          if (context.onCard) {
            return CalendarDesk(
              status: status,
              email: mine?.email,
              error: link.error,
              others: others,
              onAction: onAction,
              onDisconnectOther: onDisconnectOther,
              onRefresh: refresh,
            );
          }
          return AppRefresh(
            onRefresh: refresh,
            child: CalendarView(
              status: status,
              email: mine?.email,
              error: link.error,
              others: viewer.isAdmin ? others : const [],
              onAction: onAction,
              onDisconnectOther: onDisconnectOther,
            ),
          );
        },
      ),
    );
  }
}

/// The page on a phone, without any loading of its own: the connection, what it does, the team (admins) and the one action.
class CalendarView extends StatelessWidget {
  const CalendarView({
    super.key,
    required this.status,
    this.email,
    this.error,
    this.others = const [],
    this.onAction,
    this.onDisconnectOther,
  });

  final IntegrationStatus status;

  /// The Google account the member's calendar is linked to.
  final String? email;
  final String? error;

  /// Other members' links, for admins.
  final List<CalendarConnection> others;
  final VoidCallback? onAction;
  final ValueChanged<CalendarConnection>? onDisconnectOther;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final connected = status == IntegrationStatus.connected;
    final (String statusLabel, StatusTone tone) = switch (status) {
      IntegrationStatus.notConnected => ('לא מחובר', StatusTone.neutral),
      IntegrationStatus.waiting => ('ממתין לאישור', StatusTone.warning),
      IntegrationStatus.connected => ('מחובר', StatusTone.success),
      IntegrationStatus.failed => ('החיבור נכשל', StatusTone.danger),
    };
    final subtitle = switch (status) {
      IntegrationStatus.notConnected => 'התורים שלך יופיעו ביומן הגוגל שלך',
      IntegrationStatus.waiting => 'ממתין לאישור בחלון של גוגל',
      IntegrationStatus.connected => email ?? 'התורים שלך מסונכרנים',
      IntegrationStatus.failed => 'לא הצלחנו להתחבר',
    };
    // On a phone the badge says how it stands, and only the account itself is worth a line.
    final line = context.onPhone ? (connected ? email : null) : subtitle;
    final (String actionLabel, AppButtonStyle actionStyle, AppGlyph actionIcon) = switch (status) {
      IntegrationStatus.notConnected => ('חיבור יומן גוגל', AppButtonStyle.primary, AppIcons.link),
      IntegrationStatus.waiting => ('בדיקת החיבור', AppButtonStyle.secondary, AppIcons.refresh),
      IntegrationStatus.connected => ('ניתוק היומן', AppButtonStyle.secondary, AppIcons.logout),
      IntegrationStatus.failed => ('ניסיון חוזר', AppButtonStyle.primary, AppIcons.refresh),
    };
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        SettingsGroup(
          margin: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          children: [
            AppListRow(
              title: 'היומן שלי',
              subtitle: line,
              showDivider: false,
              leading: const BrandTile(asset: 'assets/brands/google_calendar.svg', label: 'יומן גוגל'),
              trailing: StatusBadge(label: statusLabel, tone: tone, dot: false),
            ),
          ],
        ),
        if (status == IntegrationStatus.failed && error != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
            child: AppBanner(message: error!, tone: FeedbackTone.danger),
          ),
        if (!context.onPhone)
          SettingsGroup(
            title: connected ? 'מה מסונכרן' : 'מה תקבלו',
            inset: true,
            children: [
              for (final b in calendarBenefits)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Space.md),
                  child: Row(
                    children: [
                      AppGlyphIcon(AppIcons.check, size: 20, color: c.textSuccess),
                      const SizedBox(width: Space.sm),
                      Expanded(child: Text(b, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
                    ],
                  ),
                ),
            ],
          ),
        if (onDisconnectOther != null && !(context.onPhone && others.isEmpty))
          SettingsGroup(
            title: others.isEmpty ? 'יומנים של הצוות' : 'יומנים של הצוות · ${others.length}',
            children: [
              if (others.isEmpty)
                const AppEmptyState(
                  icon: AppIcons.users,
                  title: 'אף איש צוות עוד לא חיבר יומן',
                  description: 'כשחברי צוות יחברו, הם יופיעו כאן ואפשר יהיה לנתק אותם.',
                )
              else
                for (final o in others)
                  AppListRow(
                    title: o.staffName ?? o.email ?? '',
                    subtitle: 'מחובר מאז ${fullDate(o.connectedAt)}',
                    showDivider: false,
                    leading: AppAvatar(initials: initialsOf(o.staffName ?? o.email ?? '')),
                    trailing: AppButton(
                      label: 'ניתוק',
                      style: AppButtonStyle.tertiary,
                      size: AppButtonSize.small,
                      onPressed: () => onDisconnectOther!(o),
                    ),
                  ),
            ],
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              AppButton(label: actionLabel, icon: actionIcon, style: actionStyle, expand: true, onPressed: onAction),
              if (connected && !context.onPhone)
                Text(
                  'ניתוק מפסיק את הסנכרון ומבטל את ההרשאה שנתת לגוגל.',
                  textAlign: TextAlign.center,
                  style: context.under.copyWith(color: c.textSecondary),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
