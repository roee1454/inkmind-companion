import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart' show hhmm;
import '../../chats/logic/chat_format.dart' show initialsOf;
import '../../customers/logic/customer_format.dart' show phoneDisplay;
import '../../customers/widgets/blacklist_widgets.dart' show CustomerAvatar;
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
      AppToast.show(context, e is AppError ? e.message : AppError.unexpected.message, tone: FeedbackTone.danger);
      return;
    }
    if (page.mounted) AppToast.show(page, '$name כבר לא ברשימת ההמתנה');
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final e = _e;
    final phone = e.customerPhone == null ? null : phoneDisplay(e.customerPhone!);
    final offer = e.offered ? e.offeredStart?.toLocal() : null;
    // Someone who waits for an exact time is offered that time: said once, as the offer.
    final sameAsWanted = offer != null && e.window == null && offer == e.wantedStart?.toLocal();
    final leaveSheet = !widget.inPane;
    // The day the calendar opens on: the place offered now, else the day waited for.
    final day = offer ?? waitlistDay(e);
    final appointment = e.currentAppointmentStart?.toLocal();

    final header = Row(
      children: [
        CustomerAvatar(customerId: e.customerId, initials: e.customerName == null ? null : initialsOf(_name), size: AvatarSize.large),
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
                  Text(_name, style: (widget.inPane ? AppText.titleSmall : AppText.titleMedium).copyWith(color: c.textPrimary)),
                  e.offered ? const StatusBadge(label: 'הוצע מקום', tone: StatusTone.warning) : const StatusBadge(label: 'ממתין/ה'),
                ],
              ),
              if (phone != null) ...[
                const SizedBox(height: Space.xs),
                Pressable(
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
                ),
              ],
            ],
          ),
        ),
        if (widget.inPane) ...[
          const SizedBox(width: Space.md),
          AppButton(label: 'הוצאה מהרשימה', style: AppButtonStyle.tertiary, size: AppButtonSize.small, loading: _removing, onPressed: _remove),
          if (e.conversationId != null) ...[
            const SizedBox(width: Space.sm),
            AppButton(label: 'שיחה', icon: AppIcons.chat, size: AppButtonSize.small, onPressed: () => AppLinks.chat(context, e.conversationId!)),
          ],
        ],
      ],
    );

    final artist = e.artistName;
    final facts = _Rows([
      if (!sameAsWanted) KeyValueRow(label: 'מתי', value: waitlistWhen(e)),
      if (offer != null) KeyValueRow(label: 'הוצע', value: '${waitlistDate(offer)} · ${hhmm(offer)}'),
      if (artist == null || e.artistId == null)
        KeyValueRow(label: 'מקעקע/ת', value: artist ?? 'כל מקעקע')
      else
        KeyValueRow(
          label: 'מקעקע/ת',
          valueWidget: AppLinkText(artist, style: AppText.labelLarge, onTap: () => AppLinks.member(context, e.artistId!, leaveSheet: leaveSheet)),
        ),
      KeyValueRow(label: 'ברשימה מאז', value: waitlistSince(e.joinedAt)),
    ]);

    final related = AppLinkList(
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        header,
        const SizedBox(height: Space.lg),
        SettingsCard(padding: const EdgeInsets.symmetric(horizontal: Space.lg), child: facts),
        const SizedBox(height: Space.md),
        related,
        if (!widget.inPane) ...[
          const SizedBox(height: Space.md),
          AppButton(label: 'הוצאה מהרשימה', style: AppButtonStyle.tertiary, expand: true, loading: _removing, onPressed: _remove),
        ],
      ],
    );
  }
}

/// Rows with a hairline between them.
class _Rows extends StatelessWidget {
  const _Rows(this.rows);
  final List<Widget> rows;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (i, row) in rows.indexed) ...[if (i > 0) Container(height: 1, color: context.colors.borderDefault), row],
    ],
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
