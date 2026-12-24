import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show hhmm;
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart' show BlacklistBadge, CustomerAvatar;
import '../../settings/widgets/settings_frame.dart' show SettingsCard;
import '../data/waitlist_models.dart';
import '../logic/waitlist_format.dart';
import '../state/waitlist_state.dart';

/// One entry of the waitlist with everything it relates to: three facts, a link to each related record, and taking
/// the person off the list. Beside the list on a computer ([inPane]), and in a sheet on a phone.
class WaitlistEntryView extends ConsumerStatefulWidget {
  const WaitlistEntryView({super.key, required this.entry, required this.page, this.inPane = false});

  final WaitlistEntry entry;
  final bool inPane;

  /// The waitlist page. It outlives this view, so the word that an entry was taken off is said there, after the entry
  /// and this view are gone.
  final BuildContext page;

  @override
  ConsumerState<WaitlistEntryView> createState() => _WaitlistEntryViewState();
}

class _WaitlistEntryViewState extends ConsumerState<WaitlistEntryView> {
  bool _removing = false;

  static const _movedOn = {'waitlist_entry_not_found', 'waitlist_entry_not_waiting'};

  WaitlistEntry get _e => widget.entry;
  String get _name => _e.customerName ?? 'לקוח ללא שם';

  Future<void> _remove() async {
    final sure = await showAppDialog(
      context,
      title: 'להוציא את $_name מהרשימה?',
      body: _e.offered ? 'לא תישלח על כך הודעה ללקוח. המקום שהוצע יעבור לבא בתור.' : 'לא תישלח על כך הודעה ללקוח.',
      confirmLabel: 'הוצאה',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !mounted) return;
    final name = _name;
    final page = widget.page;
    setState(() => _removing = true);
    try {
      await ref.read(waitlistProvider.notifier).remove(_e.id);
    } catch (e) {
      if (!mounted) return;
      setState(() => _removing = false);
      // Somebody else took them off, or gave them the place, meanwhile: beside the list the page shows what is true now.
      if (widget.inPane && e is AppError && _movedOn.contains(e.code)) {
        if (page.mounted) AppToast.show(page, e.message, tone: FeedbackTone.danger);
        await ref.read(waitlistProvider.notifier).refresh();
        return;
      }
      AppToast.show(context, e is AppError ? e.message : AppError.unexpected.message, tone: FeedbackTone.danger);
      return;
    }
    if (page.mounted) AppToast.show(page, '$name כבר לא ברשימת ההמתנה');
  }

  @override
  Widget build(BuildContext context) => widget.inPane ? _desk(context) : _sheet(context);

  /// The three facts: when, with whom, since when. A place that was offered is a line of its own.
  List<(String, String, VoidCallback?)> _facts(BuildContext context) {
    final e = _e;
    final offer = _offer;
    // Someone who waits for an exact time is offered that time: said once, as the offer.
    final sameAsWanted = offer != null && e.window == null && offer == e.wantedStart?.toLocal();
    final artistId = e.artistId;
    return [
      if (!sameAsWanted) ('מתי', waitlistWhen(e), null),
      if (offer != null) ('הוצע', '${waitlistDate(offer)} · ${hhmm(offer)}', null),
      (
        'מקעקע/ת',
        e.artistName ?? 'כל מקעקע',
        e.artistName == null || artistId == null ? null : () => AppLinks.member(context, artistId, leaveSheet: !widget.inPane),
      ),
      ('ברשימה מאז', waitlistSince(e.joinedAt), null),
    ];
  }

  DateTime? get _offer => _e.offered ? _e.offeredStart?.toLocal() : null;

