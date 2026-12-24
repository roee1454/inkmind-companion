import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session.dart';
import '../../../core/auth/session_controller.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/modals/calendar_sheet_frame.dart';
import '../../calendar/modals/calendar_sheets.dart';
import '../../calendar/modals/new_appointment_wizard.dart';
import '../../calendar/state/calendar_state.dart';
import '../../chats/state/chats_state.dart';
import '../../chats/widgets/chat_widgets.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../../onboarding/state/setup_state.dart';
import '../../onboarding/widgets/setup_strip.dart';
import '../../payments/state/payments_state.dart';
import '../../projects/state/projects_state.dart';
import '../../shell/widgets/command_palette.dart';
import '../../waitlist/data/waitlist_models.dart';
import '../../waitlist/state/waitlist_state.dart';
import '../state/home_state.dart';

/// The home page, on computers only: what waits for you and today in the calendar, and under them the projects that wait for
/// a next step, open money and the waitlist, each linking to its full page. On an ordinary day all of it is in sight without
/// scrolling. A phone opens on the conversations instead.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  /// From this width of the page the three lower cards stand side by side; under it the waitlist takes a row of its own.
  static const double _threeFrom = 1040;

  /// On a very large screen the lines stay short enough to follow.
  static const double _maxWidth = 1680;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(calendarClockProvider)();
    final session = ref.watch(sessionProvider);
    final name = session is SignedIn ? session.staff.name.trim().split(RegExp(r'\s+')).first : null;
    final today = ref.watch(homeTodayProvider).value;
    final setup = ref.watch(visibleSetupProvider);
    const gap = SizedBox.square(dimension: DeskSizes.gap);

    return Scaffold(
      backgroundColor: context.ground,
      body: SingleChildScrollView(
        padding: DeskSizes.page(context).copyWith(bottom: DeskSizes.gap),
        child: Align(
          alignment: AlignmentDirectional.topStart,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _maxWidth),
            child: LayoutBuilder(
              builder: (context, box) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ArrivingPart(
                    child: DeskTitle(
                      title: name == null ? greetingFor(now) : '${greetingFor(now)}, $name',
                      subtitle: [
                        longDate(now),
                        if (today != null && today.isNotEmpty) today.length == 1 ? 'תור אחד היום' : '${today.length} תורים היום',
                      ].join(' · '),
                      actions: [
                        const _FindButton(),
                        AppButton(
                          label: 'תור חדש',
                          icon: AppIcons.plus,
                          onPressed: () => showCalSheet<void>(context, NewAppointmentSheet(day: dateOnly(now))),
                        ),
                      ],
                    ),
                  ),
                  gap,
                  if (setup != null && !setup.botReady) ...[const ArrivingPart(child: StudioSetupStrip()), gap],
                  _Together(
                    children: [
                      (7, const _WaitingPanel()),
                      (
                        5,
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (setup != null && setup.botReady) ...[const SetupHomePanel(), gap],
                            const Expanded(child: _TodayPanel()),
                          ],
                        ),
                      ),
                    ],
                  ),
                  gap,
                  if (box.maxWidth >= _threeFrom)
                    const _Together(children: [(118, _ProjectsPanel()), (100, _MoneyPanel()), (96, _WaitlistPanel())])
                  else ...[
                    const _Together(children: [(122, _ProjectsPanel()), (100, _MoneyPanel())]),
                    gap,
                    const _WaitlistPanel(wide: true),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Cards side by side, all as high as the highest, each with its share of the width.
class _Together extends StatelessWidget {
  const _Together({required this.children});
  final List<(int, Widget)> children;

  @override
  Widget build(BuildContext context) => IntrinsicHeight(
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (i, (share, card)) in children.indexed) ...[if (i > 0) const SizedBox(width: DeskSizes.gap), Expanded(flex: share, child: card)],
      ],
    ),
  );
}

/// Opens the search palette. It looks like the field that opens, and says the keys that open it from anywhere.
class _FindButton extends StatelessWidget {
  const _FindButton();

