import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/calendar_models.dart';
import '../data/calendar_repository.dart';
import '../logic/calendar_format.dart';
import '../logic/calendar_slots.dart';
import '../../projects/logic/booking_logic.dart' show nextStepOf, sessionsDone;
import '../../projects/modals/project_booking_sheet.dart' show LastSessionClosedOffer, SessionClosedFollowUp;
import '../../projects/state/projects_state.dart' show projectActionsProvider, projectDetailProvider, projectTitlesProvider;
import '../state/calendar_state.dart';
import '../widgets/calendar_widgets.dart';
import 'calendar_sheet_frame.dart';

/// Sheets and dialogs of the calendar. Each maps to one thing the server can do with an appointment:
/// details and status (PATCH /appointments/:id), close a session (POST /appointments/:id/close-session),
/// move (PATCH startTime), new (POST /appointments), time blocks (POST/DELETE /time-blocks), retry Google sync.

String _error(Object e) => e is AppError ? e.message : AppError.unexpected.message;

CalendarDataController _ctl(WidgetRef ref) => ref.read(calendarDataProvider.notifier);

Future<void> showAppointmentDetails(BuildContext context, String id) => showCalSheet<void>(context, AppointmentDetailsSheet(id: id));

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
    final a = ref.watch(appointmentProvider(widget.id));
    if (a == null) return const CalSheetFrame(title: 'פרטי התור', body: Text('התור לא נמצא.'));
    final c = context.colors;
    final ctl = _ctl(ref);
    void openChat() {
      final router = GoRouter.of(context);
      Navigator.pop(context);
      router.push('/chats/${a.chatId}');
    }


    Widget? primary;
    String primaryLabel = '';
    VoidCallback? onPrimary;
    String? secondaryLabel;
    VoidCallback? onSecondary;
    void move() => _open(RescheduleSheet(id: a.id));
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
    primary = SheetActions(primaryLabel: primaryLabel, onPrimary: _busy ? null : onPrimary, secondaryLabel: secondaryLabel, onSecondary: _busy ? null : onSecondary);

    final projectTitle = a.projectId == null ? null : ref.watch(projectTitlesProvider)[a.projectId];
    final price = a.finalPrice != null && a.finalPrice! > 0
        ? AmountDisplay(a.finalPrice!, size: AmountSize.small)
        : a.chargeWaived || a.finalPrice == 0
        ? const StatusBadge(label: 'ללא חיוב', dot: false)
        : Text(
            a.priceMin != null ? ltrRange('${shekel(a.priceMin!)} – ${shekel(a.priceMax ?? a.priceMin!)}') : 'טרם נקבע',
            style: AppText.labelLarge.copyWith(color: c.textPrimary),
          );
    final rows = <Widget>[
      KeyValueRow(label: 'תאריך', value: longDate(a.day)),
      KeyValueRow(label: 'שעה', value: a.range),
      KeyValueRow(label: 'משך', value: duration(a.minutes)),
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
          onTap: () {
            final router = GoRouter.of(context);
            Navigator.pop(context);
            router.push('/projects/${a.projectId}');
          },
        ),
      if (a.position != null) KeyValueRow(label: projectTitle == null ? 'פרויקט' : 'מיקום בפרויקט', value: a.position),
      KeyValueRow(label: 'נקבע על ידי', value: a.fromBot ? 'הבוט' : 'הצוות'),
      if (a.clientPhone != null)
        KeyValueRow(label: 'טלפון', valueWidget: Directionality(textDirection: TextDirection.ltr, child: Text(a.clientPhone!, style: AppText.labelLarge.copyWith(color: c.textPrimary)))),
    ];

    return CalSheetFrame(
      title: 'פרטי התור',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          AppAvatar(initials: a.initials, size: AvatarSize.large),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(a.clientName, style: AppText.titleSmall.copyWith(color: c.textPrimary)),
              Text(a.service, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
            ]),
          ),
          StatusBadge(label: a.status.label, tone: a.status.tone),
        ]),
        const SizedBox(height: Space.lg),
        if (_problem != null) ...[AppBanner(message: _problem!, tone: FeedbackTone.danger), const SizedBox(height: Space.md)],
        if (a.isException) ...[const AppBanner(message: 'התור נקבע בכוונה מחוץ לשעות העבודה או ביום סגור (חריגה).', tone: FeedbackTone.warning), const SizedBox(height: Space.md)],
        if (a.sync == GoogleSync.pushFailed) ...[const AppBanner(message: 'התור לא עודכן ביומן גוגל של האמן. אפשר לנסות שוב.', tone: FeedbackTone.danger), const SizedBox(height: Space.md)],
        CalKeyValueCard(rows: rows),
        if (a.style != null && a.style!.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          const SectionHeader(title: 'מה הלקוח ביקש'),
          Text(a.style!, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
        ],
        if (a.notes != null && a.notes!.isNotEmpty) ...[
          const SizedBox(height: Space.lg),
          const SectionHeader(title: 'הערות'),
          Text(a.notes!, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        ],
        const SizedBox(height: Space.lg),
        Container(height: 1, color: c.borderDefault),
        if (a.chatId != null)
          AppListRow(
            title: 'פתיחת שיחה עם הלקוח',
            leading: Icon(AppIcons.chat, color: c.iconSecondary),
            showChevron: true,
            onTap: openChat,
          ),
        AppListRow(title: 'שינוי סטטוס', leading: Icon(AppIcons.sliders, color: c.iconSecondary), showChevron: true, onTap: () => _open(ChangeStatusSheet(id: a.id))),
        if (a.sync == GoogleSync.pushFailed)
          AppListRow(title: 'ניסיון סנכרון חוזר ליומן גוגל', leading: Icon(AppIcons.refresh, color: c.iconSecondary), onTap: _busy ? null : () => _run(() => ctl.retryGoogleSync(a), done: 'הסנכרון נשלח שוב')),
        if (a.isOpen)
          AppListRow(
            title: 'ביטול התור',
            leading: Icon(AppIcons.closures, color: c.textDanger),
            onTap: _busy
                ? null
                : () async {
                    final ok = await showAppDialog(
                      context,
                      title: 'לבטל את התור?',
                      subtitle: '${a.clientName} · ${shortDate(a.day)}, ${a.startText}',
                      body: 'המועד יתפנה ביומן וביומן גוגל. אפשר לשחזר את התור אחר כך.',
                      confirmLabel: 'ביטול התור',
                      cancelLabel: 'חזרה',
                      destructive: true,
                    );
                    if (ok == true && mounted) await _run(() async => ctl.setStatus(a, ApptStatus.cancelled).then((_) {}), done: 'התור בוטל');
                  },
          ),
      ]),
      footer: primary,
    );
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
    final a = ref.watch(appointmentProvider(widget.id));
    if (a == null) return const CalSheetFrame(title: 'שינוי סטטוס', body: Text('התור לא נמצא.'));
    final c = context.colors;
    final target = _target ?? a.status;
    final needsClose = target == ApptStatus.completed && a.kind.billable && a.status != ApptStatus.completed;
    return CalSheetFrame(
      title: 'שינוי סטטוס',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('${a.clientName} · ${shortDate(a.day)}, ${a.startText}', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.md),
        for (final s in [a.status, ...a.status.manualTargets])
          AppListRow(
            title: s.label,
            subtitle: s == ApptStatus.completed && a.kind.billable && a.status != ApptStatus.completed ? 'דרך סגירת סשן עם מחיר סופי או ללא חיוב' : _hint(s),
            leading: StatusBadge(label: s.label, tone: s.tone),
            trailing: s == target ? Icon(AppIcons.check, color: c.textBrand) : null,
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
              Icon(AppIcons.chevronRight, size: Sizes.iconSm, color: c.textLink),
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
  String? _problem;
  late final TextEditingController _unused = TextEditingController();

  bool _seeded = false;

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
  void dispose() {
    _unused.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_after != null) return _after!;
    final loaded = ref.watch(appointmentProvider(widget.id));
    // Opened from the projects screen the appointment may be outside the weeks the calendar has loaded: fetch it.
    final fetched = loaded == null ? ref.watch(fetchedAppointmentProvider(widget.id)) : null;
    final a = loaded ?? fetched?.value;
    if (a == null) {
      return CalSheetFrame(
        title: 'סגירת סשן',
        body: fetched == null || fetched.hasError ? const Text('התור לא נמצא.') : const AppSkeleton.block(height: 160),
      );
    }
    if (!_seeded) {
      _seeded = true;
      if (a.priceMin != null && a.priceMin == (a.priceMax ?? a.priceMin)) _price = a.priceMin;
    }
    final c = context.colors;
    final projectLine = a.projectLine(ref.watch(projectTitlesProvider)[a.projectId]);
    final deposit = a.hasDeposit ? (a.deposit ?? 0) : 0;
    final price = _noCharge ? 0 : (_price ?? 0);
    final balance = (price - deposit).clamp(0, 1 << 30);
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
          AppToast.show(context, 'הסשן נסגר');
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) setState(() => _problem = _error(e));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    final isProjectSession = a.kind == ApptKind.session && a.projectId != null;
    return CalSheetFrame(
      title: 'סגירת סשן',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (projectLine != null) Text(projectLine, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
        Text('${a.clientName} · ${shortDate(a.day)}, ${a.startText}', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.lg),
        AppAmountField(
          key: ValueKey('price-$_price-$_noCharge'),
          label: 'מחיר סופי',
          value: _noCharge ? null : _price,
          enabled: !_noCharge,
          errorText: missing ? 'צריך להזין מחיר סופי או לסמן ללא חיוב' : null,
          onChanged: (v) => setState(() => _price = v),
        ),
        const SizedBox(height: Space.md),
        AmountPresets(values: shown, selected: _noCharge ? null : _price, onSelected: (v) => setState(() {
          if (!_noCharge) _price = v;
        })),
        const SizedBox(height: Space.lg),
        CalSwitchRow(title: 'ללא חיוב', subtitle: 'הסשן ייסגר בלי מחיר סופי', value: _noCharge, onChanged: (v) => setState(() => _noCharge = v)),
        if (!_noCharge) ...[
          const SizedBox(height: Space.lg),
          const CalFieldLabel('איך שילמו עכשיו'),
          Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
            for (final m in methods) AppChip(label: m.$1, selected: m.$2 == _method, onSelected: (_) => setState(() => _method = m.$2)),
          ]),
        ],
        if (isProjectSession) ...[
          const SizedBox(height: Space.lg),
          CalSwitchRow(title: 'הסשן האחרון?', subtitle: 'נציע לסמן את הפרויקט כהושלם', value: _last, onChanged: (v) => setState(() => _last = v)),
        ],
        const SizedBox(height: Space.lg),
        CalKeyValueCard(rows: [
          KeyValueRow(label: 'מחיר סופי', valueWidget: AmountDisplay(price, size: AmountSize.small)),
          KeyValueRow(label: 'מקדמה ששולמה', valueWidget: AmountDisplay(deposit, size: AmountSize.small)),
          KeyValueRow(label: 'יתרה לתשלום', valueWidget: AmountDisplay(balance, size: AmountSize.small)),
        ]),
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(primaryLabel: 'סגירת הסשן', onPrimary: _busy ? null : submit, secondaryLabel: 'ביטול', onSecondary: () => Navigator.pop(context)),
    );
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
        Text(closure != null ? 'הסטודיו סגור ביום הזה: ${closure.reason}.' : 'אין שעות מוצעות ביום הזה. אפשר לבחור שעה אחרת כחריגה.', style: AppText.bodySmall.copyWith(color: c.textSecondary))
      else ...[
        AppSlotGrid(
          slots: [for (final s in slots) AppSlot(s.text, taken: s.taken)],
          selected: selected == null ? null : minutesToHhmm(selected!),
          onSelected: (t) => onChanged(hhmmToMinutes(t)),
        ),
        const SizedBox(height: Space.sm),
        Text('שעות עם קו אינן פנויות', style: AppText.caption.copyWith(color: c.textTertiary)),
      ],
      const SizedBox(height: Space.md),
      Row(children: [
        Expanded(child: Text('שעה אחרת', style: AppText.labelMedium.copyWith(color: c.textSecondary))),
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
        AppBanner(message: '$reason אפשר לקבוע בכל זאת כחריגה.', tone: FeedbackTone.warning),
        const SizedBox(height: Space.md),
        CalSwitchRow(title: 'לאשר חריגה', subtitle: 'התור יסומן כחריגה ביומן', value: allow, onChanged: onAllow),
      ]),
    );
  }
}