  Widget _related(BuildContext context) {
    final e = _e;
    final leaveSheet = !widget.inPane;
    // The day the calendar opens on: the place offered now, else the day waited for.
    final day = _offer ?? waitlistDay(e);
    final appointment = e.currentAppointmentStart?.toLocal();
    return AppLinkList(
      rows: [
        // Beside the list the conversation is the button at the top.
        if (e.conversationId != null && !widget.inPane)
          AppLinkRow(icon: AppIcons.chat, value: 'שיחה', onTap: () => AppLinks.chat(context, e.conversationId!, leaveSheet: leaveSheet)),
        AppLinkRow(icon: AppIcons.user, value: 'לקוח', onTap: () => AppLinks.customer(context, e.customerId, leaveSheet: leaveSheet)),
        if (e.currentAppointmentId != null)
          AppLinkRow(
            icon: AppIcons.calendar,
            value: appointment == null ? 'התור' : 'התור ב־${appointment.day}.${appointment.month}',
            onTap: () => AppLinks.appointment(context, e.currentAppointmentId!, leaveSheet: leaveSheet),
          ),
        if (e.projectId != null)
          AppLinkRow(icon: AppIcons.folder, value: e.projectTitle ?? 'הפרויקט', onTap: () => AppLinks.project(context, e.projectId!, leaveSheet: leaveSheet)),
        if (day != null)
          AppLinkRow(
            icon: AppIcons.clock,
            value: 'היומן ב־${day.day}.${day.month}',
            onTap: () => AppLinks.calendarDay(context, day, staffId: e.artistId, leaveSheet: leaveSheet),
          ),
      ],
    );
  }

  Widget _avatar() => CustomerAvatar(customerId: _e.customerId, initials: _e.customerName == null ? null : initialsOf(_name), size: AvatarSize.large);

  /// The phone number, which copies itself. Null when there is none.
  Widget? _phone(BuildContext context) {
    if (_e.customerPhone == null) return null;
    final c = context.colors;
    final phone = phoneDisplay(_e.customerPhone!);
    return Pressable(
      onTap: () => copyText(context, phone, done: 'הטלפון הועתק'),
      borderRadius: Radii.sm,
      semanticLabel: 'העתקת הטלפון',
      builder: (_, _) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(phone, textDirection: TextDirection.ltr, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
          const SizedBox(width: Space.sm),
          AppGlyphIcon(AppIcons.copy, size: 16, color: c.iconSecondary),
        ],
      ),
    );
  }

  Widget _desk(BuildContext context) {
    final conversationId = _e.conversationId;
    final remove = AppButton(label: 'הוצאה מהרשימה', style: AppButtonStyle.tertiary, size: AppButtonSize.small, loading: _removing, onPressed: _remove);
    final chat = conversationId == null
        ? null
        : AppButton(label: 'שיחה', icon: AppIcons.chat, size: AppButtonSize.small, onPressed: () => AppLinks.chat(context, conversationId));
    final marked = ref.watch(blacklistOfProvider(_e.customerId)) != null;
    return _PaneLayout(
      header: (narrow) => RecordHeader(
        leading: _avatar(),
        title: _name,
        titleLines: 4,
        badgesWrap: true,
        badges: [
          _e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning, dot: false) : const StatusBadge(label: 'ממתין/ה', dot: false),
          if (marked) const BlacklistBadge(),
        ],
        details: [?_phone(context)],
        // The filled button stands at the edge: the card's far one, or the reading one in a row of their own.
        actions: narrow ? [?chat, remove] : [remove, ?chat],
      ),
      facts: _DeskFacts(_facts(context)),
      related: _related(context),
    );
  }

  Widget _sheet(BuildContext context) {
    final c = context.colors;
    final e = _e;
    final phone = _phone(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            _avatar(),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: Space.sm,
                    runSpacing: Space.xs,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(_name, style: AppText.titleMedium.copyWith(color: c.textPrimary)),
                      e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning) : const StatusBadge(label: 'ממתין/ה'),
                    ],
                  ),
                  if (phone != null) ...[const SizedBox(height: Space.xs), phone],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: Space.lg),
        SettingsCard(
          padding: const EdgeInsets.symmetric(horizontal: Space.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final (i, (label, value, onTap)) in _facts(context).indexed) ...[
                if (i > 0) Container(height: 1, color: c.borderDefault),
                if (onTap == null) KeyValueRow(label: label, value: value) else KeyValueRow(label: label, valueWidget: AppLinkText(value, style: AppText.labelLarge, onTap: onTap)),
              ],
            ],
          ),
        ),
        const SizedBox(height: Space.md),
        _related(context),
        const SizedBox(height: Space.md),
        AppButton(label: 'הוצאה מהרשימה', style: AppButtonStyle.tertiary, expand: true, loading: _removing, onPressed: _remove),
      ],
    );
  }
}

