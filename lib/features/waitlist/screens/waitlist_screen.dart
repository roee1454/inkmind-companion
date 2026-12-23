import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../core/routing/back_navigation.dart' show moreBack;
import '../../../core/routing/list_offset.dart';
import '../../../core/routing/route_guard.dart' show Paths;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../data/waitlist_models.dart';
import '../logic/waitlist_format.dart';
import '../state/waitlist_state.dart';
import '../widgets/waitlist_day_section.dart';
import '../widgets/waitlist_entry_view.dart';

/// "רשימת המתנה": who waits for a place, by the day they wait for, with search and filters. An entry opens with links
/// to its conversation, customer, appointment, piece and day in the calendar: in a sheet on a phone, and beside the
/// list from 1024 px wide.
class WaitlistScreen extends ConsumerStatefulWidget {
  const WaitlistScreen({super.key});

  @override
  ConsumerState<WaitlistScreen> createState() => _WaitlistScreenState();
}

class _WaitlistScreenState extends ConsumerState<WaitlistScreen> {
  // Coming back from a link finds the search as it was left, and the field says so.
  late final _search = TextEditingController(text: ref.read(waitlistQueryProvider));

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _clearSearch() {
    _search.clear();
    ref.read(waitlistQueryProvider.notifier).set('');
  }

  void _open(WaitlistEntry e) {
    if (AppMotion.isWide(context)) {
      ref.read(selectedWaitlistEntryProvider.notifier).set(e.id);
    } else {
      showWaitlistEntrySheet(context, e.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final wide = AppMotion.isWide(context);
    final visible = ref.watch(visibleWaitlistProvider);
    final selected = ref.watch(selectedWaitlistEntryProvider);
    // Beside the list there is always an entry while one is on screen: the one picked, else the first, so the page
    // never stands half empty and an entry that left the list is not kept open.
    final shown = !wide || visible == null || visible.isEmpty
        ? null
        : (visible.where((e) => e.id == selected).firstOrNull ?? waitlistByDay(visible).first.entries.first);
    final pane = _ListPane(search: _search, onClearSearch: _clearSearch, onOpen: _open, selectedId: shown?.id);
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: wide
          ? SafeArea(
              bottom: false,
              child: MasterDetail(
                list: pane,
                emptyIcon: AppIcons.clock,
                emptyText: 'כאן ייפתח מי שתבחרו מהרשימה',
                detail: shown == null
                    ? null
                    : SingleChildScrollView(
                        key: ValueKey(shown.id),
                        padding: const EdgeInsets.all(Space.xl),
                        child: Align(
                          alignment: AlignmentDirectional.topStart,
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 720),
                            child: WaitlistEntryView(entry: shown, page: context, inPane: true),
                          ),
                        ),
                      ),
              ),
            )
          : pane,
    );
  }
}

class _ListPane extends ConsumerWidget {
  const _ListPane({required this.search, required this.onClearSearch, required this.onOpen, required this.selectedId});

  final TextEditingController search;
  final VoidCallback onClearSearch;
  final ValueChanged<WaitlistEntry> onOpen;
  final String? selectedId;

  Future<void> _pickArtist(BuildContext context, WidgetRef ref, List<(String, String)> artists) async {
    const everyone = '';
    final picked = await showAppOptionsSheet<String>(
      context,
      title: 'מקעקע/ת',
      options: [const AppOption(everyone, 'כל המקעקעים'), for (final a in artists) AppOption(a.$2, a.$1)],
      selected: ref.read(waitlistArtistProvider) ?? everyone,
    );
    if (picked != null) ref.read(waitlistArtistProvider.notifier).set(picked == everyone ? null : picked);
  }

