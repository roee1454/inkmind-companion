import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/modals/blacklist_modals.dart' show offerBlacklistAfterNoShow;
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../data/calendar_models.dart';
import '../data/calendar_repository.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../../payments/logic/closing_sums.dart';
import '../../projects/data/project_models.dart' show ProjectFinance;
import '../../projects/logic/booking_logic.dart' show bookSessionLabel, canBookFirstSession, canSendEstimate, nextStepOf, sessionsDone;
import '../../projects/modals/project_booking_sheet.dart' show LastSessionClosedOffer, SessionClosedFollowUp, showProjectBooking;
import '../../projects/modals/project_estimate_sheet.dart' show sendEstimateLabel, showProjectEstimate;
import '../../projects/state/projects_state.dart' show projectActionsProvider, projectDetailProvider, projectFinanceProvider, projectTitlesProvider;
import '../state/calendar_state.dart';
import '../widgets/calendar_widgets.dart';
import 'appointment_edit_sheet.dart';
import 'artist_move_sheet.dart';
import 'calendar_sheet_frame.dart';

/// Sheets and dialogs of the calendar. Each maps to one thing the server can do with an appointment:
/// details and status (PATCH /appointments/:id), close a session (POST /appointments/:id/close-session),
/// move (PATCH startTime), new (POST /appointments), time blocks (POST/DELETE /time-blocks), retry Google sync.
/// Handing an appointment to another artist is `artist_move_sheet.dart`; its length, price and description are
/// `appointment_edit_sheet.dart`.

String _error(Object e) => e is AppError ? e.message : AppError.unexpected.message;

CalendarDataController _ctl(WidgetRef ref) => ref.read(calendarDataProvider.notifier);

Future<void> showAppointmentDetails(BuildContext context, String id) => showCalSheet<void>(context, AppointmentDetailsSheet(id: id), dialogWidth: 820);

/// Asks before an appointment is cancelled: the customer hears of it, and the time may go to somebody else.
Future<bool> confirmCancelAppointment(BuildContext context, Appointment a) async =>
    await showAppDialog(
      context,
      title: 'לבטל את התור?',
      subtitle: '${a.clientName} · ${shortDate(a.day)}, ${a.startText}',
      body: 'המועד יתפנה ביומן וביומן גוגל. אפשר לשחזר את התור אחר כך.',
      confirmLabel: 'ביטול התור',
      cancelLabel: 'חזרה',
      destructive: true,
    ) ==
    true;

/// A sheet whose appointment is not here: still on its way from the server (one the calendar has not loaded), or gone.
class _Missing extends StatelessWidget {
  const _Missing({required this.title, required this.loading});
  final String title;
  final bool loading;

  @override
  Widget build(BuildContext context) => CalSheetFrame(
    title: title,
    body: loading
        ? const AppLoading.part(height: 200)
        : !context.onDesk
        ? const Text('התור לא נמצא.')
        : const Center(child: AppEmptyState(small: true, icon: AppIcons.calendar, title: 'התור לא נמצא', description: '')),
  );
}

// ───────────── Details ─────────────

class AppointmentDetailsSheet extends ConsumerStatefulWidget {
  const AppointmentDetailsSheet({super.key, required this.id});
  final String id;
  @override
  ConsumerState<AppointmentDetailsSheet> createState() => _DetailsState();
}

class _DetailsState extends ConsumerState<AppointmentDetailsSheet> {
  bool _busy = false;
  String? _problem;

