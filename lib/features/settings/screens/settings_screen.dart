import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/logic/team_format.dart' show initialsOf, roleLabel, roleTone;
import '../data/settings_models.dart';
import '../logic/settings_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';

/// The settings list: who is signed in, then every part of the studio's setup with the state it is in. Each row opens its
/// own page. The parts that are not finished say so, so this is also where the studio finds what is left to do.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewer = ref.watch(settingsViewerProvider);
    final studio = ref.watch(studioProvider);
    final whatsapp = ref.watch(whatsappProvider);
    final calendar = ref.watch(calendarConnectionsProvider);
    final policy = ref.watch(policyProvider);
    final projectPolicy = ref.watch(projectPolicyProvider);
    final closures = ref.watch(closuresProvider);
    final faq = ref.watch(faqProvider);
    final bot = ref.watch(botProvider);

    final failed = [
      (studio, ref.read(studioProvider.notifier).retry),
      (whatsapp, ref.read(whatsappProvider.notifier).retry),
      (calendar, ref.read(calendarConnectionsProvider.notifier).retry),
      (policy, ref.read(policyProvider.notifier).retry),
      (projectPolicy, ref.read(projectPolicyProvider.notifier).retry),
      (closures, ref.read(closuresProvider.notifier).retry),
      (faq, ref.read(faqProvider.notifier).retry),
      (bot, ref.read(botProvider.notifier).retry),
    ].where((e) => e.$1.hasError && !e.$1.hasValue).toList();

    final progress = _Progress.of(viewer: viewer, whatsapp: whatsapp, calendar: calendar, policy: policy, closures: closures, faq: faq);

    return SettingsPageFrame(
      title: 'הגדרות',
      showBack: false,
      body: RefreshIndicator(
        onRefresh: () async {
          await Future.wait([
            ref.read(studioProvider.notifier).refresh(),
            ref.read(whatsappProvider.notifier).refresh(),
            ref.read(calendarConnectionsProvider.notifier).refresh(),
            ref.read(policyProvider.notifier).refresh(),
            ref.read(projectPolicyProvider.notifier).refresh(),
            ref.read(closuresProvider.notifier).refresh(),
            ref.read(faqProvider.notifier).refresh(),
            ref.read(botProvider.notifier).refresh(),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.only(bottom: Space.xxl),
          children: [
            _AccountCard(viewer: viewer),
            if (failed.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.sm,
                  children: [
                    const AppBanner(message: 'לא הצלחנו לטעון חלק מההגדרות. אפשר להיכנס לכל חלק ולנסות שוב.', tone: FeedbackTone.danger),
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
            if (progress != null && progress.left > 0) _ProgressCard(progress: progress),
            const _Group('הסטודיו'),
            SettingsNavRow(
              icon: AppIcons.settings,
              title: 'פרטי הסטודיו',
              subtitle: studio.value?.name ?? 'שם ולוגו',
              status: studio.isLoading && !studio.hasValue ? const StatusSkeleton() : null,
              onTap: () => context.go(SettingsPaths.studio),
            ),
            SettingsNavRow(icon: AppIcons.team, title: 'צוות', subtitle: 'אמנים, מנהלים והזמנות', onTap: () => context.go(Paths.team)),
            SettingsNavRow(
              icon: AppIcons.closures,
              title: 'ימי סגירה',
              subtitle: closures.value == null ? 'חגים וימים שהסטודיו סגור' : closuresCount(closures.value!.length),
              status: _state(closures, done: (l) => l.isNotEmpty, doneLabel: 'מוגדר'),
              onTap: () => context.push(Paths.closures),
            ),
            SettingsNavRow(
              icon: AppIcons.helpCircle,
              title: 'שאלות נפוצות',
              subtitle: faq.value == null ? 'תשובות שהבוט נותן ללקוחות' : faqCount(faq.value!.length),
              status: _state(faq, done: (l) => l.isNotEmpty, doneLabel: 'מוגדר'),
              onTap: () => context.push(Paths.faq),
              showDivider: false,
            ),
            const _Group('חיבורים'),
            SettingsNavRow(
              icon: AppIcons.phone,
              title: 'וואטסאפ',
              subtitle: 'הקו שהלקוחות כותבים אליו',
              status: _state(whatsapp, done: (w) => w.status.configured, doneLabel: 'מחובר', openLabel: 'לא מחובר'),
              onTap: () => context.go(SettingsPaths.whatsapp),
            ),
            SettingsNavRow(
              icon: AppIcons.calendar,
              title: 'יומן גוגל',
              subtitle: 'סנכרון התורים ליומן שלך',
              status: _state(calendar, done: (l) => l.any((c) => c.staffId == viewer.id), doneLabel: 'מחובר', openLabel: 'לא מחובר'),
              onTap: () => context.go(SettingsPaths.calendar),
              showDivider: false,
            ),
            const _Group('תשלומים ומדיניות'),
            SettingsNavRow(
              icon: AppIcons.wallet,
              title: 'תשלום ומקדמה',
              subtitle: policy.value == null ? 'איך הלקוחות משלמים ומה גובה המקדמה' : depositLabel(policy.value!),
              status: _state(policy, done: _paymentDone, doneLabel: 'מוגדר'),
              onTap: () => context.go(SettingsPaths.payments),
            ),
            SettingsNavRow(
              icon: AppIcons.fileText,
              title: 'ביטולים והצהרת בריאות',
              subtitle: policy.value == null ? 'מדיניות ביטול, טופס ותוקף' : cancellationLabel(policy.value!.cancellationCutoffHours),
              onTap: () => context.go(SettingsPaths.policy),
            ),
            SettingsNavRow(
              icon: AppIcons.folder,
              title: 'מדיניות פרויקטים',
              subtitle: 'תיקונים, החלמה ומעקב אחרי לקוחות',
              status: projectPolicy.value == null
                  ? (projectPolicy.isLoading ? const StatusSkeleton() : null)
                  : projectPolicy.value!.touchUpDecided
                  ? null
                  : const StatusBadge(label: 'להחלטה', tone: StatusTone.warning, dot: false),
              onTap: () => context.go(SettingsPaths.projects),
              showDivider: false,
            ),
            const _Group('העוזר'),
            SettingsNavRow(
              icon: AppIcons.bot,
              title: 'העוזר החכם',
              subtitle: 'מי שעונה ללקוחות בוואטסאפ',
              status: bot.value == null
                  ? (bot.isLoading ? const StatusSkeleton() : null)
                  : StatusBadge(label: bot.value!.enabled ? 'פעיל' : 'כבוי', tone: bot.value!.enabled ? StatusTone.success : StatusTone.neutral, dot: false),
              onTap: () => context.go(SettingsPaths.bot),
              showDivider: false,
            ),
            const _Group('החשבון'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: AppButton(
                label: 'התנתקות',
                style: AppButtonStyle.secondary,
                icon: AppIcons.close,
                expand: true,
                onPressed: ref.read(sessionProvider.notifier).logout,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static bool _paymentDone(StudioPolicy p) => p.hasPaymentInstructions && (!p.depositRequired || (p.depositAmount ?? 0) > 0);

  /// The badge of a setup item: a skeleton while loading, nothing when it failed (the banner above says so), else done or open.
  static Widget? _state<T>(AsyncValue<T> value, {required bool Function(T) done, required String doneLabel, String openLabel = 'להשלמה'}) {
    if (!value.hasValue) return value.isLoading ? const StatusSkeleton() : null;
    return done(value.requireValue)
        ? StatusBadge(label: doneLabel, tone: StatusTone.success, dot: false)
        : StatusBadge(label: openLabel, tone: StatusTone.warning, dot: false);
  }
}

/// How much of the setup is done, over the five parts the checklist tracks that this page can see. Null until they have loaded
/// (and for an artist, who does not run the setup).
class _Progress {
  const _Progress(this.done, this.total);

  final int done;
  final int total;
  int get left => total - done;

  static _Progress? of({
    required SettingsViewer viewer,
    required AsyncValue<WhatsAppOverview> whatsapp,
    required AsyncValue<List<CalendarConnection>> calendar,
    required AsyncValue<StudioPolicy> policy,
    required AsyncValue<List<Closure>> closures,
    required AsyncValue<List<FaqEntry>> faq,
  }) {
    if (!viewer.isAdmin || !whatsapp.hasValue || !calendar.hasValue || !policy.hasValue || !closures.hasValue || !faq.hasValue) return null;
    final checks = [
      whatsapp.requireValue.status.configured,
      calendar.requireValue.any((c) => c.staffId == viewer.id),
      SettingsScreen._paymentDone(policy.requireValue),
      closures.requireValue.isNotEmpty,
      faq.requireValue.isNotEmpty,
    ];
    return _Progress(checks.where((c) => c).length, checks.length);
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final _Progress progress;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
      child: Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: c.borderDefault),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.sm,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('השלמת הגדרות הסטודיו', style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                ),
                Text('${progress.done} מתוך ${progress.total}', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
              ],
            ),
            AppProgressBar(value: progress.done / progress.total, thick: true),
            Text(
              progress.left == 1
                  ? 'נשאר חלק אחד. הוא מסומן "לא מחובר" או "להשלמה" ברשימה.'
                  : 'נשארו ${progress.left} חלקים. הם מסומנים "לא מחובר" או "להשלמה" ברשימה.',
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({required this.viewer});

  final SettingsViewer viewer;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final role = viewer.role;
    return Container(
      color: c.bgSurface,
      padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.md),
      child: Row(
        children: [
          AppAvatar(size: AvatarSize.large, initials: viewer.name == null ? null : initialsOf(viewer.name!)),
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
                if (viewer.email != null) LtrText(viewer.email!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          if (role != null) StatusBadge(label: roleLabel(role), tone: roleTone(role), dot: false),
        ],
      ),
    );
  }
}

class _Group extends StatelessWidget {
  const _Group(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.xs),
    child: SectionHeader(title: title),
  );
}