  static const double _height = 44;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      key: commandPaletteButton,
      borderRadius: _height / 2,
      onTap: () => showCommandPalette(context, onOpen: context.go),
      builder: (context, pressed) => InkSoft(
        color: pressed && !inkFlows(context) ? c.bgSubtle : c.bgSurface,
        border: Border.all(color: c.borderDefault),
        radius: _height / 2,
        drips: false,
        child: SizedBox(
          height: _height,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Space.lg),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 10,
              children: [
                AppGlyphIcon(AppIcons.search, size: 20, color: c.iconSecondary),
                Text('חיפוש', style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                Text('Ctrl+K', textDirection: TextDirection.ltr, style: AppText.bodySmall.copyWith(color: c.textTertiary)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A part that did not load, with nothing from before to show and no attempt on its way. While Riverpod tries again by
/// itself the value counts as loading, and the failure still shows.
bool _failed(AsyncValue<Object?> v) => v.value == null && v.hasError && (!v.isLoading || v.retrying);

/// One part of the page failed; the others stand.
class _Failed extends StatelessWidget {
  const _Failed(this.message, {required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.xs, DeskSizes.edge, Space.sm),
    child: AppBanner(message: message, tone: FeedbackTone.warning, quiet: true, actionLabel: 'ניסיון חוזר', onAction: onRetry),
  );
}

/// Rows on their way, in the shape and the height of the rows that come: a circle, a square or nothing before one line or two.
class _Loading extends StatelessWidget {
  const _Loading(this.count, {this.height = 60, this.lead, this.lines = 2});
  final int count;
  final double height;
  final Widget? lead;
  final int lines;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: DeskSizes.edge),
    child: Column(
      children: [
        for (var i = 0; i < count; i++)
          Container(
            height: height + (i < count - 1 ? 1 : 0),
            decoration: i < count - 1 ? BoxDecoration(border: Border(bottom: BorderSide(color: context.colors.borderHair))) : null,
            child: Row(
              children: [
                if (lead != null) ...[lead!, const SizedBox(width: Space.md)],
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: Space.sm,
                    children: [
                      AppSkeleton(width: 96 + i * 37 % 60, height: 12),
                      if (lines > 1) AppSkeleton(width: 130 + i * 53 % 50, height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// The middle of a card with nothing to show.
class _Nothing extends StatelessWidget {
  const _Nothing({required this.icon, required this.title, this.text = '', this.small = false});
  final AppGlyph icon;
  final String title;
  final String text;
  final bool small;

  @override
  Widget build(BuildContext context) => Center(child: AppEmptyState(icon: icon, title: title, description: text, small: small));
}

class _WaitingPanel extends ConsumerWidget {
  const _WaitingPanel();

  static const _max = 6;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = ref.watch(homeWaitingChatsProvider);
    final cards = ref.watch(chatsWithCardsProvider);
    // Before the first stage of the setup is done the bot takes care of nothing yet.
    final botWorks = ref.watch(visibleSetupProvider)?.botReady ?? true;
    final now = DateTime.now();
    return AppPanel(
      title: 'מחכה לך',
      count: waiting?.length,
      actionLabel: 'לכל השיחות',
      onAction: () => context.go(Paths.chats),
      fill: waiting != null && waiting.isEmpty,
      child: waiting == null
          ? _failed(ref.watch(chatListProvider))
                ? _Failed('לא הצלחנו לטעון את השיחות.', onRetry: ref.read(chatListProvider.notifier).retry)
                : const _Loading(_max, lead: AppSkeleton.circle())
          : waiting.isEmpty
          ? _Nothing(icon: AppIcons.chat, title: 'אין כרגע שיחות שמחכות לך', text: botWorks ? 'הבוט מטפל בכל השאר.' : '')
          : Column(
              children: [
                for (final (i, chat) in waiting.take(_max).indexed)
                  ChatRow(
                    chat: chat,
                    now: now,
                    cardWaiting: hasCard(cards, chat),
                    showDivider: i < waiting.length - 1 && i < _max - 1,
                    onTap: () => context.go('${Paths.chats}/${chat.id}'),
                  ),
                if (waiting.length > _max)
                  Padding(
                    padding: const EdgeInsets.only(top: Space.sm),
                    child: Text('ועוד ${waiting.length - _max} בשיחות', style: AppText.bodySmall.copyWith(color: context.colors.textTertiary)),
                  ),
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
      fill: list != null && list.isEmpty,
      child: list == null
          ? _failed(async)
                ? _Failed(
                    'לא הצלחנו לטעון את היומן.',
                    onRetry: () => ref
                      ..invalidate(calendarDataProvider)
                      ..invalidate(homeTodayProvider),
                  )
                : const _Loading(3, lead: AppSkeleton(width: 44, height: 30, radius: 10))
          : list.isEmpty
          ? _Nothing(icon: AppIcons.calendar, title: isSaturday(today) ? 'שבת. הסטודיו סגור.' : 'אין תורים היום')
          : Column(children: [for (final (i, a) in list.indexed) _TodayRow(a, showDivider: i < list.length - 1)]),
    );
  }
}

/// An appointment of today: from when to when, who, which session of what, and its status.
class _TodayRow extends ConsumerWidget {
  const _TodayRow(this.appt, {required this.showDivider});
  final Appointment appt;
  final bool showDivider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    const figures = [FontFeature.tabularFigures()];
    return AppListRow(
      title: appt.forWhom,
      subtitle: appt.projectLine(ref.watch(projectTitlesProvider)[appt.projectId]),
      titleTrailing: ref.watch(blacklistOfProvider(appt.customerId)) != null ? const BlacklistBadge() : null,
      leading: SizedBox(
        width: 48,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(hhmm(appt.start), style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375, fontFeatures: figures)),
            Text(hhmm(appt.end), style: AppText.caption.copyWith(color: c.textTertiary, fontFeatures: figures)),
          ],
        ),
      ),
      trailing: StatusBadge(label: appt.status.label, tone: appt.status.tone, dot: false),
      showDivider: showDivider,
      onTap: () => showAppointmentDetails(context, appt.id),
    );
  }
}

class _MoneyPanel extends ConsumerWidget {
  const _MoneyPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(paymentsProvider);
    final state = async.value;
    void open(int tab) {
      ref.read(paymentsTabProvider.notifier).set(tab);
      context.go(Paths.payments);
    }

    Widget figures(Widget first, Widget second) => Padding(
      padding: const EdgeInsets.fromLTRB(DeskSizes.edge, Space.xs, DeskSizes.edge, Space.sm),
      child: Row(spacing: Space.md, children: [Expanded(child: first), Expanded(child: second)]),
    );
    final Widget child;
    if (state == null) {
      const tile = AppSkeleton(height: _Figure.height, radius: Radii.inner);
      child = _failed(async)
          ? _Failed('לא הצלחנו לטעון את התשלומים.', onRetry: ref.read(paymentsProvider.notifier).retry)
          : Column(children: [figures(tile, tile), const _Loading(3, height: 48, lines: 1)]);
    } else {
      final o = state.overview;
      final debts = [for (final d in o.debts) if (d.due > 0) d];
      child = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          figures(
            _Figure(label: 'חובות', amount: o.totalDue, count: debts.length == 1 ? 'פרויקט אחד' : '${debts.length} פרויקטים', onTap: () => open(0)),
            _Figure(label: 'מקדמות שלא שולמו', amount: o.totalDeposits, count: o.deposits.length == 1 ? 'תור אחד' : '${o.deposits.length} תורים', onTap: () => open(1)),
          ),
          for (final (i, d) in debts.take(3).indexed)
            AppListRow(
              title: d.displayName,
              subtitle: d.title,
              dense: true,
              showDivider: i < debts.take(3).length - 1,
              trailing: AmountDisplay(d.due, size: AmountSize.small),
              onTap: () => AppLinks.project(context, d.projectId),
            ),
        ],
      );
    }
    return AppPanel(title: 'כסף פתוח', actionLabel: 'לתשלומים', onAction: () => open(0), child: child);
  }
}

/// A sum on a tile that opens the list it adds up.
class _Figure extends StatelessWidget {
  const _Figure({required this.label, required this.amount, required this.count, required this.onTap});
  final String label;
  final int amount;
  final String count;
  final VoidCallback onTap;

  static const double height = 80;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.inner,
      builder: (context, pressed) => Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: Space.md),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : context.inset, borderRadius: Radii.circular(Radii.inner)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.xxs,
          children: [
            Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: c.textSecondary)),
            // A long sum shrinks to the tile instead of being cut.
            FittedBox(fit: BoxFit.scaleDown, child: AmountDisplay(amount, size: AmountSize.small)),
            Text(count, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.caption.copyWith(color: c.textTertiary)),
          ],
        ),
      ),
    );
  }
}