  Future<void> _run(Future<void> Function() job, {String? done}) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await job();
      if (mounted && done != null) AppToast.show(context, done);
    } catch (e) {
      if (mounted) setState(() => _problem = _error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(Widget sheet) => showCalSheet<void>(context, sheet);

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(anyAppointmentProvider(widget.id));
    final a = found.value;
    if (a == null) return _Missing(title: 'פרטי התור', loading: found.isLoading);
    final c = context.colors;
    final ctl = _ctl(ref);
    // Handing it over needs someone to hand it to.
    final otherArtists = (ref.watch(calendarDataProvider).value?.staff ?? const <CalStaff>[]).any((s) => s.id != a.staffId);
    void openChat() => AppLinks.chat(context, a.chatId!, leaveSheet: true);

    final desk = context.onDesk;
    Widget? primary;
    String primaryLabel = '';
    VoidCallback? onPrimary;
    String? secondaryLabel;
    VoidCallback? onSecondary;
    void move() => _open(RescheduleSheet(id: a.id));
    // The tattoo that follows a consultation is booked in the same project, straight from here.
    final follows = a.kind == ApptKind.consultation && a.projectId != null && (a.isOpen || a.status == ApptStatus.completed);
    final project = follows ? ref.watch(projectDetailProvider(a.projectId!)).value : null;
    final bookFirst = project == null || !canBookFirstSession(project) ? null : () => unawaited(showProjectBooking(context, project));
    // After the consultation the estimate comes first and the bot finds the time; once it was sent, booking by hand does.
    final estimate = project == null || a.isOpen || !canSendEstimate(project, hasChat: a.chatId != null) ? null : () => unawaited(showProjectEstimate(context, project));
    final estimateFirst = estimate != null && project!.stage == 'consultation_done';
    switch (a.status) {
      case ApptStatus.pending:
        primaryLabel = 'אישור התור';
        onPrimary = () => _run(() async => ctl.setStatus(a, ApptStatus.confirmed).then((_) {}), done: 'התור אושר');
        secondaryLabel = 'העברת מועד';
        onSecondary = move;
      case ApptStatus.confirmed:
        if (a.kind.billable) {
          primaryLabel = 'סגירת סשן';
          onPrimary = () => _open(CloseSessionSheet(id: a.id));
        } else {
          primaryLabel = 'סימון כהושלם';
          onPrimary = () => _run(() async => ctl.setStatus(a, ApptStatus.completed).then((_) {}), done: 'התור סומן כהושלם');
        }
        secondaryLabel = 'העברת מועד';
        onSecondary = move;
      case ApptStatus.completed when bookFirst != null && estimateFirst:
        primaryLabel = sendEstimateLabel;
        onPrimary = estimate;
        secondaryLabel = bookSessionLabel(1);
        onSecondary = bookFirst;
      case ApptStatus.completed when bookFirst != null:
        primaryLabel = bookSessionLabel(1);
        onPrimary = bookFirst;
        if (a.chatId != null) {
          secondaryLabel = 'פתיחת שיחה';
          onSecondary = openChat;
        }
      case ApptStatus.completed:
        primaryLabel = 'פתיחת שיחה';
        onPrimary = a.chatId == null ? null : openChat;
      case ApptStatus.noShow:
        primaryLabel = 'החזרה לאושר';
        onPrimary = () => _run(() async => ctl.setStatus(a, ApptStatus.confirmed).then((_) {}), done: 'התור הוחזר לאושר');
      case ApptStatus.cancelled:
        primaryLabel = 'שחזור התור';
        onPrimary = () => _run(() async => ctl.setStatus(a, ApptStatus.pending).then((_) {}), done: 'התור שוחזר וממתין לאישור');
    }
    Future<void> cancel() async {
      if (await confirmCancelAppointment(context, a) && mounted) await _run(() async => ctl.setStatus(a, ApptStatus.cancelled).then((_) {}), done: 'התור בוטל');
    }

    primary = desk
        ? Row(children: [
            AppButton(label: primaryLabel, onPressed: _busy ? null : onPrimary),
            if (secondaryLabel != null) ...[
              const SizedBox(width: Space.sm),
              AppButton(label: secondaryLabel, style: AppButtonStyle.secondary, onPressed: _busy ? null : onSecondary),
            ],
            const Spacer(),
            if (a.isOpen) AppButton(label: 'ביטול התור', style: AppButtonStyle.dangerSubtle, onPressed: _busy ? null : cancel),
          ])
        : SheetActions(primaryLabel: primaryLabel, onPrimary: _busy ? null : onPrimary, secondaryLabel: secondaryLabel, onSecondary: _busy ? null : onSecondary);

    final projectTitle = a.projectId == null ? null : ref.watch(projectTitlesProvider)[a.projectId];
    final price = a.finalPrice != null && a.finalPrice! > 0
        ? AmountDisplay(a.finalPrice!, size: AmountSize.small)
        : a.chargeWaived || a.finalPrice == 0
        ? const StatusBadge(label: 'ללא חיוב', dot: false)
        : Text(
            a.priceMin == null
                ? 'טרם נקבע'
                : !desk
                ? ltrRange('${shekel(a.priceMin!)} – ${shekel(a.priceMax ?? a.priceMin!)}')
                : (a.priceMax ?? a.priceMin) == a.priceMin
                ? shekel(a.priceMin!)
                : '${shekel(a.priceMin!)} עד ${shekel(a.priceMax!)}',
            style: AppText.labelLarge.copyWith(color: c.textPrimary),
          );
    final rows = <Widget>[
      KeyValueRow(label: 'תאריך', value: longDate(a.day)),
      KeyValueRow(label: 'שעה', value: desk ? a.wordsRange : a.range),
      KeyValueRow(label: 'משך', value: duration(a.minutes)),
      KeyValueRow(label: 'מקעקע/ת', value: a.artist),
      KeyValueRow(label: 'מחיר', valueWidget: price),
      if (a.deposit != null)
        KeyValueRow(label: 'מקדמה', valueWidget: StatusBadge(label: '${a.hasDeposit ? 'שולמה' : 'ממתינה'} · ${shekel(a.deposit!)}', tone: a.hasDeposit ? StatusTone.success : StatusTone.warning, dot: false)),
      if (a.kind.billable) KeyValueRow(label: 'הצהרת בריאות', valueWidget: StatusBadge(label: a.healthSigned ? 'נחתמה' : 'לא נחתמה', tone: a.healthSigned ? StatusTone.success : StatusTone.warning, dot: false)),
      if (a.sync != null)
        KeyValueRow(
          label: 'יומן גוגל',
          valueWidget: switch (a.sync!) {
            GoogleSync.synced => const StatusBadge(label: 'מסונכרן', tone: StatusTone.success, dot: false),
            GoogleSync.pending => const StatusBadge(label: 'ממתין לסנכרון', dot: false),
            GoogleSync.pushFailed => const StatusBadge(label: 'הסנכרון נכשל', tone: StatusTone.danger, dot: false),
          },
        ),
      if (projectTitle != null)
        _ProjectRow(
          text: projectTitle,
          onTap: () => AppLinks.project(context, a.projectId!, leaveSheet: true),
        ),
      if (a.position != null) KeyValueRow(label: projectTitle == null ? 'פרויקט' : 'מיקום בפרויקט', value: a.position),
      KeyValueRow(label: 'נקבע על ידי', value: a.fromBot ? 'הבוט' : 'הצוות'),
      if (a.clientPhone != null)
        KeyValueRow(label: 'טלפון', valueWidget: Directionality(textDirection: TextDirection.ltr, child: Text(a.clientPhone!, style: AppText.labelLarge.copyWith(color: c.textPrimary)))),
    ];

    final notices = <Widget>[
      if (_problem != null) ...[AppBanner(message: _problem!, tone: FeedbackTone.danger), const SizedBox(height: Space.md)],
      BlacklistNotice(customerId: a.customerId, customerName: a.clientName, padding: const EdgeInsets.only(bottom: Space.md)),
      if (a.isException) ...[const AppBanner(message: 'התור נקבע בכוונה מחוץ לשעות העבודה או ביום סגור (חריגה).', tone: FeedbackTone.warning), const SizedBox(height: Space.md)],
      if (a.sync == GoogleSync.pushFailed) ...[const AppBanner(message: 'התור לא עודכן ביומן גוגל של האמן. אפשר לנסות שוב.', tone: FeedbackTone.danger), const SizedBox(height: Space.md)],
    ];
    // The ways on from here; the ones that change the appointment at the end.
    final ways = <({AppGlyph icon, String title, VoidCallback? onTap, bool chevron})>[
      // Once the consultation is over it is the filled button below.
      if (bookFirst != null && a.isOpen) (icon: AppIcons.calendar, title: bookSessionLabel(1), onTap: bookFirst, chevron: true),
      if (estimate != null && !estimateFirst) (icon: AppIcons.send, title: 'שליחת הערכה חדשה', onTap: estimate, chevron: true),
      if (a.chatId != null) (icon: AppIcons.chat, title: 'פתיחת שיחה עם הלקוח', onTap: openChat, chevron: true),
      (icon: AppIcons.user, title: 'כרטיס הלקוח', onTap: () => AppLinks.customer(context, a.customerId, leaveSheet: true), chevron: true),
      (icon: AppIcons.calendar, title: 'הצגה ביומן', onTap: () => AppLinks.calendarDay(context, a.day, leaveSheet: true), chevron: true),
      if (a.isOpen) (icon: AppIcons.edit, title: 'עריכת פרטי התור', onTap: () => _open(EditAppointmentSheet(appointment: a)), chevron: true),
      (icon: AppIcons.sliders, title: 'שינוי סטטוס', onTap: () => _open(ChangeStatusSheet(id: a.id)), chevron: true),
      if (a.isOpen && otherArtists) (icon: AppIcons.team, title: 'העברה למקעקע אחר', onTap: () => _open(MoveToArtistSheet(id: a.id)), chevron: true),
      if (a.sync == GoogleSync.pushFailed)
        (icon: AppIcons.refresh, title: 'ניסיון סנכרון חוזר ליומן גוגל', onTap: _busy ? null : () => _run(() => ctl.retryGoogleSync(a), done: 'הסנכרון נשלח שוב'), chevron: false),
    ];

    if (desk) {
      return CalSheetFrame(
        title: 'פרטי התור',
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            CustomerAvatar(customerId: a.customerId, initials: a.initials, size: AvatarSize.large),
            const SizedBox(width: 14),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(a.forWhom, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.titleSmall.copyWith(fontSize: 19, color: c.textPrimary))),
                  if (ref.watch(blacklistOfProvider(a.customerId)) != null) ...[const SizedBox(width: Space.sm), const BlacklistBadge()],
                ]),
                Text(a.service, style: context.under.copyWith(color: c.textSecondary)),
              ]),
            ),
            const SizedBox(width: Space.md),
            StatusBadge(label: a.status.label, tone: a.status.tone),
          ]),
          const SizedBox(height: Space.lg),
          ...notices,
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: CalKeyValueCard(rows: rows)),
            const SizedBox(width: 36),
            SizedBox(
              width: 310,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if ((a.style ?? '').isNotEmpty) ...[
                  Text('מה הלקוח ביקש', style: AppText.labelLarge.copyWith(color: c.textBrand)),
                  const SizedBox(height: Space.xs),
                  Text(a.style!, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                  const SizedBox(height: 18),
                ],
                if ((a.notes ?? '').isNotEmpty) ...[
                  Text('הערות', style: AppText.labelLarge.copyWith(color: c.textBrand)),
                  const SizedBox(height: Space.xs),
                  Text(a.notes!, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                  const SizedBox(height: 18),
                ],
                for (final (i, w) in ways.indexed) _Way(icon: w.icon, title: w.title, onTap: w.onTap, chevron: w.chevron, divider: i < ways.length - 1),
              ]),
            ),
          ]),
        ]),
        footer: primary,
      );
    }

    return CalSheetFrame(
      title: 'פרטי התור',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          CustomerAvatar(customerId: a.customerId, initials: a.initials, size: AvatarSize.large),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.forWhom, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
              Text(a.service, style: context.under.copyWith(color: c.textSecondary)),
            ]),
          ),
          StatusBadge(label: a.status.label, tone: a.status.tone),
        ]),
        const SizedBox(height: Space.lg),
        ...notices,
        CalKeyValueCard(rows: rows),
        if (a.style != null && a.style!.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          const SectionHeader(title: 'מה הלקוח ביקש'),
          Text(a.style!, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        ],
        if (a.notes != null && a.notes!.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          const SectionHeader(title: 'הערות'),
          Text(a.notes!, style: context.under.copyWith(color: c.textSecondary)),
        ],
        const SizedBox(height: Space.lg),
        Container(height: 1, color: c.borderDefault),
        for (final w in ways)
          AppListRow(title: w.title, leading: AppGlyphIcon(w.icon, color: c.iconSecondary), showChevron: w.chevron, onTap: w.onTap),
        if (a.isOpen)
          AppListRow(title: 'ביטול התור', leading: AppGlyphIcon(AppIcons.closures, color: c.textDanger), onTap: _busy ? null : cancel),
      ]),
      footer: primary,
    );
  }
}