/// The open person's card on a computer: the head stays while what is under it scrolls, and the links stand beside the
/// facts while both have room for their words.
class _PaneLayout extends StatelessWidget {
  const _PaneLayout({required this.header, required this.facts, required this.related});

  /// The head, told whether the card is too narrow for its buttons beside the name.
  final Widget Function(bool narrow) header;
  final Widget facts;
  final Widget related;

  static const double _links = 264;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final narrow = box.maxWidth - 2 * Space.xl < RecordHeader.stacksUnder;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(Space.xl, 20, Space.xl, 14), child: header(narrow)),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(Space.xl, 0, Space.xl, Space.xl),
              child: narrow
                  ? Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: 20, children: [facts, related])
                  : Align(
                      alignment: AlignmentDirectional.topStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 820),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: Space.xxl,
                          children: [Expanded(child: facts), SizedBox(width: _links, child: related)],
                        ),
                      ),
                    ),
            ),
          ),
        ],
      );
    },
  );
}

/// What a fact is and the fact right after it, all of them starting on one line. As high as the links beside them.
class _DeskFacts extends StatelessWidget {
  const _DeskFacts(this.facts);
  final List<(String, String, VoidCallback?)> facts;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget cell(Widget child) => ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Align(alignment: AlignmentDirectional.centerStart, heightFactor: 1, child: child),
    );
    return Table(
      columnWidths: const {0: IntrinsicColumnWidth(), 1: FlexColumnWidth()},
      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
      children: [
        for (final (i, (label, value, onTap)) in facts.indexed)
          TableRow(
            decoration: i == facts.length - 1 ? null : BoxDecoration(border: Border(bottom: BorderSide(color: c.borderHair))),
            children: [
              cell(
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: Space.xl),
                  child: Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                ),
              ),
              cell(
                onTap == null
                    // A line that wraps does not cut the hours in two.
                    ? Text(value.replaceAll(' עד ', '\u00A0עד\u00A0'), style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.5))
                    : AppLinkText(value, style: AppText.labelLarge, maxLines: 2, onTap: onTap),
              ),
            ],
          ),
      ],
    );
  }
}

/// The open person's card while the list loads.
class WaitlistEntrySkeleton extends StatelessWidget {
  const WaitlistEntrySkeleton({super.key});

  static Widget _lines(List<double> widths) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      for (final w in widths) SizedBox(height: 56, child: Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, child: AppSkeleton.line(width: w))),
    ],
  );

  @override
  Widget build(BuildContext context) => _PaneLayout(
    header: (_) => const Row(
      spacing: Space.lg,
      children: [
        AppSkeleton.circle(size: 56),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [AppSkeleton(width: 160, height: 22), AppSkeleton.line(width: 110)],
          ),
        ),
      ],
    ),
    facts: _lines(const [220, 170, 130]),
    related: _lines(const [140, 180, 150]),
  );
}

/// The entry in a sheet, on a phone.
Future<void> showWaitlistEntrySheet(BuildContext context, String entryId) =>
    showAppSheet<void>(context, body: _EntrySheet(entryId: entryId, page: context));

class _EntrySheet extends ConsumerStatefulWidget {
  const _EntrySheet({required this.entryId, required this.page});
  final String entryId;
  final BuildContext page;

  @override
  ConsumerState<_EntrySheet> createState() => _EntrySheetState();
}

class _EntrySheetState extends ConsumerState<_EntrySheet> {
  bool _closing = false;

  @override
  Widget build(BuildContext context) {
    final entry = ref.watch(waitlistProvider).value?.where((e) => e.id == widget.entryId).firstOrNull;
    if (entry == null) {
      // The entry left the list, taken off here or by someone else meanwhile: the sheet has nothing left to show.
      if (!_closing) {
        _closing = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).pop();
        });
      }
      return const SizedBox(height: Space.xl);
    }
    return WaitlistEntryView(entry: entry, page: widget.page);
  }
}