// ───────────── Move ─────────────

class RescheduleSheet extends ConsumerStatefulWidget {
  const RescheduleSheet({super.key, required this.id});
  final String id;
  @override
  ConsumerState<RescheduleSheet> createState() => _RescheduleState();
}

class _RescheduleState extends ConsumerState<RescheduleSheet> {
  DateTime? _day;
  int? _minutes;
  bool _allow = false, _busy = false;
  String? _problem;

  @override
  Widget build(BuildContext context) {
    final a = ref.watch(appointmentProvider(widget.id));
    if (a == null) return const CalSheetFrame(title: 'העברת מועד', body: Text('התור לא נמצא.'));
    final data = ref.watch(calendarDataProvider).value;
    final day = _day ?? a.day;
    final conflict = data == null || _minutes == null || a.staffId == null ? null : conflictReason(data, day, a.staffId!, _minutes!, a.minutes, ignoreId: a.id);
    final chosen = _minutes == null ? null : '${shortDate(day)}, ${minutesToHhmm(_minutes!)}';

    Future<void> submit() async {
      setState(() {
        _busy = true;
        _problem = null;
      });
      try {
        final start = DateTime(day.year, day.month, day.day, _minutes! ~/ 60, _minutes! % 60);
        await _ctl(ref).reschedule(a, start, allowException: conflict != null && _allow);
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
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        CalKeyValueCard(rows: [
          KeyValueRow(label: 'לקוח', value: a.clientName),
          KeyValueRow(label: 'מועד נוכחי', value: '${shortDate(a.day)}, ${a.startText}'),
        ]),
        const SizedBox(height: Space.lg),
        AppSelectField(
          label: 'תאריך',
          value: longDate(day),
          leadingIcon: AppIcons.calendar,
          onTap: () async {
            final d = await showAppDatePicker(context, initial: day);
            if (d != null && mounted) setState(() => _day = dateOnly(d));
          },
        ),
        const SizedBox(height: Space.lg),
        CalFieldLabel('שעות פנויות אצל ${a.artist}'),
        SlotPicker(day: day, staffId: a.staffId, minutes: a.minutes, ignoreId: a.id, selected: _minutes, onChanged: (m) => setState(() => _minutes = m)),
        ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v)),
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(
        primaryLabel: chosen == null ? 'העברה' : conflict != null ? 'העברה ל-${minutesToHhmm(_minutes!)} כחריגה' : 'העברה ל-${minutesToHhmm(_minutes!)}',
        onPrimary: _busy || _minutes == null || (conflict != null && !_allow) ? null : submit,
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}

// ───────────── New appointment ─────────────

class NewAppointmentSheet extends ConsumerStatefulWidget {
  const NewAppointmentSheet({super.key, required this.day, this.staffId});
  final DateTime day;
  final String? staffId;
  @override
  ConsumerState<NewAppointmentSheet> createState() => _NewState();
}

class _NewState extends ConsumerState<NewAppointmentSheet> {
  static const _durations = [30, 60, 120, 180, 240];
  ApptKind _kind = ApptKind.session;
  CalCustomer? _customer;
  String? _staffId;
  late DateTime _day = widget.day;
  int? _minutes;
  int _length = 120;
  int? _min, _max, _deposit;
  bool _paid = false, _allow = false, _busy = false, _submitted = false;
  final _notes = TextEditingController();
  String? _problem;

  @override
  void initState() {
    super.initState();
    _staffId = widget.staffId;
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(calendarDataProvider).value;
    final staff = data?.staff ?? const <CalStaff>[];
    _staffId ??= staff.isEmpty ? null : staff.first.id;
    final artist = data?.staffById(_staffId);
    final conflict = data == null || _minutes == null || _staffId == null ? null : conflictReason(data, _day, _staffId!, _minutes!, _length);

    Future<void> submit() async {
      setState(() => _submitted = true);
      if (_customer == null || _minutes == null || _staffId == null) return;
      var allow = conflict != null && _allow;
      if (conflict != null && !_allow) {
        final ok = await showAppDialog(context, title: 'המועד תפוס', subtitle: '${shortDate(_day)}, ${minutesToHhmm(_minutes!)}', body: '$conflict אפשר לקבוע בכל זאת כחריגה, או לבחור שעה אחרת.', confirmLabel: 'קביעה כחריגה', cancelLabel: 'בחירת שעה אחרת', destructive: true);
        if (ok != true) return;
        allow = true;
      }
      setState(() {
        _busy = true;
        _problem = null;
      });
      try {
        final start = DateTime(_day.year, _day.month, _day.day, _minutes! ~/ 60, _minutes! % 60);
        final created = await _ctl(ref).create(
          customerId: _customer!.id,
          staffId: _staffId!,
          start: start,
          minutes: _length,
          kind: _kind,
          priceMin: _kind.billable ? _min : null,
          priceMax: _kind.billable ? (_max ?? _min) : null,
          deposit: _kind.billable ? _deposit : null,
          depositPaid: _paid,
          notes: _notes.text,
          allowException: allow,
        );
        if (mounted) {
          ref.read(calendarFocusProvider.notifier).pick(created.day);
          AppToast.show(context, 'התור נקבע: ${created.clientName}, ${shortDate(created.day)} ${created.startText}');
          Navigator.pop(context);
        }
      } catch (e) {
        if (mounted) setState(() => _problem = _error(e));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    return CalSheetFrame(
      title: 'תור חדש',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppSegmentedControl(
          options: [for (final k in ApptKind.values) k.label],
          selectedIndex: _kind.index,
          onChanged: (i) => setState(() {
            _kind = ApptKind.values[i];
            _length = _kind == ApptKind.session ? 120 : 30;
            _minutes = null;
          }),
        ),
        const SizedBox(height: Space.lg),
        AppSelectField(
          label: 'לקוח',
          value: _customer?.name,
          hint: 'בחירת לקוח',
          leadingIcon: AppIcons.user,
          errorText: _submitted && _customer == null ? 'צריך לבחור לקוח כדי לקבוע תור' : null,
          onTap: () async {
            final picked = await showCalSheet<CalCustomer>(context, const _CustomerPicker());
            if (picked != null && mounted) setState(() => _customer = picked);
          },
        ),
        const SizedBox(height: Space.md),
        AppSelectField(
          label: 'אמן/ית',
          value: artist?.name,
          onTap: staff.isEmpty
              ? null
              : () async {
                  final id = await showAppOptionsSheet<String>(context, title: 'אמן/ית', options: [for (final s in staff) AppOption(s.id, s.name)], selected: _staffId);
                  if (id != null && mounted) {
                    setState(() {
                      _staffId = id;
                      _minutes = null;
                    });
                  }
                },
        ),
        const SizedBox(height: Space.md),
        AppSelectField(
          label: 'תאריך',
          value: longDate(_day),
          leadingIcon: AppIcons.calendar,
          onTap: () async {
            final d = await showAppDatePicker(context, initial: _day);
            if (d != null && mounted) {
              setState(() {
                _day = dateOnly(d);
                _minutes = null;
              });
            }
          },
        ),
        const SizedBox(height: Space.lg),
        const CalFieldLabel('משך'),
        Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [
          for (final m in _durations) AppChip(label: duration(m), selected: m == _length, onSelected: (_) => setState(() {
            _length = m;
            _minutes = null;
          })),
        ]),
        const SizedBox(height: Space.lg),
        const CalFieldLabel('שעות פנויות'),
        SlotPicker(day: _day, staffId: _staffId, minutes: _length, selected: _minutes, onChanged: (m) => setState(() => _minutes = m)),
        if (_submitted && _minutes == null) Padding(padding: const EdgeInsets.only(top: Space.sm), child: Text('צריך לבחור שעה', style: AppText.caption.copyWith(color: context.colors.textDanger))),
        ConflictNotice(reason: conflict, allow: _allow, onAllow: (v) => setState(() => _allow = v)),
        if (_kind.billable) ...[
          const SizedBox(height: Space.lg),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: AppAmountField(label: 'מחיר מ-', value: _min, onChanged: (v) => _min = v)),
            const SizedBox(width: Space.md),
            Expanded(child: AppAmountField(label: 'עד', value: _max, onChanged: (v) => _max = v)),
          ]),
          const SizedBox(height: Space.md),
          AppAmountField(label: 'מקדמה', value: _deposit, onChanged: (v) => setState(() => _deposit = v)),
          const SizedBox(height: Space.md),
          CalSwitchRow(title: 'המקדמה התקבלה', subtitle: 'תירשם בספר התשלומים', value: _paid, onChanged: (_deposit ?? 0) > 0 ? (v) => setState(() => _paid = v) : null),
        ],
        const SizedBox(height: Space.lg),
        AppTextArea(label: 'הערות', hint: 'מה חשוב לדעת על התור?', controller: _notes, maxLength: 500),
        if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
      ]),
      footer: SheetActions(primaryLabel: 'קביעת תור', onPrimary: _busy ? null : submit, secondaryLabel: 'ביטול', onSecondary: () => Navigator.pop(context)),
    );
  }
}