/// A way on from an appointment's details, in the computer's dialog.
class _Way extends StatelessWidget {
  const _Way({required this.icon, required this.title, required this.onTap, required this.chevron, required this.divider});
  final AppGlyph icon;
  final String title;
  final VoidCallback? onTap;
  final bool chevron;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(children: [
      Pressable(
        onTap: onTap,
        borderRadius: Radii.md,
        motion: PressMotion.none,
        semanticLabel: title,
        builder: (_, pressed) => Container(
          height: 41,
          padding: const EdgeInsets.symmetric(horizontal: Space.sm),
          decoration: BoxDecoration(color: pressed ? c.bgSubtle : null, borderRadius: Radii.circular(Radii.md)),
          child: Row(children: [
            AppGlyphIcon(icon, size: 20, color: onTap == null ? c.iconDisabled : c.iconPrimary),
            const SizedBox(width: Space.md),
            Expanded(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyMedium.copyWith(fontSize: 15, color: onTap == null ? c.textDisabled : c.textPrimary))),
            if (chevron) AppGlyphIcon(AppIcons.forward, size: 18, color: c.iconSecondary),
          ]),
        ),
      ),
      if (divider) Container(height: 1, color: c.borderHair),
    ]);
  }
}

// ───────────── Status ─────────────

class ChangeStatusSheet extends ConsumerStatefulWidget {
  const ChangeStatusSheet({super.key, required this.id});
  final String id;
  @override
  ConsumerState<ChangeStatusSheet> createState() => _StatusState();
}

