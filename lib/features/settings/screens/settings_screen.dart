import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme_mode.dart';
import '../../../core/auth/session_controller.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../../team/logic/team_format.dart' show initialsOf, roleLabel;
import '../data/settings_models.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import 'notifications_settings_screen.dart' show notificationStatusBadge;
import '../widgets/settings_frame.dart';
import 'dev_tools_group.dart';

/// The settings list: who is signed in, what is left to set up, then every part of the studio's setup with the state it is in.
/// Each row opens its own page. A part that is in order says so in plain text; a part that is not is the only thing with a
/// badge, so the page reads as "what needs me" first.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(settingsViewerProvider);
    final whatsapp = ref.watch(whatsappProvider);
    final calendar = ref.watch(calendarConnectionsProvider);
    final policy = ref.watch(policyProvider);
    final projectPolicy = ref.watch(projectPolicyProvider);
    final bot = ref.watch(botProvider);
    final customerBot = ref.watch(customerBotProvider);
    final notificationBadge = notificationStatusBadge(
      ref.watch(notificationPermissionProvider).value,
    );

    final failed = [
      (whatsapp, ref.read(whatsappProvider.notifier).retry),
      (calendar, ref.read(calendarConnectionsProvider.notifier).retry),
      (policy, ref.read(policyProvider.notifier).retry),
      (projectPolicy, ref.read(projectPolicyProvider.notifier).retry),
      (bot, ref.read(botProvider.notifier).retry),
    ].where((e) => e.$1.hasError && !e.$1.hasValue).toList();

    final todo = _todoOf(
      viewer: viewer,
      whatsapp: whatsapp,
      calendar: calendar,
      policy: policy,
    );

    return SettingsPageFrame(
      title: 'הגדרות',
      showBack: false,
      actions: const [_ThemeQuickToggle()],
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(whatsappProvider.notifier).refresh(),
            ref.read(calendarConnectionsProvider.notifier).refresh(),
            ref.read(policyProvider.notifier).refresh(),
            ref.read(projectPolicyProvider.notifier).refresh(),
            ref.read(botProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            _Account(viewer: viewer),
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
            if (todo.isNotEmpty) _TodoCard(todo: todo),
            SettingsGroup(
              title: 'חיבורים',
              children: [
                SettingsNavRow(
                  icon: AppIcons.phone,
                  title: 'וואטסאפ',
                  subtitle: 'הקו שהלקוחות כותבים אליו',
                  status: _state(
                    whatsapp,
                    done: (w) => w.status.configured,
                    doneLabel: 'מחובר',
                    openLabel: 'לא מחובר',
                  ),
                  onTap: () => context.push(SettingsPaths.whatsapp),
                ),
                SettingsNavRow(
                  icon: AppIcons.calendar,
                  title: 'יומן גוגל',
                  subtitle: 'סנכרון התורים ליומן שלך',
                  status: _state(
                    calendar,
                    done: (l) => l.any((c) => c.staffId == viewer.id),
                    doneLabel: 'מחובר',
                    openLabel: 'לא מחובר',
                  ),
                  onTap: () => context.push(SettingsPaths.calendar),
                ),
                SettingsNavRow(
                  icon: AppIcons.bot,
                  title: 'העוזר החכם',
                  subtitle: 'מי שעונה ללקוחות בוואטסאפ',
                  status: bot.value == null
                      ? (bot.isLoading ? const StatusSkeleton() : null)
                      : SettingsStateText(bot.value!.enabled ? 'פעיל' : 'כבוי'),
                  onTap: () => context.push(SettingsPaths.bot),
                ),
                SettingsNavRow(
                  icon: AppIcons.sparkle,
                  title: 'בוט לקוחות',
                  subtitle: 'המנוע החדש: רמה, שעות, זמנים, מקדמות וטקסטים',
                  status: customerBot.value == null
                      ? (customerBot.isLoading ? const StatusSkeleton() : null)
                      : SettingsStateText(
                          customerBot.value!.isNew ? 'פעיל' : 'לא פעיל',
                        ),
                  onTap: () => context.push(SettingsPaths.customerBot),
                ),
              ],
            ),
            if (viewer.isAdmin)
              SettingsGroup(
                title: 'עוזרי AI',
                children: [
                  SettingsNavRow(
                    icon: AppIcons.link,
                    title: 'חיבור עוזרי AI',
                    subtitle: 'Claude, ChatGPT ו-Gemini עם גישה לנתוני הסטודיו',
                    onTap: () => context.go(SettingsPaths.ai),
                  ),
                ],
              ),
            SettingsGroup(
              title: 'מדיניות הסטודיו',
              children: [
                SettingsNavRow(
                  icon: AppIcons.wallet,
                  title: 'תשלום ומקדמה',
                  subtitle: policy.value == null
                      ? 'איך הלקוחות משלמים ומה גובה המקדמה'
                      : depositLabel(policy.value!),
                  status: _state(
                    policy,
                    done: _paymentDone,
                    doneLabel: 'מוגדר',
                  ),
                  onTap: () => context.push(SettingsPaths.payments),
                ),
                SettingsNavRow(
                  icon: AppIcons.fileText,
                  title: 'ביטולים והצהרת בריאות',
                  subtitle: policy.value == null
                      ? 'מדיניות ביטול, טופס ותוקף'
                      : cancellationLabel(
                          policy.value!.cancellationCutoffHours,
                        ),
                  onTap: () => context.push(SettingsPaths.policy),
                ),
                SettingsNavRow(
                  icon: AppIcons.folder,
                  title: 'מדיניות פרויקטים',
                  subtitle: 'תיקונים, החלמה ומעקב אחרי לקוחות',
                  status: projectPolicy.value == null
                      ? (projectPolicy.isLoading
                            ? const StatusSkeleton()
                            : null)
                      : projectPolicy.value!.touchUpDecided
                      ? null
                      : const StatusBadge(
                          label: 'להחלטה',
                          tone: StatusTone.warning,
                          dot: false,
                        ),
                  onTap: () => context.push(SettingsPaths.projects),
                ),
              ],
            ),
            SettingsGroup(
              title: 'במכשיר הזה',
              children: [
                SettingsNavRow(
                  icon: AppIcons.bell,
                  title: 'התראות',
                  subtitle: 'הרשאת התראות במכשיר הזה',
                  status: notificationBadge == null
                      ? null
                      : notificationBadge.tone == StatusTone.success
                      ? SettingsStateText(notificationBadge.label)
                      : StatusBadge(
                          label: notificationBadge.label,
                          tone: notificationBadge.tone,
                          dot: false,
                        ),
                  onTap: () => context.push(SettingsPaths.notifications),
                ),
                const _ThemeModeRow(),
              ],
            ),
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

  static bool _paymentDone(StudioPolicy p) =>
      p.hasPaymentInstructions &&
      (!p.depositRequired || (p.depositAmount ?? 0) > 0);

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

/// A part of the setup that is not finished, and the page it is finished on.
class _Todo {
  const _Todo(this.title, this.path);

  final String title;
  final String path;
}

/// What is left of the three parts the setup checklist tracks and this page lists. Empty until they have loaded (and for an
/// artist, who does not run the setup).
List<_Todo> _todoOf({
  required SettingsViewer viewer,
  required AsyncValue<WhatsAppOverview> whatsapp,
  required AsyncValue<List<CalendarConnection>> calendar,
  required AsyncValue<StudioPolicy> policy,
}) {
  if (!viewer.isAdmin ||
      !whatsapp.hasValue ||
      !calendar.hasValue ||
      !policy.hasValue)
    return const [];
  return [
    if (!whatsapp.requireValue.status.configured)
      const _Todo('וואטסאפ', SettingsPaths.whatsapp),
    if (!calendar.requireValue.any((c) => c.staffId == viewer.id))
      const _Todo('יומן גוגל', SettingsPaths.calendar),
    if (!SettingsScreen._paymentDone(policy.requireValue))
      const _Todo('תשלום ומקדמה', SettingsPaths.payments),
  ];
}

/// What is left to set up, named, and one tap to the first of them. It is the only loud thing on the page, and it goes away
/// when the setup is done.
class _TodoCard extends StatelessWidget {
  const _TodoCard({required this.todo});

  final List<_Todo> todo;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.md, Space.lg, 0),
      child: Pressable(
        onTap: () => context.push(todo.first.path),
        borderRadius: Radii.lg,
        builder: (_, pressed) => Container(
          padding: const EdgeInsets.all(Space.lg),
          decoration: BoxDecoration(
            color: c.bgWarningSubtle,
            borderRadius: Radii.circular(Radii.lg),
            border: pressed ? Border.all(color: c.textWarning) : null,
          ),
          child: Row(
            children: [
              Icon(AppIcons.alertCircle, color: c.textWarning),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      todo.length == 1
                          ? 'נשאר חלק אחד להשלמה'
                          : 'נשארו ${todo.length} חלקים להשלמה',
                      style: AppText.labelLarge.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      todo.map((t) => t.title).join(' · '),
                      style: AppText.bodySmall.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              Icon(AppIcons.chevronRight, color: c.iconSecondary),
            ],
          ),
        ),
      ),
    );
  }
}

/// Who is signed in: the person, not a card. Name, then what they are in the studio, then the address.
class _Account extends StatelessWidget {
  const _Account({required this.viewer});

  final SettingsViewer viewer;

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
            'מראה',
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
