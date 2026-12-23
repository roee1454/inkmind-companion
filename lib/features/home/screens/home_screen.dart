import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/modals/calendar_sheet_frame.dart';
import '../../calendar/modals/calendar_sheets.dart';
import '../../calendar/modals/new_appointment_wizard.dart';
import '../../calendar/state/calendar_state.dart';
import '../../calendar/widgets/calendar_widgets.dart';
import '../../chats/state/chats_state.dart';
import '../../chats/widgets/chat_widgets.dart';
import '../../onboarding/state/setup_state.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../../payments/state/payments_state.dart';
import '../../projects/state/projects_state.dart';
import '../../shell/widgets/command_palette.dart';
import '../../waitlist/data/waitlist_models.dart';
import '../../waitlist/state/waitlist_state.dart';
import '../state/home_state.dart';
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;

/// The home page, on computers only: what waits for you, today in the calendar, open money, projects that wait for a next
/// step and the waitlist, each linking to its full page. A phone opens on the conversations instead.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final now = ref.read(calendarClockProvider)();
    final session = ref.watch(sessionProvider);
    final name = session is SignedIn ? session.staff.name.trim().split(RegExp(r'\s+')).first : null;
    final today = ref.watch(homeTodayProvider).value;
    final waiting = ref.watch(homeWaitingChatsProvider);
    final setup = ref.watch(visibleSetupProvider);
    final facts = [
      longDate(now),
      if (today != null) today.isEmpty ? 'אין תורים היום' : today.length == 1 ? 'תור אחד היום' : '${today.length} תורים היום',
      if (waiting != null && waiting.isNotEmpty) waiting.length == 1 ? 'דבר אחד מחכה לך' : '${waiting.length} דברים מחכים לך',
    ];

    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl, Space.xl, Space.xxl),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1280),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ArrivingPart(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name == null ? greetingFor(now) : '${greetingFor(now)}, $name',
                              style: AppText.titleLarge.copyWith(color: c.textPrimary),
                            ),
                            const SizedBox(height: Space.xs),
                            Text(facts.join(' · '), style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                          ],
                        ),
                      ),
                      AppButton(
                        key: commandPaletteButton,
                        label: 'חיפוש  ·  Ctrl+K',
                        icon: AppIcons.search,
                        style: AppButtonStyle.tertiary,
                        onPressed: () => showCommandPalette(context, onOpen: context.go),
                      ),
                      const SizedBox(width: Space.sm),
                      AppButton(
                        label: 'תור חדש',
                        icon: AppIcons.plus,
                        onPressed: () => showCalSheet<void>(context, NewAppointmentSheet(day: dateOnly(now))),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: Space.xl),
                if (setup != null && !setup.botReady) ...[
                  ClipRRect(borderRadius: Radii.circular(Radii.lg), child: const StudioSetupStrip()),
                  const SizedBox(height: Space.lg),
                ],
                LayoutBuilder(
                  builder: (context, box) {
                    const gap = SizedBox(width: Space.lg, height: Space.lg);
                    final start = [const _WaitingPanel(), gap, const _ProjectsPanel()];
                    final end = [if (setup != null && setup.botReady) ...[const SetupHomePanel(), gap], const _TodayPanel(), gap, const _MoneyPanel(), gap, const _WaitlistPanel()];
                    if (box.maxWidth < 860) {
                      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [...start, gap, ...end]);
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 3, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: start)),
                        gap,
                        Expanded(flex: 2, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: end)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A line of quiet text inside a panel, for empty and loading states.
class _Note extends StatelessWidget {
  const _Note(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: Space.lg),
    child: Text(text, style: AppText.bodyMedium.copyWith(color: context.colors.textTertiary)),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) => const Column(children: [ListRowSkeleton(), ListRowSkeleton()]);
}

class _WaitingPanel extends ConsumerWidget {
  const _WaitingPanel();