class _StatusState extends ConsumerState<ChangeStatusSheet> {
  ApptStatus? _target;
  bool _busy = false;
  String? _problem;

  static String _hint(ApptStatus s) => switch (s) {
    ApptStatus.pending => 'המועד מוחזק עד לאישור',
    ApptStatus.confirmed => 'המועד נשמר ביומן וביומן גוגל',
    ApptStatus.cancelled => 'המועד מתפנה והשינוי נרשם בהיסטוריה',
    ApptStatus.completed => 'התור התקיים',
    ApptStatus.noShow => 'הלקוח לא הגיע',
  };

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(anyAppointmentProvider(widget.id));
    final a = found.value;
    if (a == null) return _Missing(title: 'שינוי סטטוס', loading: found.isLoading);
    final c = context.colors;
    // After a no-show the sheet offers the blacklist, unless the customer is on it: the list is read while the sheet is open.
    final onBlacklist = ref.watch(blacklistOfProvider(a.customerId)) != null;
    final target = _target ?? a.status;
    final needsClose = target == ApptStatus.completed && a.kind.billable && a.status != ApptStatus.completed;
    final desk = context.onDesk;
    final when = '${a.clientName} · ${shortDate(a.day)}, ${a.startText}';
    final options = [a.status, ...a.status.manualTargets];
    String hint(ApptStatus s) => s == ApptStatus.completed && a.kind.billable && a.status != ApptStatus.completed ? 'דרך סגירת סשן עם מחיר סופי או ללא חיוב' : _hint(s);
    return CalSheetFrame(
      title: 'שינוי סטטוס',
      subtitle: desk ? when : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!desk) ...[
          Text(when, style: context.under.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.md),
        ],
        for (final (i, s) in options.indexed)
          if (desk)
            _StatusOption(label: s.label, hint: hint(s), chosen: s == target, current: s == a.status, divider: i < options.length - 1, onTap: () => setState(() => _target = s))
          else
          AppListRow(
            title: s.label,
            // Only the way that is not plain from the name: a session closes with a price.
            subtitle: context.onPhone && hint(s) == _hint(s) ? null : hint(s),
            leading: context.onPhone
                ? Container(width: 12, height: 12, decoration: BoxDecoration(color: statusToneColors(c, s.tone).$2, shape: BoxShape.circle))
                : StatusBadge(label: s.label, tone: s.tone),
            trailing: s == target ? AppGlyphIcon(AppIcons.check, color: c.textBrand) : null,
            onTap: () => setState(() => _target = s),
          ),
        if (a.status == ApptStatus.completed) ...[
          const SizedBox(height: Space.md),
          const AppBanner(message: 'אי אפשר לבטל תור שהסתיים. כדי לתקן, בצעו החזר או קבעו תור חדש.', tone: FeedbackTone.warning),
        ],
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(
        primaryLabel: needsClose ? 'המשך לסגירת סשן' : 'שמירה',
        onPrimary: _busy || target == a.status
            ? null
            : () async {
                if (needsClose) {
                  Navigator.pop(context);
                  await showCalSheet<void>(context, CloseSessionSheet(id: a.id));
                  return;
                }
                setState(() {
                  _busy = true;
                  _problem = null;
                });
                try {
                  await _ctl(ref).setStatus(a, target);
                  if (mounted) {
                    AppToast.show(context, 'הסטטוס עודכן: ${target.label}');
                    // The page under the sheets outlives this one: the offer opens from there.
                    final host = Navigator.of(context).context;
                    final offer = target == ApptStatus.noShow && !onBlacklist;
                    Navigator.pop(context);
                    if (offer && host.mounted) unawaited(offerBlacklistAfterNoShow(host, customerId: a.customerId, customerName: a.clientName));
                  }
                } catch (e) {
                  if (mounted) setState(() => _problem = _error(e));
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              },
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}

/// A status to choose, in the computer's dialog: the one the appointment has now says so.
class _StatusOption extends StatelessWidget {
  const _StatusOption({required this.label, required this.hint, required this.chosen, required this.current, required this.divider, required this.onTap});
  final String label;
  final String hint;
  final bool chosen;
  final bool current;
  final bool divider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(children: [
      Semantics(
        inMutuallyExclusiveGroup: true,
        checked: chosen,
        child: Pressable(
          onTap: onTap,
          borderRadius: Radii.inner,
          motion: PressMotion.none,
          semanticLabel: label,
          builder: (_, pressed) => Container(
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: chosen ? c.bgAccentSubtle : pressed ? c.bgSubtle : null, borderRadius: Radii.circular(Radii.inner)),
            child: Row(children: [
              AppRadio(selected: chosen),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                  Text(hint, style: context.under.copyWith(color: c.textSecondary)),
                ]),
              ),
              if (current) ...[const SizedBox(width: Space.sm), const StatusBadge(label: 'עכשיו', dot: false)],
            ]),
          ),
        ),
      ),
      if (divider) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: Space.sm), color: c.borderHair),
    ]);
  }
}

/// The project this appointment belongs to, as a row of the details: tapping it opens the project.
class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.text, required this.onTap});
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.md,
      semanticLabel: 'פתיחת הפרויקט: $text',
      builder: (_, pressed) => Container(
        color: pressed ? c.bgSubtle : null,
        child: KeyValueRow(
          label: 'פרויקט',
          valueWidget: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textLink))),
              const SizedBox(width: Space.xs),
              AppGlyphIcon(AppIcons.forward, size: Sizes.iconSm, color: c.textLink),
            ],
          ),
        ),
      ),
    );
  }
}

// ───────────── Close session ─────────────

class CloseSessionSheet extends ConsumerStatefulWidget {
  const CloseSessionSheet({super.key, required this.id});
  final String id;
  @override
  ConsumerState<CloseSessionSheet> createState() => _CloseState();
}

class _CloseState extends ConsumerState<CloseSessionSheet> {
  int? _price;
  bool _noCharge = false;
  PayMethod? _method;
  bool _busy = false, _submitted = false;