class _CustomerPicker extends ConsumerStatefulWidget {
  const _CustomerPicker();
  @override
  ConsumerState<_CustomerPicker> createState() => _CustomerPickerState();
}

class _CustomerPickerState extends ConsumerState<_CustomerPicker> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final list = ref.watch(calendarCustomersProvider(_q));
    final c = context.colors;
    return CalSheetFrame(
      title: 'בחירת לקוח',
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        AppSearchField(hint: 'חיפוש לפי שם או טלפון', onChanged: (v) => setState(() => _q = v)),
        const SizedBox(height: Space.md),
        list.when(
          loading: () => const Padding(padding: EdgeInsets.all(Space.xl), child: Center(child: AppSpinner())),
          error: (e, _) => Text(_error(e), style: AppText.bodySmall.copyWith(color: c.textDanger)),
          data: (items) => items.isEmpty
              ? Padding(padding: const EdgeInsets.all(Space.lg), child: Text('לא נמצאו לקוחות.', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)))
              : Column(children: [
                  for (final cu in items)
                    AppListRow(
                      title: cu.name,
                      subtitle: cu.phone,
                      leading: AppAvatar(initials: initialsOf(cu.name)),
                      onTap: () => Navigator.pop(context, cu),
                    ),
                ]),
        ),
      ]),
    );
  }
}

