import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/data/calendar_models.dart' show Appointment;
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/modals/calendar_sheet_frame.dart';
import '../../calendar/state/calendar_state.dart' show calendarClockProvider;
import '../../calendar/widgets/calendar_widgets.dart' show CalKeyValueCard;
import '../data/project_models.dart';
import '../logic/booking_logic.dart';
import '../logic/project_format.dart';
import '../state/booking_state.dart';
import '../state/projects_state.dart';
import '../widgets/booking_widgets.dart';

String _error(Object e) =>
    e is AppError ? e.message : AppError.unexpected.message;

/// Opens the booking sheet of [detail]'s next session. True when a session was booked.
Future<bool> showProjectBooking(
  BuildContext context,
  ProjectDetail detail,
) async =>
    await showCalSheet<bool>(context, ProjectBookingSheet(detail: detail)) ==
    true;

/// Books [choice] as a session of the project, asking first when it clashes (the way a new appointment does). Returns the
/// new appointment, or null when the user chose another time. Throws [AppError] when the server says no.
Future<Appointment?> bookChosenSlot(
  BuildContext context,
  WidgetRef ref, {
  required String projectId,
  required String customerId,
  required BookingContext booking,
  required SlotChoice choice,
}) async {
  var allow = choice.conflict != null && choice.allowException;
  if (choice.conflict != null && !allow) {
    final ok = await showAppDialog(
      context,
      title: 'המועד תפוס',
      subtitle: choice.text,
      body: '${choice.conflict} אפשר לקבוע בכל זאת כחריגה, או לבחור שעה אחרת.',
      confirmLabel: 'קביעה כחריגה',
      cancelLabel: 'בחירת שעה אחרת',
      destructive: true,
    );
    if (ok != true) return null;
    allow = true;
  }
  return ref
      .read(projectActionsProvider)
      .bookSession(
        projectId: projectId,
        customerId: customerId,
        staffId: booking.staffId,
        start: choice.start,
        minutes: choice.minutes,
        allowException: allow,
      );
}

String _bookedToast(int number, SlotChoice c) => 'סשן $number נקבע ל-${c.text}';

/// Books the first or the next session of a project: the project, the customer and the artist are already known, so the
/// only question is when.
class ProjectBookingSheet extends ConsumerStatefulWidget {
  const ProjectBookingSheet({super.key, required this.detail});
  final ProjectDetail detail;

  @override
  ConsumerState<ProjectBookingSheet> createState() => _BookingState();
}

class _BookingState extends ConsumerState<ProjectBookingSheet> {
  SlotChoice? _choice;
  bool _busy = false;
  String? _problem;

  BookingKey get _key => (
    projectId: widget.detail.id,
    staffId: widget.detail.primaryStaffId,
    copyFromId: lastSession(widget.detail)?.id,
  );

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final number = nextSessionNumber(d);
    final label = bookSessionLabel(number);
    final booking = ref.watch(bookingContextProvider(_key));
    final c = context.colors;

    Future<void> submit(BookingContext b) async {
      final choice = _choice;
      if (choice == null) return;
      setState(() {
        _busy = true;
        _problem = null;
      });
      try {
        final created = await bookChosenSlot(
          context,
          ref,
          projectId: d.id,
          customerId: d.customerId,
          booking: b,
          choice: choice,
        );
        if (created != null && context.mounted) {
          AppToast.show(context, _bookedToast(number, choice), done: true);
          Navigator.pop(context, true);
        }
      } catch (e) {
        if (mounted) setState(() => _problem = _error(e));
      } finally {
        if (mounted) setState(() => _busy = false);
      }
    }

    final b = booking.value;
    final now = ref.read(calendarClockProvider)();
    final desk = context.onDesk;
    final estimate = d.estimatedSessions == null
        ? null
        : 'מתוך ~${d.estimatedSessions} סשנים';
    return CalSheetFrame(
      title: label,
      // On a computer what is already known fits in one line under the title.
      subtitle: desk
          ? [
              d.title,
              customerLabel(d.customerName, d.customerPhone),
              if (b != null) 'אצל ${b.artistName}',
              ?estimate,
            ].join(' · ')
          : estimate,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!desk) ...[
            CalKeyValueCard(
              rows: [
                KeyValueRow(label: 'פרויקט', value: d.title),
                KeyValueRow(
                  label: 'לקוח',
                  value: customerLabel(d.customerName, d.customerPhone),
                ),
                KeyValueRow(label: 'אמן/ית', value: b?.artistName ?? '...'),
              ],
            ),
            const SizedBox(height: Space.lg),
          ],
          if (b != null)
            SessionSlotChooser(
              key: const ValueKey('chooser'),
              booking: b,
              suggestions: suggestSlots(
                b.data,
                staffId: b.staffId,
                minutes: b.minutes,
                from: suggestFrom(d, now),
                now: now,
              ),
              onChanged: (v) => setState(() => _choice = v),
            )
          else if (booking.hasError && desk)
            AppBanner(
              message: 'לא הצלחנו לטעון את הזמנים של המקעקע.',
              tone: FeedbackTone.danger,
              actionLabel: 'ניסיון חוזר',
              onAction: () => ref.invalidate(bookingContextProvider(_key)),
            )
          else if (booking.hasError)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const AppBanner(
                  message: 'לא הצלחנו לטעון את זמני האמן/ית.',
                  tone: FeedbackTone.danger,
                ),
                const SizedBox(height: Space.md),
                AppButton(
                  label: 'ניסיון חוזר',
                  style: AppButtonStyle.secondary,
                  onPressed: () => ref.invalidate(bookingContextProvider(_key)),
                ),
              ],
            )
          else
            desk ? const ChoiceRowsSkeleton(rows: 4) : const AppSkeleton.block(height: 200),
          if (_problem != null) ...[
            const SizedBox(height: Space.md),
            AppBanner(message: _problem!, tone: FeedbackTone.danger),
          ],
          if (b == null && !booking.hasError)
            Padding(
              padding: const EdgeInsets.only(top: Space.sm),
              child: Text(
                desk ? 'טוענים את היומן של המקעקע…' : 'טוען את היומן של האמן/ית…',
                style: context.meta.copyWith(color: c.textSecondary),
              ),
            ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: label,
        onPrimary: _busy || _choice == null || b == null
            ? null
            : () => submit(b),
        secondaryLabel: 'ביטול',
        onSecondary: () => Navigator.pop(context, false),
      ),
    );
  }
}