  /// "This was the project's last session": offer to complete it instead of booking the next.
  bool _last = false;

  /// What replaces the form once the session is closed: the offer to book the next one, or to complete the project.
  Widget? _after;

  /// The project's money as it was when the session was closed: closing it changes the ledger, and the sums must not move.
  ProjectFinance? _closing;
  String? _problem;
  bool _seeded = false;

  /// Counts the prices put in the field from outside it (a preset): each is a new field. Typing must not make one, or the
  /// field would lose the cursor at every digit.
  int _filled = 0;

  /// What to show once [a] is closed: the offer to complete the project (when this was marked the last session), or to book
  /// the next one. Null when there is nothing to offer: not a project session, or something is already booked.
  Future<Widget?> _followUp(Appointment a) async {
    final projectId = a.projectId;
    if (a.kind != ApptKind.session || projectId == null) return null;
    final charged = _noCharge ? null : _price;
    try {
      final detail = await ref.read(projectDetailProvider(projectId).future);
      if (!detail.canManage || detail.closed) return null;
      final number = a.sessionNumber ?? sessionsDone(detail);
      if (_last) return LastSessionClosedOffer(projectId: projectId, number: number, price: charged, done: sessionsDone(detail), estimate: detail.estimatedSessions);
      // Another appointment is already booked, or another session waits to be closed: nothing to ask.
      if (nextStepOf(detail, now: ref.read(calendarClockProvider)()) == null) return null;
      return SessionClosedFollowUp(detail: detail, closed: a, price: charged);
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_after != null) return _after!;
    final found = ref.watch(anyAppointmentProvider(widget.id));
    final a = found.value;
    if (a == null) return _Missing(title: 'סגירת סשן', loading: found.isLoading);
    if (!_seeded) {
      _seeded = true;
      if (a.priceMin != null && a.priceMin == (a.priceMax ?? a.priceMin)) _price = a.priceMin;
    }
    final c = context.colors;
    final projectLine = a.projectLine(ref.watch(projectTitlesProvider)[a.projectId]);
    final isProjectSession = a.kind == ApptKind.session && a.projectId != null;
    final price = _noCharge ? 0 : (_price ?? 0);
    final money = a.projectId == null ? null : ref.watch(projectFinanceProvider(a.projectId!));
    final finance = _closing ?? money?.value;
    // Null until the ledger is here: without it nobody knows what was already paid.
    final sums = finance != null
        ? ClosingSums.of(finance, appointmentId: a.id, price: price, last: _last || !isProjectSession)
        : a.projectId == null
        ? ClosingSums(price: price, prepaid: a.hasDeposit ? (a.deposit ?? 0) : 0)
        : null;
    final balance = sums?.due ?? 0;
    final missing = _submitted && !_noCharge && (_price ?? 0) <= 0;
    final presets = <int>{
      if (a.priceMin != null) a.priceMin!,
      if (a.priceMin != null && a.priceMax != null) ((a.priceMin! + a.priceMax!) ~/ 2),
      if (a.priceMax != null) a.priceMax!,
    }.toList()..sort();
    final shown = presets.length >= 2 ? presets : const [1200, 1500, 1800];
    final methods = <(String, PayMethod?)>[('לא שולם עכשיו', null), for (final m in PayMethod.values) (m.label, m)];

    Future<void> submit() async {
      setState(() => _submitted = true);
      if (!_noCharge && (_price ?? 0) <= 0) return;
      setState(() {
        _busy = true;
        _problem = null;
        _closing = finance;
      });
      try {
        await _ctl(ref).closeSession(a, finalPrice: _price, chargeWaived: _noCharge, method: _noCharge || balance == 0 ? null : _method, paidNow: balance);
        // The project's stage, money and "waiting to be closed" all changed.
        if (mounted) ref.read(projectActionsProvider).sessionClosed();
        if (!mounted) return;
        final follow = await _followUp(a);
        if (!mounted) return;
        if (follow != null) {
          setState(() => _after = follow);
        } else {
          AppToast.show(context, 'הסשן נסגר', done: true);
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _problem = _error(e);
            _closing = null;
          });
        }
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    final desk = context.onDesk;
    final when = '${a.clientName} · ${shortDate(a.day)}, ${a.startText}';
    return CalSheetFrame(
      title: 'סגירת סשן',
      subtitle: desk ? when : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (projectLine != null) Text(projectLine, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        if (!desk) Text(when, style: context.under.copyWith(color: c.textSecondary)),
        if (!desk || projectLine != null) const SizedBox(height: Space.lg),
        AppAmountField(
          key: ValueKey('price-$_filled-$_noCharge'),
          label: 'מחיר סופי',
          value: _noCharge ? null : _price,
          enabled: !_noCharge,
          errorText: missing ? 'צריך להזין מחיר סופי או לסמן ללא חיוב' : null,
          onChanged: (v) => setState(() => _price = v),
        ),
        const SizedBox(height: Space.md),
        if (!desk || !_noCharge) ...[
          AmountPresets(values: shown, selected: _noCharge ? null : _price, onSelected: (v) => setState(() {
            if (_noCharge) return;
            _price = v;
            _filled++;
          })),
          const SizedBox(height: Space.lg),
        ],
        CalSwitchRow(title: 'ללא חיוב', subtitle: 'הסשן ייסגר בלי מחיר סופי', value: _noCharge, onChanged: (v) => setState(() => _noCharge = v)),
        const SizedBox(height: Space.lg),
        if (sums != null)
          _ClosingSumsView(sums: sums)
        else if (money!.hasError)
          AppBanner(
            message: 'לא הצלחנו לבדוק מה כבר שולם.',
            tone: FeedbackTone.danger,
            actionLabel: 'ניסיון חוזר',
            onAction: () => ref.invalidate(projectFinanceProvider(a.projectId!)),
          )
        else
          const AppLoading.part(height: 132),
        if (!_noCharge && !(sums?.covered ?? false)) ...[
          const SizedBox(height: Space.lg),
          CalFieldLabel(balance > 0 ? 'איך שילמו עכשיו ${shekel(balance)}' : 'איך שילמו עכשיו'),
          if (desk)
            AppSegmentedControl(
              fit: true,
              options: [for (final (label, _) in methods) label],
              selectedIndex: methods.indexWhere((m) => m.$2 == _method),
              onChanged: (i) => setState(() => _method = methods[i].$2),
            )
          else
            AppChoice<PayMethod?>(options: methods, value: _method, onChanged: (m) => setState(() => _method = m)),
        ],
        if (isProjectSession) ...[
          const SizedBox(height: Space.lg),
          CalSwitchRow(title: 'הסשן האחרון?', subtitle: 'נציע לסמן את הפרויקט כהושלם', value: _last, onChanged: (v) => setState(() => _last = v)),
        ],
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(primaryLabel: 'סגירת הסשן', onPrimary: _busy || sums == null ? null : submit, secondaryLabel: 'ביטול', onSecondary: () => Navigator.pop(context)),
    );
  }
}

/// The full price, what was already paid, and what is left to collect.
class _ClosingSumsView extends StatelessWidget {
  const _ClosingSumsView({required this.sums});
  final ClosingSums sums;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = [
      ('מחיר סופי', sums.price, AmountStyle.normal),
      (sums.onlyDeposit ? 'מקדמה ששולמה' : 'שולם מראש', sums.prepaid, sums.prepaid > 0 ? AmountStyle.deducted : AmountStyle.normal),
      ('נשאר לתשלום', sums.due, AmountStyle.normal),
    ];
    final notes = [
      if (sums.kept > 0) 'מקדמה של ${shekel(sums.kept)} תקוזז בסשן האחרון.',
      if (sums.unverified > 0) 'מקדמה של ${shekel(sums.unverified)} מחכה לאישור ולא קוזזה.',
      if (sums.inDoubt > 0) 'מקדמה של ${shekel(sums.inDoubt)} מתור שלא התקיים לא קוזזה.',
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (context.onDesk)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md),
          decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
          child: Row(children: [
            for (final (label, value, style) in rows)
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary)),
                  AmountDisplay(value, size: AmountSize.small, style: style),
                ]),
              ),
          ]),
        )
      else
        CalKeyValueCard(rows: [
          for (final (label, value, style) in rows) KeyValueRow(label: label, valueWidget: AmountDisplay(value, size: AmountSize.small, style: style)),
        ]),
      for (final note in notes) ...[
        const SizedBox(height: Space.sm),
        Text(note, style: context.under.copyWith(color: c.textSecondary)),
      ],
    ]);
  }
}

