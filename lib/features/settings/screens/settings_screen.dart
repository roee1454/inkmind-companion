import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/route_guard.dart' show Paths;

import 'package:material_ui/material_ui.dart';

import '../../../app/theme_mode.dart';
import '../../../core/auth/session_controller.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../../onboarding/data/setup_repository.dart' show SetupStepId, StudioSetup;
import '../../onboarding/state/setup_state.dart';
import '../../onboarding/widgets/setup_card.dart';
import '../../team/logic/team_format.dart' show initialsOf, roleLabel;
import '../../team/state/team_state.dart' show myAvatarUrlProvider;
import '../logic/customer_bot_format.dart' show botLevelLabel;
import '../logic/display_words.dart' show displaySummary;
import '../settings_paths.dart';
import '../widgets/settings_workspace.dart';
import '../state/settings_state.dart';
import '../state/whatsapp_check.dart';
import '../widgets/notification_permission_card.dart'
    show notificationStatusBadge;
import '../widgets/settings_frame.dart';
import '../widgets/settings_list_group.dart';
import 'dev_tools_group.dart';

/// The settings list: who is signed in, the studio setup card (for whoever sets the studio up), then every part of the
/// setup with the state it is in. Each row opens its own page. A row whose setup step is still open carries the stage it
/// belongs to; with "only what is missing" on, the groups give way to the open steps, stage by stage.
///
/// On a computer the list is a card beside the open page ([_ListCard]): the setup is one row with a page of its own, and who
/// is signed in stands at the foot.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key, this.embedded = false});

  /// The list beside an open settings page on a computer ([SettingsWorkspace]).
  final bool embedded;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(settingsViewerProvider);
    final whatsapp = ref.watch(whatsappProvider);
    final calendar = ref.watch(calendarConnectionsProvider);
    final policy = ref.watch(policyProvider);
    final projectPolicy = ref.watch(projectPolicyProvider);
    final customerBot = ref.watch(customerBotProvider);
    final notificationBadge = notificationStatusBadge(
      ref.watch(notificationPermissionProvider).value,
    );
    if (!embedded && AppMotion.isWide(context)) return const SettingsWorkspaceEmpty();

    final failed = [
      (whatsapp, ref.read(whatsappProvider.notifier).retry),
      (calendar, ref.read(calendarConnectionsProvider.notifier).retry),
      (policy, ref.read(policyProvider.notifier).retry),
      (projectPolicy, ref.read(projectPolicyProvider.notifier).retry),
      (customerBot, ref.read(customerBotProvider.notifier).retry),
    ].where((e) => e.$1.hasError && !e.$1.hasValue).toList();

    final setup = viewer.isAdmin ? ref.watch(visibleSetupProvider) : null;
    final missingOnly = setup != null && ref.watch(missingOnlyProvider);
    // A row whose setup step is open shows its stage; otherwise its usual state.
    Widget? stageOr(List<SetupStepId> ids, Widget? usual) => setupStageBadge(setup, ids) ?? usual;

    final groups = <(String, List<_Item>)>[
      (
        'חיבורים',
        [
          _Item(
            path: SettingsPaths.whatsapp,
            mark: const SettingsBrandMark('assets/brands/whatsapp.svg', 'וואטסאפ'),
            title: 'וואטסאפ',
            subtitle: 'הקו שהלקוחות כותבים אליו',
            status: stageOr(
              const [SetupStepId.whatsapp],
              embedded && ref.watch(whatsappCheckProvider).lineDown
                  ? const StatusBadge(label: 'החיבור נכשל', tone: StatusTone.danger, dot: false)
                  : _state(whatsapp, done: (w) => w.status.configured, doneLabel: 'מחובר', openLabel: 'לא מחובר'),
            ),
          ),
          _Item(
            path: SettingsPaths.calendar,
            mark: const SettingsBrandMark('assets/brands/google_calendar.svg', 'יומן גוגל'),
            title: 'יומן גוגל',
            subtitle: 'סנכרון התורים ליומן שלך',
            status: stageOr(
              const [SetupStepId.googleCalendar],
              _state(calendar, done: (l) => l.any((c) => c.staffId == viewer.id), doneLabel: 'מחובר', openLabel: 'לא מחובר'),
            ),
          ),
          if (viewer.isAdmin)
            const _Item(
              path: SettingsPaths.ai,
              icon: AppIcons.sparkle,
              title: 'עוזרי AI',
              subtitle: 'Claude, ChatGPT ו-Gemini עם גישה לנתוני הסטודיו',
              short: 'Claude, ChatGPT ו־Gemini',
            ),
        ],
      ),
      (
        'לקוחות',
        [
          _Item(
            path: SettingsPaths.customerBot,
            icon: AppIcons.bot,
            title: 'בוט לקוחות',
            subtitle: 'רמה, שעות, הדרך של לקוח וההודעות',
            short: 'רמה, שעות, שלבים והודעות',
            status: stageOr(
              const [SetupStepId.payment, SetupStepId.faq, SetupStepId.healthForm, SetupStepId.policies, SetupStepId.reviewLink],
              customerBot.value == null ? null : SettingsStateText(botLevelLabel(customerBot.value!.level)),
            ),
          ),
          const _Item(
            path: SettingsPaths.tracking,
            icon: AppIcons.users,
            title: 'מעקב לקוחות',
            subtitle: 'מתי פנייה או ייעוץ נחשבים אבודים, ומתי לקוח רדום',
            short: 'מתי פנייה אבודה ומתי לקוח רדום',
          ),
          if (viewer.isAdmin)
            _Item(
              path: SettingsPaths.pastChats,
              icon: AppIcons.archive,
              title: 'היסטוריית שיחות',
              subtitle: 'הבאת השיחות מוואטסאפ מלפני INKMIND',
              short: 'השיחות מלפני INKMIND',
              status: stageOr(const [SetupStepId.pastChats], null),
            ),
        ],
      ),
      (
        'מערכת',
        [
          if (viewer.isAdmin)
            const _Item(
              path: SettingsPaths.costs,
              icon: AppIcons.receipt,
              title: 'עלויות חודשיות',
              subtitle: 'כמה המערכת עולה החודש, מול התקציב',
            ),
          _Item(
            path: SettingsPaths.permissions,
            icon: AppIcons.bell,
            title: 'הרשאות',
            subtitle: 'התראות, מיקרופון ואימות ביומטרי במכשיר הזה',
            short: 'התראות, מיקרופון וביומטרי',
            status: stageOr(
              const [SetupStepId.notifications],
              notificationBadge == null
                  ? null
                  : notificationBadge.tone == StatusTone.success
                  ? SettingsStateText(notificationBadge.label)
                  : StatusBadge(label: notificationBadge.label, tone: notificationBadge.tone, dot: false),
            ),
          ),
          _Item(
            path: SettingsPaths.display,
            icon: AppIcons.eye,
            title: 'תצוגה',
            subtitle: 'מראה, תנועה ומצב לילה',
            status: SettingsStateText(displaySummary(DisplayScope.of(context))),
          ),
        ],
      ),
    ];
    void retry() {
      for (final f in failed) {
        f.$2();
      }
    }

    if (embedded) return _ListCard(groups: groups, setup: setup, email: viewer.email, onRetry: failed.isEmpty ? null : retry);
    return SettingsPageFrame(
      title: 'הגדרות',
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      actions: const [_ThemeQuickToggle()],
      body: AppRefresh(
        onRefresh: () async {
          await Future.wait([
            ref.read(whatsappProvider.notifier).refresh(),
            ref.read(calendarConnectionsProvider.notifier).refresh(),
            ref.read(policyProvider.notifier).refresh(),
            ref.read(projectPolicyProvider.notifier).refresh(),
            ref.read(customerBotProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            _Account(viewer: viewer, avatarUrl: ref.watch(myAvatarUrlProvider).value),
            if (failed.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  Space.lg,
                  Space.md,
                  Space.lg,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.sm,
                  children: [
                    const AppBanner(
                      message: 'לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.',
                      tone: FeedbackTone.danger,
                    ),
                    AppButton(
                      label: 'ניסיון חוזר',
                      style: AppButtonStyle.secondary,
                      size: AppButtonSize.small,
                      icon: AppIcons.refresh,
                      expand: true,
                      onPressed: retry,
                    ),
                  ],
                ),
              ),
            if (setup != null) const SetupCard(),
            if (missingOnly)
              const SetupStageList()
            else
              for (final (title, items) in groups)
                SettingsGroup(title: title, children: [for (final item in items) item.row(context)]),
            const DevToolsGroup(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Space.lg,
                Space.xl,
                Space.lg,
                0,
              ),
              child: AppButton(
                label: 'התנתקות',
                style: AppButtonStyle.secondary,
                icon: AppIcons.logout,
                expand: true,
                onPressed: ref.read(sessionProvider.notifier).logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The state of a setup item: nothing until it comes or when it failed (the banner above says so), plain text when it
  /// is in order and a badge when it is not.
  static Widget? _state<T>(
    AsyncValue<T> value, {
    required bool Function(T) done,
    required String doneLabel,
    String openLabel = 'להשלמה',
  }) {
    if (!value.hasValue) return null;
    return done(value.requireValue)
        ? SettingsStateText(doneLabel)
        : StatusBadge(label: openLabel, tone: StatusTone.warning, dot: false);
  }
}

/// One row of the list, before it is drawn: a phone and a computer show the same rows.
class _Item {
  const _Item({required this.path, required this.title, required this.subtitle, this.short, this.icon, this.mark, this.status});

  /// The page it opens.
  final String path;
  final String title;
  final String subtitle;

  /// [subtitle] in fewer words, for the narrow list of a computer.
  final String? short;
  final AppGlyph? icon;

  /// A brand's mark instead of [icon].
  final Widget? mark;

  /// How that part of the settings stands.
  final Widget? status;

  /// [openPath] is the page open beside the list, on a computer.
  SettingsNavRow row(BuildContext context, {String? openPath, bool dense = false}) => SettingsNavRow(
    icon: icon,
    leading: mark,
    title: title,
    subtitle: openPath == null ? subtitle : short ?? subtitle,
    status: status,
    dense: dense,
    selected: openPath?.startsWith(path) ?? false,
    onTap: () => openSettingsPage(context, path),
  );
}

/// The list on a computer, in the card beside the open page. Whole on one screen: the rows are lower in a low window, the
/// setup is one row that opens its page, and signing out stands at the foot with the account it signs out of.
class _ListCard extends ConsumerWidget {
  const _ListCard({required this.groups, required this.setup, required this.email, required this.onRetry});

  final List<(String, List<_Item>)> groups;
  final StudioSetup? setup;
  final String? email;

  /// Loads again what failed; null when nothing did.
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final path = GoRouterState.of(context).uri.path;
    final dense = MediaQuery.sizeOf(context).height < 850;
    final setup = this.setup;
    final stage = setup?.stage;
    return Column(
      children: [
        AppTopBar(tabs: const [AppTabData('הגדרות')], index: 0, onChanged: (_) {}, actions: const [_ThemeQuickToggle()]),
        Expanded(
          child: UnderTopBar(
            child: ListView(
              padding: const EdgeInsets.only(bottom: Space.md),
              children: [
                if (setup != null && stage != null)
                  SettingsListGroup(
                    rows: [
                      SettingsNavRow(
                        icon: AppIcons.checkCircle,
                        title: 'הכנת הסטודיו',
                        subtitle: setupLeft(setup, stage),
                        status: SettingsStateText('${setup.doneCount} מתוך ${setup.steps.length}'),
                        dense: dense,
                        selected: path == SettingsPaths.setup,
                        onTap: () => openSettingsPage(context, SettingsPaths.setup),
                      ),
                    ],
                  ),
                if (onRetry != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Space.md, Space.xs, Space.md, Space.xs),
                    child: AppBanner(message: 'לא הצלחנו לטעון חלק מההגדרות', tone: FeedbackTone.danger, actionLabel: 'ניסיון חוזר', onAction: onRetry),
                  ),
                for (final (title, items) in groups)
                  SettingsListGroup(title: title, rows: [for (final item in items) item.row(context, openPath: path, dense: dense)]),
                const DevToolsGroup(),
              ],
            ),
          ),
        ),
        Container(
          padding: const EdgeInsetsDirectional.fromSTEB(DeskSizes.edge, Space.md, Space.md, Space.md),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.borderHair))),
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: LtrText(email ?? '', style: context.under.copyWith(color: c.textSecondary)),
                ),
              ),
              const SizedBox(width: Space.sm),
              AppButton(
                label: 'התנתקות',
                style: AppButtonStyle.tertiary,
                size: AppButtonSize.small,
                icon: AppIcons.logout,
                onPressed: ref.read(sessionProvider.notifier).logout,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Who is signed in: the person, not a card. Name, then what they are in the studio, then the address.
class _Account extends StatelessWidget {
  const _Account({required this.viewer, required this.avatarUrl});

  final SettingsViewer viewer;
  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final role = viewer.role;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
      child: Row(
        children: [
          AppAvatar(
            size: AvatarSize.large,
            initials: viewer.name == null ? null : initialsOf(viewer.name!),
            image: avatarUrl == null ? null : NetworkImage(avatarUrl!),
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  viewer.name ?? '',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.titleSmall.copyWith(color: c.textPrimary),
                ),
                if (role != null)
                  Text(
                    roleLabel(role),
                    style: context.under.copyWith(color: c.textSecondary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One tap in the header: from what is on screen now to the other one.
class _ThemeQuickToggle extends ConsumerWidget {
  const _ThemeQuickToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return AppIconButton(
      icon: dark ? AppIcons.sun : AppIcons.moon,
      semanticLabel: dark ? 'מעבר למצב יום' : 'מעבר למצב לילה',
      onPressed: () => ref.read(themeModeProvider).value = dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }
}

