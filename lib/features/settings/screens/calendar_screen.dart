import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show fullDate, initialsOf;
import '../data/settings_models.dart';
import '../state/settings_state.dart';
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
      body:
          'התורים יפסיקו להופיע ביומן הגוגל ${mine ? 'שלך' : 'שלו'}. אפשר לחבר שוב בכל רגע.',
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
      body: SectionView<List<CalendarConnection>>(
        value: ref.watch(calendarConnectionsProvider),
        onRetry: ref.read(calendarConnectionsProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 1),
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
          return RefreshIndicator(
            onRefresh: ref.read(calendarConnectionsProvider.notifier).refresh,
            child: CalendarView(
              status: status,
              email: mine?.email,
              error: link.error,
              others: viewer.isAdmin ? others : const [],
              onAction: switch (status) {
                IntegrationStatus.notConnected ||
                IntegrationStatus.failed => notifier.connect,
                IntegrationStatus.waiting => notifier.check,
                IntegrationStatus.connected => () => _disconnect(
                  mine!,
                  mine: true,
                ),
              },
              onDisconnectOther: viewer.isAdmin
                  ? (c) => _disconnect(c, mine: false)
                  : null,
            ),
          );
        },
      ),
    );
  }
}

/// The page without any loading of its own.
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
    final description = switch (status) {
      IntegrationStatus.notConnected => 'התורים שלך יופיעו ביומן הגוגל שלך.',
      IntegrationStatus.waiting => 'ממתין לאישור בחלון של גוגל.',
      IntegrationStatus.connected =>
        email == null ? 'התורים שלך מסונכרנים ליומן גוגל.' : null,
      IntegrationStatus.failed => 'לא הצלחנו להתחבר.',
    };
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: IntegrationCard(
            brandAsset: 'assets/brands/google_calendar.svg',
            title: 'יומן גוגל',
            description: description,
            detail: status == IntegrationStatus.connected && email != null
                ? LtrText(
                    email!,
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  )
                : null,
            status: status,
            benefits: const [
              'תורים חדשים מופיעים ביומן אוטומטית',
              'שינוי או ביטול מתעדכנים בזמן אמת',
            ],
            errorMessage: error,
            onAction: onAction,
          ),
        ),
        if (status == IntegrationStatus.connected)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Space.lg + Space.xs,
              Space.sm,
              Space.lg,
              0,
            ),
            child: Text(
              'ניתוק מפסיק את הסנכרון ומבטל את ההרשאה שנתת לגוגל.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ),
        if (onDisconnectOther != null)
          if (others.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.xl,
                Space.lg,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.xs,
                children: [
                  const SectionHeader(title: 'יומנים של הצוות'),
                  Text(
                    'אף איש צוות אחר עוד לא חיבר יומן.',
                    style: AppText.bodyMedium.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            )
          else
            SettingsGroup(
              title: 'יומנים של הצוות · ${others.length}',
              children: [
                for (final o in others)
                  AppListRow(
                    title: o.staffName ?? o.email ?? '',
                    subtitle: 'מחובר מאז ${fullDate(o.connectedAt)}',
                    showDivider: false,
                    leading: AppAvatar(
                      initials: initialsOf(o.staffName ?? o.email ?? ''),
                    ),
                    trailing: AppButton(
                      label: 'ניתוק',
                      style: AppButtonStyle.tertiary,
                      size: AppButtonSize.small,
                      onPressed: () => onDisconnectOther!(o),
                    ),
                  ),
              ],
            ),
      ],
    );
  }
}