// ───────────── Slots ─────────────

/// Free times of one artist on one day, plus "another time" for a booking outside them. Reports the chosen minute of the day.
class SlotPicker extends ConsumerWidget {
  const SlotPicker({super.key, required this.day, required this.staffId, required this.minutes, required this.selected, required this.onChanged, this.ignoreId, this.data});
  final DateTime day;
  final String? staffId;
  final int minutes;
  final String? ignoreId;
  final int? selected;
  final ValueChanged<int> onChanged;

  /// The calendar to look at when it is not the one on the calendar screen (booking far ahead needs more weeks than it holds).
  final CalendarData? data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final data = this.data ?? ref.watch(calendarDataProvider).value;
    final now = ref.read(calendarClockProvider)();
    final slots = data == null ? const <SlotOption>[] : slotsFor(data, day, staffId, minutes, ignoreId: ignoreId, now: now);
    final closure = data?.closureOn(day);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (slots.isEmpty)
        Text(closure != null ? 'הסטודיו סגור ביום הזה: ${closure.reason}.' : 'אין שעות מוצעות ביום הזה. אפשר לבחור שעה אחרת כחריגה.', style: context.under.copyWith(color: c.textSecondary))
      else ...[
        AppSlotGrid(
          slots: [for (final s in slots) AppSlot(s.text, taken: s.taken)],
          selected: selected == null ? null : minutesToHhmm(selected!),
          columns: context.onDesk ? 5 : 3,
          onSelected: (t) => onChanged(hhmmToMinutes(t)),
        ),
        const SizedBox(height: Space.sm),
        Text('שעות עם קו אינן פנויות', style: context.meta.copyWith(color: c.textTertiary)),
      ],
      const SizedBox(height: Space.md),
      Row(children: [
        Expanded(child: Text('שעה אחרת', style: context.onDesk ? AppText.labelLarge.copyWith(color: c.textPrimary) : AppText.labelMedium.copyWith(color: c.textSecondary))),
        AppTimeField(
          value: TimeOfDay(hour: (selected ?? 14 * 60) ~/ 60, minute: (selected ?? 0) % 60),
          minuteStep: 5,
          onChanged: (t) => onChanged(t.hour * 60 + t.minute),
        ),
      ]),
    ]);
  }
}

/// Warning plus the switch that allows booking anyway. Null reason = nothing to show.
class ConflictNotice extends StatelessWidget {
  const ConflictNotice({super.key, required this.reason, required this.allow, required this.onAllow});
  final String? reason;
  final bool allow;
  final ValueChanged<bool> onAllow;

  @override
  Widget build(BuildContext context) {
    if (reason == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Space.lg),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        context.onDesk
            ? AppBanner(title: reason, message: 'אפשר לקבוע בכל זאת כחריגה.', tone: FeedbackTone.warning)
            : AppBanner(message: '$reason אפשר לקבוע בכל זאת כחריגה.', tone: FeedbackTone.warning),
        const SizedBox(height: Space.md),
        CalSwitchRow(title: 'לאשר חריגה', subtitle: 'התור יסומן כחריגה ביומן', value: allow, onChanged: onAllow),
      ]),
    );
  }
}

/// Whether a move is told to the customer. On until staff turn it off; a customer with no WhatsApp conversation cannot be told.
class TellCustomerRow extends StatelessWidget {
  const TellCustomerRow({super.key, required this.chatId, required this.subtitle, required this.value, required this.onChanged});
  final String? chatId;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => CalSwitchRow(
    title: 'לעדכן את הלקוח',
    detail: chatId == null ? 'ללקוח אין שיחה בוואטסאפ' : null,
    subtitle: subtitle,
    value: value && chatId != null,
    onChanged: chatId == null ? null : onChanged,
  );
}

