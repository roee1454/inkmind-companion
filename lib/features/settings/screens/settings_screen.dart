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
import '../../onboarding/data/setup_repository.dart' show SetupStepId;
import '../../onboarding/state/setup_state.dart';
import '../../onboarding/widgets/setup_card.dart';
import '../../team/logic/team_format.dart' show initialsOf, roleLabel;
import '../../team/state/team_state.dart' show myAvatarUrlProvider;
import '../logic/customer_bot_format.dart' show botLevelLabel;
import '../settings_paths.dart';
import '../widgets/settings_workspace.dart';
import '../state/settings_state.dart';
import '../widgets/notification_permission_card.dart'
    show notificationStatusBadge;
import '../widgets/settings_frame.dart';
import 'dev_tools_group.dart';

/// The settings list: who is signed in, the studio setup card (for whoever sets the studio up), then every part of the
/// setup with the state it is in. Each row opens its own page. A row whose setup step is still open carries the stage it
/// belongs to; with "only what is missing" on, the groups give way to the open steps, stage by stage.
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
    // Beside an open page on a computer, the list shows which one it is.
    final openPath = embedded ? GoRouterState.of(context).uri.path : null;
    bool isOpen(String path) => openPath != null && openPath.startsWith(path);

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

    final frame = SettingsPageFrame(
      title: 'הגדרות',
      showBack: moreBack(context) != null,
      backTo: Paths.landing,
      actions: const [_ThemeQuickToggle()],
      body: RefreshIndicator(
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
                      onPressed: () {
                        for (final f in failed) {
                          f.$2();
                        }
                      },
                    ),
                  ],
                ),
              ),
            if (setup != null) const SetupCard(),
            if (missingOnly) const SetupStageList(),
            if (!missingOnly) ...[
            SettingsGroup(
              title: 'חיבורים',
              children: [
                SettingsNavRow(
                  leading: const SettingsBrandMark('assets/brands/whatsapp.svg', 'וואטסאפ'),
                  title: 'וואטסאפ',
                  subtitle: 'הקו שהלקוחות כותבים אליו',
                  status: stageOr(const [SetupStepId.whatsapp], _state(
                    whatsapp,
                    done: (w) => w.status.configured,
                    doneLabel: 'מחובר',
                    openLabel: 'לא מחובר',
                  )),
                  selected: isOpen(SettingsPaths.whatsapp),
                  onTap: () => openSettingsPage(context, SettingsPaths.whatsapp),
                ),
                SettingsNavRow(
                  leading: const SettingsBrandMark('assets/brands/google_calendar.svg', 'יומן גוגל'),
                  title: 'יומן גוגל',
                  subtitle: 'סנכרון התורים ליומן שלך',
                  status: stageOr(const [SetupStepId.googleCalendar], _state(
                    calendar,
                    done: (l) => l.any((c) => c.staffId == viewer.id),
                    doneLabel: 'מחובר',
                    openLabel: 'לא מחובר',
                  )),
                  selected: isOpen(SettingsPaths.calendar),
                  onTap: () => openSettingsPage(context, SettingsPaths.calendar),
                ),
                if (viewer.isAdmin)
                  SettingsNavRow(
                    icon: AppIcons.sparkle,
                    title: 'עוזרי AI',
                    subtitle: 'Claude, ChatGPT ו-Gemini עם גישה לנתוני הסטודיו',
                    selected: isOpen(SettingsPaths.ai),
                    onTap: () => openSettingsPage(context, SettingsPaths.ai),
                  ),
              ],
            ),
            SettingsGroup(
              title: 'לקוחות',
              children: [
                SettingsNavRow(
                  icon: AppIcons.bot,
                  title: 'בוט לקוחות',
                  subtitle: 'רמה, שעות, הדרך של לקוח וההודעות',
                  status: stageOr(
                    const [SetupStepId.payment, SetupStepId.faq, SetupStepId.healthForm, SetupStepId.policies, SetupStepId.reviewLink],
                    customerBot.value == null
                        ? (customerBot.isLoading ? const StatusSkeleton() : null)
                        : SettingsStateText(botLevelLabel(customerBot.value!.level)),
                  ),
                  selected: isOpen(SettingsPaths.customerBot),
                  onTap: () => openSettingsPage(context, SettingsPaths.customerBot),
                ),
                SettingsNavRow(
                  icon: AppIcons.users,
                  title: 'מעקב לקוחות',
                  subtitle: 'מתי פנייה או ייעוץ נחשבים אבודים, ומתי לקוח רדום',
                  selected: isOpen(SettingsPaths.tracking),
                  onTap: () => openSettingsPage(context, SettingsPaths.tracking),
                ),
              ],
            ),
            if (viewer.isAdmin)
              SettingsGroup(
                title: 'הסטודיו',
                children: [
                  SettingsNavRow(
                    icon: AppIcons.clock,
                    title: 'שעות עבודה',
                    subtitle: 'מתי כל מקעקע עובד, לפי זה הבוט מציע תורים',
                    status: setupStageBadge(setup, const [SetupStepId.workHours]),
                    onTap: () => context.push(Paths.team),
                  ),
                  SettingsNavRow(
                    icon: AppIcons.users,
                    title: 'צוות',
                    subtitle: 'מי עובד בסטודיו, הזמנות ותפקידים',
                    status: setupStageBadge(setup, const [SetupStepId.team, SetupStepId.portfolio]),
                    onTap: () => context.push(Paths.team),
                  ),
                  SettingsNavRow(
                    icon: AppIcons.calendar,
                    title: 'חגים וסגירות',
                    subtitle: 'ימים שהסטודיו סגור והבוט לא קובע בהם',
                    status: setupStageBadge(setup, const [SetupStepId.closures]),
                    onTap: () => context.push(Paths.closures),
                  ),
                ],
              ),
            SettingsGroup(
              title: 'מערכת',
              children: [
                if (viewer.isAdmin)
                  SettingsNavRow(
                    icon: AppIcons.receipt,
                    title: 'עלויות חודשיות',
                    subtitle: 'כמה המערכת עולה החודש, מול התקציב',
                    selected: isOpen(SettingsPaths.costs),
                    onTap: () => openSettingsPage(context, SettingsPaths.costs),
                  ),
                SettingsNavRow(
                  icon: AppIcons.bell,
                  title: 'הרשאות',
                  subtitle: 'התראות, מיקרופון ואימות ביומטרי במכשיר הזה',
                  status: stageOr(
                    const [SetupStepId.notifications],
                    notificationBadge == null
                        ? null
                        : notificationBadge.tone == StatusTone.success
                        ? SettingsStateText(notificationBadge.label)
                        : StatusBadge(label: notificationBadge.label, tone: notificationBadge.tone, dot: false),
                  ),
                  selected: isOpen(SettingsPaths.permissions),
                  onTap: () => openSettingsPage(context, SettingsPaths.permissions),
                ),
                const _ThemeModeRow(),
              ],
            ),
            ],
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
    // On a computer the list stands beside the page it opens; with none open yet, the other side says so.
    if (embedded || !AppMotion.isWide(context)) return frame;
    return const SettingsWorkspaceEmpty();
  }

  /// The state of a setup item: a skeleton while loading, nothing when it failed (the banner above says so), plain text when
  /// it is in order and a badge when it is not.
  static Widget? _state<T>(
    AsyncValue<T> value, {
    required bool Function(T) done,
    required String doneLabel,
    String openLabel = 'להשלמה',
  }) {
    if (!value.hasValue) return value.isLoading ? const StatusSkeleton() : null;
    return done(value.requireValue)
        ? SettingsStateText(doneLabel)
        : StatusBadge(label: openLabel, tone: StatusTone.warning, dot: false);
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
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  ),
                if (viewer.email != null)
                  LtrText(
                    viewer.email!,
                    style: AppText.bodySmall.copyWith(color: c.textTertiary),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _modeOptions = [ThemeMode.system, ThemeMode.light, ThemeMode.dark];

/// System, light or dark. Saved on this device and applied at once.
class _ThemeModeRow extends ConsumerWidget {
  const _ThemeModeRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.watch(themeModeProvider);
    return Padding(
      padding: const EdgeInsets.all(Space.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.md,
        children: [
          Text(
            'ערכת נושא',
            style: AppText.labelLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          ValueListenableBuilder<ThemeMode>(
            valueListenable: notifier,
            builder: (context, mode, _) => AppSegmentedControl(
              options: const ['לפי המכשיר', 'יום', 'לילה'],
              selectedIndex: _modeOptions.indexOf(mode),
              onChanged: (i) => notifier.value = _modeOptions[i],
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
      icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      semanticLabel: dark ? 'מעבר למצב יום' : 'מעבר למצב לילה',
      onPressed: () => ref.read(themeModeProvider).value = dark
          ? ThemeMode.light
          : ThemeMode.dark,
    );
  }
}