  static const _max = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(homeWaitingChatsProvider);
    final cards = ref.watch(chatsWithCardsProvider);
    final now = DateTime.now();
    return AppPanel(
      title: 'מחכה לך',
      count: waiting?.length,
      actionLabel: 'לכל השיחות',
      onAction: () => context.go(Paths.chats),
      child: waiting == null
          ? ref.watch(chatListProvider).hasError
                ? const _Note('לא הצלחנו לטעון את השיחות.')
                : const _Loading()
          : waiting.isEmpty
          ? const _Note('אין כרגע שיחות שמחכות לך. הבוט מטפל בכל השאר.')
          : Column(
              children: [
                for (final chat in waiting.take(_max))
                  ChatRow(
                    chat: chat,
                    now: now,
                    cardWaiting: hasCard(cards, chat),
                    onTap: () => context.go('${Paths.chats}/${chat.id}'),
                  ),
                if (waiting.length > _max) _Note('ועוד ${waiting.length - _max} בשיחות'),
              ],
            ),
    );
  }
}

class _TodayPanel extends ConsumerWidget {
  const _TodayPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(homeTodayProvider);
    final today = dateOnly(ref.read(calendarClockProvider)());
    final list = async.value;
    return AppPanel(
      title: 'היום ביומן',
      actionLabel: 'לשבוע המלא',
      onAction: () {
        ref.read(calendarFocusProvider.notifier)
          ..pick(today)
          ..setView(CalendarView.week);
        context.go(Paths.calendar);
      },
      child: list == null
          ? async.hasError
                ? const _Note('לא הצלחנו לטעון את היומן.')
                : const _Loading()
          : list.isEmpty
          ? _Note(isSaturday(today) ? 'שבת. הסטודיו סגור.' : 'אין תורים היום.')
          : Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Column(
                children: [
                  for (final a in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: Space.xs),
                      child: CalCompactTile(a, onTap: () => showAppointmentDetails(context, a.id)),
                    ),
                ],
              ),
            ),
    );
  }
}

class _MoneyPanel extends ConsumerWidget {
  const _MoneyPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(paymentsProvider);
    final state = async.value;
    void open(int tab) {
      ref.read(paymentsTabProvider.notifier).set(tab);
      context.go(Paths.payments);
    }

    if (state == null) {
      return AppPanel(
        title: 'כסף פתוח',
        actionLabel: 'לתשלומים',
        onAction: () => open(0),
        child: async.hasError ? const _Note('לא הצלחנו לטעון את התשלומים.') : const _Loading(),
      );
    }
    final o = state.overview;
    final debts = [for (final d in o.debts) if (d.due > 0) d];
    final depositTotal = o.deposits.fold<int>(0, (n, d) => n + d.amount);
    Widget figure(String label, int amount, String count, int tab) => Expanded(
      child: Pressable(
        onTap: () => open(tab),
        builder: (_, _) => Padding(
          padding: const EdgeInsets.all(Space.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppText.labelMedium.copyWith(color: c.textSecondary)),
              const SizedBox(height: Space.xs),
              AmountDisplay(amount, size: AmountSize.small),
              Text(count, style: AppText.caption.copyWith(color: c.textTertiary)),
            ],
          ),
        ),
      ),
    );
    return AppPanel(
      title: 'כסף פתוח',
      actionLabel: 'לתשלומים',
      onAction: () => open(0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.xs, vertical: Space.xs),
            child: Row(
              children: [
                figure('חובות', o.totalDue, debts.length == 1 ? 'פרויקט אחד' : '${debts.length} פרויקטים', 0),
                figure('מקדמות שלא שולמו', depositTotal, o.deposits.length == 1 ? 'תור אחד' : '${o.deposits.length} תורים', 1),
              ],
            ),
          ),
          for (final (i, d) in debts.take(3).indexed)
            AppListRow(
              title: d.displayName,
              subtitle: d.title,
              showDivider: i < debts.take(3).length - 1,
              trailing: AmountDisplay(d.due, size: AmountSize.small),
              onTap: () => AppLinks.project(context, d.projectId),
            ),
        ],
      ),
    );
  }
}