// ───────────── Move ─────────────

class RescheduleSheet extends ConsumerStatefulWidget {
  const RescheduleSheet({super.key, required this.id, this.day, this.minutes});
  final String id;

  /// Where the appointment was dropped on the computer's grid: the sheet opens with that time chosen, to confirm.
  final DateTime? day;
  final int? minutes;
  @override
  ConsumerState<RescheduleSheet> createState() => _RescheduleState();
}

class _RescheduleState extends ConsumerState<RescheduleSheet> {
  late DateTime? _day = widget.day == null ? null : dateOnly(widget.day!);
  late int? _minutes = widget.minutes;
  bool _allow = false, _notify = true, _busy = false;
  String? _problem;

  @override
  Widget build(BuildContext context) {
    final found = ref.watch(anyAppointmentProvider(widget.id));
    final a = found.value;
    if (a == null) return _Missing(title: 'העברת מועד', loading: found.isLoading);
    final data = ref.watch(calendarDataProvider).value;
    final day = _day ?? a.day;
    final staffId = a.staffId;
    final conflict = data == null || _minutes == null || staffId == null ? null : conflictReason(data, day, staffId, _minutes!, a.minutes, ignoreId: a.id);
    final desk = context.onDesk;

    Future<void> submit() async {
      setState(() {
        _busy = true;
        _problem = null;
      });
      try {
        final start = DateTime(day.year, day.month, day.day, _minutes! ~/ 60, _minutes! % 60);
        await _ctl(ref).reschedule(a, start, allowException: conflict != null && _allow, notifyCustomer: _notify);
        if (mounted) {
          AppToast.show(context, 'התור הועבר ל-${hhmm(start)}');
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) setState(() => _problem = _error(e));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    return CalSheetFrame(
      title: 'העברת מועד',
      subtitle: desk ? '${a.clientName} · עכשיו ${shortDate(a.day)}, ${a.startText}' : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!desk) ...[
          CalKeyValueCard(rows: [
            KeyValueRow(label: 'לקוח', value: a.clientName),
            KeyValueRow(label: 'מועד נוכחי', value: '${shortDate(a.day)}, ${a.startText}'),
          ]),
          const SizedBox(height: Space.lg),
        ],
        AppDateField(label: 'תאריך', value: day, text: longDate, onChanged: (d) => setState(() => _day = d)),
        const SizedBox(height: Space.lg),
        CalFieldLabel('שעות פנויות אצל ${a.artist}'),
        SlotPicker(day: day, staffId: staffId, minutes: a.minutes, ignoreId: a.id, selected: _minutes, onChanged: (m) => setState(() => _minutes = m)),
        ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v)),
        const SizedBox(height: Space.lg),
        TellCustomerRow(chatId: a.chatId, subtitle: 'הודעה בוואטסאפ עם המועד החדש', value: _notify, onChanged: (v) => setState(() => _notify = v)),
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(
        primaryLabel: _minutes == null ? 'העברה' : conflict != null ? 'העברה ל-${minutesToHhmm(_minutes!)} כחריגה' : 'העברה ל-${minutesToHhmm(_minutes!)}',
        onPrimary: _busy || _minutes == null || (conflict != null && !_allow) ? null : submit,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}

// ───────────── Customer picker (used by the new-appointment wizard) ─────────────

/// Search and pick one customer. Pops with the customer.
class CalCustomerPicker extends ConsumerStatefulWidget {
  const CalCustomerPicker({super.key});
  @override
  ConsumerState<CalCustomerPicker> createState() => _CalCustomerPickerState();
}

class _CalCustomerPickerState extends ConsumerState<CalCustomerPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(calendarCustomersProvider(_q));
    final c = context.colors;
    final desk = context.onDesk;
    return CalSheetFrame(
      title: 'בחירת לקוח',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppSearchField(autofocus: context.onDesk, hint: 'חיפוש לפי שם או טלפון', onChanged: (v) => setState(() => _q = v)),
        const SizedBox(height: Space.md),
        FlushRows(
          child: list.when(
          loading: () => const AppLoading.part(height: 200),
          error: (e, _) => desk ? AppBanner(message: _error(e), tone: FeedbackTone.danger) : Text(_error(e), style: AppText.bodySmall.copyWith(color: c.textDanger)),
          data: (items) => items.isEmpty
              ? desk ? const Center(child: AppEmptyState(small: true, icon: AppIcons.search, title: 'לא נמצאו לקוחות', description: '')) : Padding(padding: const EdgeInsets.all(Space.lg), child: Text('לא נמצאו לקוחות.', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)))
              : Column(children: [
                  for (final cu in items)
                    AppListRow(
                      title: cu.name,
                      subtitle: cu.phone,
                      leading: CustomerAvatar(customerId: cu.id, initials: initialsOf(cu.name)),
                      onTap: () => Navigator.pop(context, cu),
                    ),
                ]),
        ),
        ),
      ]),
    );
  }
}

// ───────────── Time block ─────────────

/// Asks before a time block is deleted.
Future<bool> confirmRemoveBlock(BuildContext context, TimeBlock b) async =>
    await showAppDialog(
      context,
      title: 'למחוק את החסימה?',
      subtitle: '${b.staffName ?? ''} · ${context.onDesk ? b.wordsRange : b.range}',
      body: 'השעות האלה יחזרו להיות מוצעות ללקוחות ולבוט.',
      confirmLabel: 'מחיקה',
      cancelLabel: 'חזרה',
      destructive: true,
    ) ==
    true;

/// A new time block, or (with [existing]) an existing one to look at and delete.
class TimeBlockSheet extends ConsumerStatefulWidget {
  const TimeBlockSheet({super.key, required this.day, this.staffId, this.existing});
  final DateTime day;
  final String? staffId;
  final TimeBlock? existing;
  @override
  ConsumerState<TimeBlockSheet> createState() => _BlockState();
}