  /// The computer shows no chips: the artist is one dropdown above the list.
  Widget _artistFilter(WidgetRef ref, String? artist, List<(String, String)> artists) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, 0),
    child: AppDropdown<String>(value: artist, noneLabel: 'כל המקעקעים', options: artists, onChanged: ref.read(waitlistArtistProvider.notifier).set),
  );

  /// On a computer the list is cut into pages that fit the window. A day may go on in the next page, under its heading.
  Widget _pages(
    List<WaitlistDayGroup> days,
    DateTime now,
    List<AppMenuEntry> Function(WaitlistEntry) menuOf, {
    required PagedListPosition position,
    required Object resetKey,
    required Widget? header,
  }) {
    // Every row of the list by its day and its place in the day.
    final rows = [
      for (final day in days)
        for (var i = 0; i < day.entries.length; i++) (day, i),
    ];
    return PagedList.table(
      count: rows.length,
      header: header,
      padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.sm),
      position: position,
      resetKey: resetKey,
      // A row that opens a day or a page brings the heading; any other has a hairline above it.
      extentOf: (i, first) => WaitlistDaySection.rowExtent + (first || rows[i].$2 == 0 ? WaitlistDaySection.headingExtent : 1),
      pageBuilder: (context, start, end) {
        final sections = <Widget>[];
        for (var i = start; i < end;) {
          final (day, from) = rows[i];
          final to = (from + end - i).clamp(0, day.entries.length);
          sections.add(
            WaitlistDaySection(
              key: ValueKey(day.day),
              group: day,
              from: from,
              to: to,
              now: now,
              onOpen: onOpen,
              menuOf: menuOf,
              selectedId: selectedId,
            ),
          );
          i += to - from;
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: sections);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(waitlistProvider);
    final visible = ref.watch(visibleWaitlistProvider);
    final filter = ref.watch(waitlistFilterProvider);
    final query = ref.watch(waitlistQueryProvider);
    final artist = ref.watch(waitlistArtistProvider);
    final artists = ref.watch(waitlistArtistsProvider);
    final wide = AppMotion.isWide(context);
    final all = list.value;
    // A filter by artist is offered when people wait for more than one.
    final byArtist = artists.length > 1 || artist != null;

    List<AppMenuEntry> menuOf(WaitlistEntry e) => [
      AppMenuEntry(label: 'פתיחה', icon: AppIcons.clock, onSelected: () => onOpen(e)),
      if (e.conversationId != null)
        AppMenuEntry(label: 'פתיחת השיחה', icon: AppIcons.chat, onSelected: () => AppLinks.chat(context, e.conversationId!)),
      AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () => AppLinks.customer(context, e.customerId)),
      if (e.customerPhone != null)
        AppMenuEntry(
          label: 'העתקת הטלפון',
          icon: AppIcons.copy,
          onSelected: () => copyText(context, phoneDisplay(e.customerPhone!), done: 'הטלפון הועתק'),
        ),
    ];

    Widget body;
    if (all == null && list.hasError) {
      final network = list.error is AppError && (list.error as AppError).code == AppError.network.code;
      body = Center(
        child: AppEmptyState(
          icon: AppIcons.alertCircle,
          title: 'לא הצלחנו לטעון את רשימת ההמתנה',
          description: network ? 'אין חיבור לשרת. בדקו את החיבור ונסו שוב.' : 'יש בעיה בחיבור לשרת. נסו שוב.',
          actionLabel: 'ניסיון חוזר',
          onAction: () => ref.invalidate(waitlistProvider),
        ),
      );
    } else if (all == null || visible == null) {
      body = ListView(physics: const NeverScrollableScrollPhysics(), children: [for (var i = 0; i < 5; i++) const ListRowSkeleton()]);
    } else if (visible.isEmpty) {
      final AppEmptyState message;
      if (all.isEmpty) {
        message = const AppEmptyState(
          icon: AppIcons.clock,
          title: 'אין אף אחד ברשימת ההמתנה',
          description: 'כשלקוח יבקש להיכנס לרשימה, הוא יופיע כאן לפי היום שהוא מחכה לו.',
        );
      } else if (query.trim().isNotEmpty) {
        message = AppEmptyState(
          icon: AppIcons.search,
          title: 'לא נמצאו תוצאות',
          description: 'נסו שם, טלפון, מקעקע או תאריך אחרים.',
          actionLabel: 'ניקוי החיפוש',
          onAction: onClearSearch,
        );
      } else {
        message = AppEmptyState(
          icon: AppIcons.filter,
          title: 'אין מי שמתאים לסינון',
          description: 'נסו סינון אחר.',
          actionLabel: 'הצגת הכול',
          onAction: () {
            ref.read(waitlistFilterProvider.notifier).set(WaitlistFilter.all);
            ref.read(waitlistArtistProvider.notifier).set(null);
          },
        );
      }
      // Still a list, so pulling down reloads an empty page too.
      body = AppRefresh(
        onRefresh: ref.read(waitlistProvider.notifier).refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [SliverFillRemaining(hasScrollBody: false, child: Center(child: message))],
        ),
      );
    } else {
      final now = DateTime.now();
      final days = waitlistByDay(visible);
      if (wide) {
        body = _pages(
          days,
          now,
          menuOf,
          position: ref.read(listOffsetProvider(Paths.waitlist)).page,
          resetKey: (query, filter, artist),
          header: byArtist ? _artistFilter(ref, artist, artists) : null,
        );
      } else {
        body = AppRefresh(
          onRefresh: ref.read(waitlistProvider.notifier).refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.xl + MediaQuery.paddingOf(context).bottom),
            children: [
              for (final day in days)
                WaitlistDaySection(key: ValueKey(day.day), group: day, now: now, onOpen: onOpen, menuOf: menuOf, selectedId: selectedId),
            ],
          ),
        );
      }
    }

    return Column(
      children: [
        AppTopBar(
          onBack: moreBack(context),
          title: 'רשימת המתנה',
          index: filter.index,
          onChanged: (i) => ref.read(waitlistFilterProvider.notifier).set(WaitlistFilter.values[i]),
          tabs: [for (final f in WaitlistFilter.values) AppTabData(f.label)],
          search: TopBarSearch(
            hint: 'חיפוש לפי שם, טלפון, מקעקע או תאריך',
            controller: search,
            onChanged: ref.read(waitlistQueryProvider.notifier).set,
          ),
          actions: [
            if (!wide && byArtist)
              AppIconButton(
                icon: AppIcons.filter,
                onPressed: () => _pickArtist(context, ref, artists),
                semanticLabel: 'סינון לפי מקעקע/ת',
                badge: artist != null,
              ),
          ],
        ),
        Expanded(child: UnderTopBar(child: body)),
      ],
    );
  }
}