class _ProjectsPanel extends ConsumerWidget {
  const _ProjectsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectBoardProvider);
    final board = async.value;
    void open(ProjectFilter f) {
      ref.read(projectsTabProvider.notifier).set(0);
      ref.read(projectFilterProvider.notifier).set(f);
      context.go(Paths.projects);
    }

    if (board == null) {
      return AppPanel(
        title: 'פרויקטים שמחכים לצעד הבא',
        child: async.hasError ? const _Note('לא הצלחנו לטעון את הפרויקטים.') : const _Loading(),
      );
    }
    final steps = NextSteps.of(board.board.projects);
    final rows = [
      ('ממתינים לסגירת סשן', steps.awaitingClose, AppIcons.check, ProjectFilter.awaitingClose),
      ('הצעת מחיר לא נשלחה', steps.quoteToSend, AppIcons.wallet, ProjectFilter.consultation),
      ('הצעה נשלחה, מחכים ללקוח', steps.awaitingAnswer, AppIcons.clock, ProjectFilter.quoted),
      ('צריכים תור לסשן הבא', steps.needsBooking, AppIcons.calendar, ProjectFilter.inProgress),
    ];
    return AppPanel(
      title: 'פרויקטים שמחכים לצעד הבא',
      count: steps.total,
      actionLabel: 'לכל הפרויקטים',
      onAction: () => open(ProjectFilter.all),
      child: steps.total == 0
          ? const _Note('כל הפרויקטים מתקדמים. אין מה לעשות כרגע.')
          : Column(
              children: [
                for (final (i, r) in rows.indexed)
                  AppListRow(
                    title: r.$1,
                    leading: ToneMark(icon: r.$3, tone: r.$2 == 0 ? MarkTone.neutral : MarkTone.brand, size: 32),
                    trailing: Text('${r.$2}', style: AppText.titleSmall.copyWith(color: r.$2 == 0 ? context.colors.textTertiary : context.colors.textPrimary)),
                    showChevron: true,
                    showDivider: i < rows.length - 1,
                    onTap: () => open(r.$4),
                  ),
              ],
            ),
    );
  }
}

class _WaitlistPanel extends ConsumerWidget {
  const _WaitlistPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(waitlistProvider);
    final list = async.value;
    final offered = list?.where((e) => e.status == WaitlistStatus.offered).length ?? 0;
    return AppPanel(
      title: 'רשימת המתנה',
      count: list?.length,
      actionLabel: 'לרשימה',
      onAction: () => context.go(Paths.waitlist),
      child: list == null
          ? async.hasError
                ? const _Note('לא הצלחנו לטעון את רשימת ההמתנה.')
                : const _Loading()
          : list.isEmpty
          ? const _Note('אין אף אחד ברשימת ההמתנה.')
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Note(
                  [
                    list.length == 1 ? 'לקוח אחד מחכה לתור שמתפנה.' : '${list.length} לקוחות מחכים לתור שמתפנה.',
                    if (offered > 0) offered == 1 ? 'לאחד מהם כבר הוצע מקום.' : 'ל-$offered מהם כבר הוצע מקום.',
                  ].join(' '),
                ),
                for (final (i, e) in list.take(3).indexed)
                  AppListRow(
                    title: e.customerName ?? e.customerPhone ?? 'לקוח',
                    subtitle: e.artistName == null ? null : 'אצל ${e.artistName}',
                    leading: CustomerAvatar(customerId: e.customerId, initials: (e.customerName ?? '').trim().isEmpty ? null : initialsOf(e.customerName!), size: AvatarSize.small),
                    showDivider: i < list.take(3).length - 1,
                    onTap: () {
                      pickWaitlistEntry(ref, e.id);
                      context.go(Paths.waitlist);
                    },
                  ),
              ],
            ),
    );
  }
}