class _ProjectsPanel extends ConsumerWidget {
  const _ProjectsPanel();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final async = ref.watch(projectBoardProvider);
    final board = async.value;
    void open(ProjectFilter f) {
      ref.read(projectsTabProvider.notifier).set(0);
      ref.read(projectFilterProvider.notifier).set(f);
      context.go(Paths.projects);
    }

    final steps = board == null ? null : NextSteps.of(board.board.projects);
    final rows = [
      if (steps != null) ...[
        ('ממתינים לסגירת סשן', steps.awaitingClose, AppIcons.check, ProjectFilter.awaitingClose),
        ('הצעת מחיר לא נשלחה', steps.quoteToSend, AppIcons.wallet, ProjectFilter.consultation),
        ('הצעה נשלחה, מחכים ללקוח', steps.awaitingAnswer, AppIcons.clock, ProjectFilter.quoted),
        ('צריכים תור לסשן הבא', steps.needsBooking, AppIcons.calendar, ProjectFilter.inProgress),
      ],
    ];
    return AppPanel(
      title: 'פרויקטים שמחכים לצעד הבא',
      count: steps?.total,
      quietCount: true,
      actionLabel: 'לכל הפרויקטים',
      onAction: () => open(ProjectFilter.all),
      fill: steps?.total == 0,
      child: steps == null
          ? _failed(async)
                ? _Failed('לא הצלחנו לטעון את הפרויקטים.', onRetry: ref.read(projectBoardProvider.notifier).retry)
                : const _Loading(4, height: 48, lines: 1, lead: AppSkeleton(width: 36, height: 36, radius: Radii.md))
          : steps.total == 0
          ? const _Nothing(icon: AppIcons.folder, title: 'כל הפרויקטים מתקדמים', text: 'אין מה לעשות כרגע.', small: true)
          : Column(
              children: [
                for (final (i, (title, n, icon, filter)) in rows.indexed)
                  AppListRow(
                    title: title,
                    dense: true,
                    leading: _StepMark(icon, waits: n > 0),
                    trailing: Text('$n', style: AppText.titleSmall.copyWith(color: n == 0 ? c.textTertiary : c.textPrimary)),
                    showChevron: true,
                    showDivider: i < rows.length - 1,
                    onTap: () => open(filter),
                  ),
              ],
            ),
    );
  }
}