// ───────────── Time block ─────────────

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

    if (b != null) {
      return CalSheetFrame(
        title: 'חסימת זמן',
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('הזמן הזה לא מוצע ללקוחות ולבוט.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
          const SizedBox(height: Space.lg),
          CalKeyValueCard(rows: [
            KeyValueRow(label: 'אמן/ית', value: b.staffName ?? ''),
            KeyValueRow(label: 'תאריך', value: longDate(b.day)),
            KeyValueRow(label: 'שעות', value: b.range),
            KeyValueRow(label: 'סיבה', value: b.reason),
          ]),
          if (b.conflicts > 0) ...[const SizedBox(height: Space.lg), AppBanner(message: 'תור אחד של האמן נמצא בתוך החסימה. החסימה לא מזיזה אותו.', tone: FeedbackTone.warning)],
          if (_problem != null) ...[const SizedBox(height: Space.md), AppBanner(message: _problem!, tone: FeedbackTone.danger)],
        ]),
        footer: Column(mainAxisSize: MainAxisSize.min, children: [
          AppButton(
            label: 'מחיקת החסימה',
            style: AppButtonStyle.secondary,
            expand: true,
            onPressed: _busy
                ? null
                : () async {
                    final ok = await showAppDialog(
                      context,
                      title: 'למחוק את החסימה?',
                      subtitle: '${b.staffName ?? ''} · ${b.range}',
                      body: 'השעות האלה יחזרו להיות מוצעות ללקוחות ולבוט.',
                      confirmLabel: 'מחיקה',
                      cancelLabel: 'חזרה',
                      destructive: true,
                    );
                    if (ok != true || !mounted) return;
                    setState(() => _busy = true);
                    try {
                      await _ctl(ref).removeBlock(b);
                      if (mounted) {
                        AppToast.show(context, 'החסימה נמחקה');
                        Navigator.pop(context);
                      }
                    } catch (e) {
                      if (mounted) setState(() => _problem = _error(e));
                    } finally {
                      if (mounted) setState(() => _busy = false);
                    }
                  },
          ),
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
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('שעות בתוך החסימה יפסיקו להיות מוצעות ללקוחות ולבוט.', style: AppText.bodySmall.copyWith(color: c.textSecondary)),
        const SizedBox(height: Space.lg),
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
        AppSelectField(
          label: 'תאריך',
          value: longDate(_day),
          leadingIcon: AppIcons.calendar,
          onTap: () async {
            final d = await showAppDatePicker(context, initial: _day);
            if (d != null && mounted) setState(() => _day = dateOnly(d));
          },
        ),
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