class _BlockState extends ConsumerState<TimeBlockSheet> {
  String? _staffId;
  late DateTime _day = widget.day;
  TimeOfDay _from = const TimeOfDay(hour: 12, minute: 0);
  TimeOfDay _to = const TimeOfDay(hour: 13, minute: 30);
  final _reason = TextEditingController();
  bool _busy = false;
  String? _problem;

  @override
  void initState() {
    super.initState();
    _staffId = widget.staffId;
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  int _m(TimeOfDay t) => t.hour * 60 + t.minute;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final data = ref.watch(calendarDataProvider).value;
    final staff = data?.staff ?? const <CalStaff>[];
    final b = widget.existing;

    final desk = context.onDesk;

    if (b != null) {
      const about = 'הזמן הזה לא מוצע ללקוחות ולבוט.';
      Future<void> remove() async {
        if (!await confirmRemoveBlock(context, b) || !mounted) return;
        setState(() => _busy = true);
        try {
          await _ctl(ref).removeBlock(b);
          if (mounted) {
            AppToast.show(this.context, 'החסימה נמחקה');
            Navigator.pop(this.context);
          }
        } catch (e) {
          if (mounted) setState(() => _problem = _error(e));
        } finally {
          if (mounted) setState(() => _busy = false);
        }
      }

      return CalSheetFrame(
        title: 'חסימת זמן',
        subtitle: desk ? about : null,
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!desk) ...[
            Text(about, style: context.under.copyWith(color: c.textSecondary)),
            const SizedBox(height: Space.lg),
          ],
          CalKeyValueCard(rows: [
            KeyValueRow(label: 'אמן/ית', value: b.staffName ?? ''),
            KeyValueRow(label: 'תאריך', value: longDate(b.day)),
            KeyValueRow(label: 'שעות', value: desk ? b.wordsRange : b.range),
            KeyValueRow(label: 'סיבה', value: b.reason),
          ]),
          if (b.conflicts > 0) ...[const SizedBox(height: Space.lg), AppBanner(message: b.conflicts == 1 ? 'תור אחד של האמן נמצא בתוך החסימה. החסימה לא מזיזה אותו.' : '${b.conflicts} תורים של האמן נמצאים בתוך החסימה. החסימה לא מזיזה אותם.', tone: FeedbackTone.warning)],
          if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
        ]),
        footer: desk
            ? Row(children: [
                AppButton(label: 'מחיקת החסימה', style: AppButtonStyle.dangerSubtle, onPressed: _busy ? null : remove),
                const SizedBox(width: Space.sm),
                AppButton(label: 'סגירה', style: AppButtonStyle.tertiary, onPressed: () => Navigator.pop(context)),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                AppButton(label: 'מחיקת החסימה', style: AppButtonStyle.secondary, expand: true, onPressed: _busy ? null : remove),
                const SizedBox(height: Space.sm),
                AppButton(label: 'סגירה', style: AppButtonStyle.tertiary, expand: true, onPressed: () => Navigator.pop(context)),
              ]),
      );
    }

    _staffId ??= staff.isEmpty ? null : staff.first.id;
    final inside = data == null || _staffId == null
        ? 0
        : data.appointmentsOn(_day, staffId: _staffId).where((a) => a.isOpen && a.startMinutes < _m(_to) && a.startMinutes + a.minutes > _m(_from)).length;
    final valid = _m(_to) > _m(_from) && _staffId != null;

    return CalSheetFrame(
      title: 'חסימת זמן חדשה',
      subtitle: desk ? 'שעות בתוך החסימה יפסיקו להיות מוצעות ללקוחות ולבוט.' : null,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!desk) ...[
          Text('שעות בתוך החסימה יפסיקו להיות מוצעות ללקוחות ולבוט.', style: context.under.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.lg),
        ],
        AppSelectField(
          label: 'אמן/ית',
          value: data?.staffById(_staffId)?.name,
          onTap: staff.isEmpty
              ? null
              : () async {
                  final id = await showAppOptionsSheet<String>(context, title: 'אמן/ית', options: [for (final s in staff) AppOption(s.id, s.name)], selected: _staffId);
                  if (id != null && mounted) setState(() => _staffId = id);
                },
        ),
        const SizedBox(height: Space.md),
        AppDateField(label: 'תאריך', value: _day, text: longDate, onChanged: (d) => setState(() => _day = d)),
        const SizedBox(height: Space.md),
        Row(children: [
          Expanded(child: Text('שעות', style: AppText.labelMedium.copyWith(color: c.textSecondary))),
          AppTimeRangeField(from: _from, to: _to, title: 'שעות החסימה', onChanged: (f, t) => setState(() {
            _from = f;
            _to = t;
          })),
        ]),
        if (_m(_to) <= _m(_from)) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text('סוף החסימה חייב להיות אחרי ההתחלה', style: AppText.caption.copyWith(color: c.textDanger))),
        const SizedBox(height: Space.md),
        AppTextField(label: 'סיבה', hint: 'למשל: הפסקת צהריים', controller: _reason),
        if (inside > 0) ...[
          const SizedBox(height: Space.lg),
          AppBanner(message: inside == 1 ? 'יש תור אחד של האמן בטווח הזה. החסימה לא מזיזה אותו, כדאי להעביר אותו.' : 'יש $inside תורים של האמן בטווח הזה. החסימה לא מזיזה אותם, כדאי להעביר אותם.', tone: FeedbackTone.warning),
        ],
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(
        primaryLabel: 'חסימת הזמן',
        onPrimary: _busy || !valid
            ? null
            : () async {
                setState(() {
                  _busy = true;
                  _problem = null;
                });
                try {
                  await _ctl(ref).createBlock(
                    staffId: _staffId!,
                    start: DateTime(_day.year, _day.month, _day.day, _from.hour, _from.minute),
                    end: DateTime(_day.year, _day.month, _day.day, _to.hour, _to.minute),
                    reason: _reason.text,
                  );
                  if (mounted) {
                    ref.read(calendarFocusProvider.notifier).pick(_day);
                    AppToast.show(context, 'הזמן נחסם');
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) setState(() => _problem = _error(e));
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              },
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}