/// How far from today the next session is looked for.
const _intervals = <(int, String)>[
  (14, 'שבועיים'),
  (21, '3 שבועות'),
  (30, 'חודש'),
];

/// The top of the sheets that follow a closed session: a green check, what was closed and how far the project is.
class _ClosedHeader extends StatelessWidget {
  const _ClosedHeader({required this.title, required this.subtitle});
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      children: [
        Container(
          width: Sizes.controlMd,
          height: Sizes.controlMd,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: c.bgSuccessSubtle,
          ),
          child: AppGlyphIcon(AppIcons.check, color: c.textSuccess),
        ),
        const SizedBox(width: Space.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppText.titleSmall.copyWith(color: c.textPrimary),
              ),
              Text(
                subtitle,
                style: context.under.copyWith(color: c.textSecondary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

String _closedTitle(int number, int? price) =>
    'סשן $number נסגר · ${price == null || price <= 0 ? 'ללא חיוב' : shekel(price)}';

/// After a session was closed with more to come: offers to book the next one now, from a few weeks out.
class SessionClosedFollowUp extends ConsumerStatefulWidget {
  const SessionClosedFollowUp({
    super.key,
    required this.detail,
    required this.closed,
    required this.price,
  });
  final ProjectDetail detail;

  /// The session that was just closed.
  final Appointment closed;

  /// What it was charged; null or zero when it was free.
  final int? price;

  @override
  ConsumerState<SessionClosedFollowUp> createState() => _FollowUpState();
}

class _FollowUpState extends ConsumerState<SessionClosedFollowUp> {
  int _days = 21;
  SlotChoice? _choice;
  bool _busy = false;
  String? _problem;

  BookingKey get _key => (
    projectId: widget.detail.id,
    staffId: widget.detail.primaryStaffId ?? widget.closed.staffId,
    copyFromId: widget.closed.id,
  );

  Future<void> _guarded(Future<void> Function() job) async {
    setState(() {
      _busy = true;
      _problem = null;
    });
    try {
      await job();
    } catch (e) {
      if (mounted) setState(() => _problem = _error(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.detail;
    final c = context.colors;
    final done = sessionsDone(d);
    final closedNumber = widget.closed.sessionNumber ?? done;
    final number = nextSessionNumber(d);
    final next = bookSessionLabel(number);
    final booking = ref.watch(bookingContextProvider(_key));
    final b = booking.value;
    final now = ref.read(calendarClockProvider)();
    final estimate = d.estimatedSessions;
    final desk = context.onDesk;
    final question = 'לקבוע את סשן $number עכשיו?';
    final closed = _ClosedHeader(
      title: _closedTitle(closedNumber, widget.price),
      subtitle: estimate == null
          ? '$done סשנים הושלמו'
          : '$done מתוך ~$estimate סשנים הושלמו',
    );
    final book = _busy || _choice == null || b == null
        ? null
        : () => _guarded(() async {
            final choice = _choice!;
            final created = await bookChosenSlot(
              context,
              ref,
              projectId: d.id,
              customerId: d.customerId,
              booking: b,
              choice: choice,
            );
            if (created != null && context.mounted) {
              AppToast.show(context, _bookedToast(number, choice), done: true);
              Navigator.pop(context);
            }
          });
    final later = _busy ? null : () => Navigator.pop(context);
    final wasLast = _busy
        ? null
        : () => _guarded(() async {
            await ref.read(projectActionsProvider).complete(d.id);
            if (context.mounted) {
              AppToast.show(context, 'הפרויקט סומן כהושלם', done: true);
              Navigator.pop(context);
            }
          });

    return CalSheetFrame(
      // A computer's dialog has one heading, the question; what was closed opens its body.
      title: desk ? question : _closedTitle(closedNumber, widget.price),
      header: desk ? null : closed,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (desk) ...[
            closed,
            const SizedBox(height: Space.lg),
          ] else ...[
            Text(
              question,
              style: AppText.titleSmall.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: Space.md),
          ],
          const CalFieldLabel('בעוד בערך'),
          AppChoice<int>(
            options: [for (final i in _intervals) (i.$2, i.$1)],
            value: _days,
            onChanged: (d) => setState(() => _days = d ?? _days),
          ),
          const SizedBox(height: Space.lg),
          if (b != null)
            SessionSlotChooser(
              key: ValueKey('chooser-$_days'),
              booking: b,
              suggestions: suggestSlots(
                b.data,
                staffId: b.staffId,
                minutes: b.minutes,
                from: addDays(now, _days),
                now: now,
              ),
              onChanged: (v) => setState(() => _choice = v),
            )
          else if (booking.hasError)
            AppBanner(
              message:
                  'לא הצלחנו לטעון את ${desk ? 'הזמנים של המקעקע' : 'זמני האמן/ית'}. אפשר לקבוע את הסשן מאוחר יותר מהפרויקט.',
              tone: FeedbackTone.warning,
            )
          else
            desk ? const ChoiceRowsSkeleton(rows: 4) : const AppSkeleton.block(height: 200),
          if (_problem != null) ...[
            const SizedBox(height: Space.md),
            AppBanner(message: _problem!, tone: FeedbackTone.danger),
          ],
        ],
      ),
      footer: desk
          ? SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runSpacing: Space.sm,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: Space.sm,
                    children: [
                      AppButton(label: next, onPressed: book),
                      AppButton(
                        label: 'אחר כך',
                        style: AppButtonStyle.tertiary,
                        onPressed: later,
                      ),
                    ],
                  ),
                  AppButton(
                    label: 'זה היה הסשן האחרון',
                    style: AppButtonStyle.tertiary,
                    onPressed: wasLast,
                  ),
                ],
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AppButton(label: next, expand: true, onPressed: book),
                const SizedBox(height: Space.sm),
                Row(
                  children: [
                    Expanded(
                      child: AppButton(
                        label: 'אחר כך',
                        style: AppButtonStyle.tertiary,
                        expand: true,
                        onPressed: later,
                      ),
                    ),
                    const SizedBox(width: Space.sm),
                    Expanded(
                      child: AppButton(
                        label: 'זה היה הסשן האחרון',
                        style: AppButtonStyle.tertiary,
                        expand: true,
                        onPressed: wasLast,
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

/// After the session was closed as the project's last: offers to mark the project completed instead of booking another.
class LastSessionClosedOffer extends ConsumerStatefulWidget {
  const LastSessionClosedOffer({
    super.key,
    required this.projectId,
    required this.number,
    required this.price,
    this.done,
    this.estimate,
  });
  final String projectId;

  /// The number of the session that was closed.
  final int number;
  final int? price;
  final int? done;
  final int? estimate;

  @override
  ConsumerState<LastSessionClosedOffer> createState() => _OfferState();
}

class _OfferState extends ConsumerState<LastSessionClosedOffer> {
  bool _busy = false;
  String? _problem;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final done = widget.done;
    final desk = context.onDesk;
    const question = 'לסמן את הפרויקט כהושלם?';
    final closed = _ClosedHeader(
      title: _closedTitle(widget.number, widget.price),
      subtitle: done == null
          ? 'סימנת שזה הסשן האחרון'
          : (widget.estimate == null
                ? '$done סשנים הושלמו'
                : '$done מתוך ~${widget.estimate} סשנים הושלמו'),
    );
    return CalSheetFrame(
      title: desk ? question : _closedTitle(widget.number, widget.price),
      header: desk ? null : closed,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (desk) ...[
            closed,
            const SizedBox(height: Space.lg),
          ] else ...[
            Text(
              question,
              style: AppText.titleSmall.copyWith(color: c.textPrimary),
            ),
            const SizedBox(height: Space.sm),
          ],
          Text(
            'זה היה הסשן האחרון, אז אין צורך לקבוע עוד סשן. אפשר לפתוח את הפרויקט מחדש בכל שלב.',
            style: context.under.copyWith(color: c.textSecondary),
          ),
          if (_problem != null) ...[
            const SizedBox(height: Space.md),
            AppBanner(message: _problem!, tone: FeedbackTone.danger),
          ],
        ],
      ),
      footer: SheetActions(
        primaryLabel: 'סימון הפרויקט כהושלם',
        onPrimary: _busy
            ? null
            : () async {
                setState(() {
                  _busy = true;
                  _problem = null;
                });
                try {
                  await ref
                      .read(projectActionsProvider)
                      .complete(widget.projectId);
                  if (context.mounted) {
                    AppToast.show(context, 'הפרויקט סומן כהושלם', done: true);
                    Navigator.pop(context);
                  }
                } catch (e) {
                  if (mounted) setState(() => _problem = _error(e));
                } finally {
                  if (mounted) setState(() => _busy = false);
                }
              },
        secondaryLabel: 'אחר כך',
        onSecondary: () => Navigator.pop(context),
      ),
    );
  }
}