/// The sign of a step, quiet when no project waits for it.
class _StepMark extends StatelessWidget {
  const _StepMark(this.icon, {required this.waits});
  final AppGlyph icon;
  final bool waits;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(color: waits ? c.bgAccentSubtle : c.bgSubtle, borderRadius: Radii.circular(Radii.md)),
      child: AppGlyphIcon(icon, size: 20, color: waits ? c.textBrand : c.textTertiary),
    );
  }
}

class _WaitlistPanel extends ConsumerWidget {
  const _WaitlistPanel({this.wide = false});

  /// Across the page: the customers stand beside each other instead of one under the other.
  final bool wide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(waitlistProvider);
    final list = async.value;
    final offered = list?.where((e) => e.status == WaitlistStatus.offered).length ?? 0;
    Widget row(WaitlistEntry e, {required bool showDivider}) => AppListRow(
      title: e.customerName ?? e.customerPhone ?? 'לקוח',
      subtitle: e.artistName == null ? null : 'אצל ${e.artistName}',
      dense: true,
      leading: CustomerAvatar(customerId: e.customerId, initials: (e.customerName ?? '').trim().isEmpty ? null : initialsOf(e.customerName!), size: AvatarSize.small),
      showDivider: showDivider,
      onTap: () {
        pickWaitlistEntry(ref, e.id);
        context.go(Paths.waitlist);
      },
    );
    const line = EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, Space.sm);
    return AppPanel(
      title: 'רשימת המתנה',
      actionLabel: 'לרשימה',
      onAction: () => context.go(Paths.waitlist),
      fill: !wide && list != null && list.isEmpty,
      child: list == null
          ? _failed(async)
                ? _Failed('לא הצלחנו לטעון את רשימת ההמתנה.', onRetry: () => ref.invalidate(waitlistProvider))
                : const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(padding: line, child: AppSkeleton(width: 220, height: 13)),
                      _Loading(3, height: 48, lines: 1, lead: AppSkeleton.circle(size: 32)),
                    ],
                  )
          : list.isEmpty
          ? const _Nothing(icon: AppIcons.clock, title: 'אין אף אחד ברשימת ההמתנה', small: true)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: line,
                  child: Text(_waitlistLine(list.length, offered), style: AppText.bodySmall.copyWith(color: context.colors.textSecondary)),
                ),
                if (wide)
                  Row(
                    children: [
                      for (final e in list.take(3)) Expanded(child: row(e, showDivider: false)),
                      for (var i = list.length; i < 3; i++) const Spacer(),
                    ],
                  )
                else
                  for (final (i, e) in list.take(3).indexed) row(e, showDivider: i < list.take(3).length - 1),
              ],
            ),
    );
  }
}

/// How many wait for a place, and how many of them were already offered one.
String _waitlistLine(int waiting, int offered) => waiting == 1
    ? 'לקוח אחד מחכה לתור שמתפנה.${offered == 1 ? ' כבר הוצע לו מקום.' : ''}'
    : [
        '$waiting לקוחות מחכים לתור שמתפנה.',
        if (offered > 0) offered == 1 ? 'לאחד מהם כבר הוצע מקום.' : 'ל-$offered מהם כבר הוצע מקום.',
      ].join(' ');
