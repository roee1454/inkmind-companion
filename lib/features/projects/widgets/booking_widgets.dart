import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../calendar/logic/calendar_format.dart';
import '../../calendar/logic/calendar_slots.dart';
import '../../calendar/modals/calendar_sheet_frame.dart' show CalFieldLabel;
import '../../calendar/modals/calendar_sheets.dart'
    show ConflictNotice, SlotPicker;
import '../logic/booking_logic.dart';
import '../state/booking_state.dart';
import 'project_widgets.dart' show DeskChoiceRow;

/// "What to do next" at the top of a project that has nothing planned: accent for the first session, amber when a
/// project in progress has gone quiet. Tapping it opens the booking sheet.
class NextStepCard extends StatelessWidget {
  const NextStepCard({
    super.key,
    required this.title,
    required this.description,
    this.warning = false,
    this.onTap,
  });
  final String title;
  final String description;

  /// The amber variant: the project is waiting on a session nobody booked.
  final bool warning;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final bg = warning ? c.bgWarningSubtle : c.bgAccentSubtle;
    final tone = warning ? c.textWarning : c.textLink;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      semanticLabel: title,
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(
            color: warning ? c.textWarning : c.borderFocus,
            width: Strokes.thin,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppGlyphIcon(warning ? AppIcons.clock : AppIcons.sparkle, color: tone),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: Space.xs),
                  Text(
                    description,
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (onTap != null) AppGlyphIcon(AppIcons.forward, color: tone),
          ],
        ),
      ),
    );
  }
}

/// A time the user picked for the new session, and whether it clashes with something.
class SlotChoice {
  const SlotChoice({
    required this.start,
    required this.minutes,
    this.conflict,
    this.allowException = false,
  });
  final DateTime start;
  final int minutes;

  /// Why the time cannot be booked without an exception; null when it is free.
  final String? conflict;
  final bool allowException;

  String get text => '${shortDate(dateOnly(start))}, ${hhmm(start)}';
}

/// The artist's nearest free times as a list of radio rows, "another time" for any other day, and the session's length.
/// Reports the chosen time (or null while none is chosen) to [onChanged]; the first suggestion starts selected. Give it a
/// new key when [suggestions] change.
class SessionSlotChooser extends ConsumerStatefulWidget {
  const SessionSlotChooser({
    super.key,
    required this.booking,
    required this.suggestions,
    required this.onChanged,
  });
  final BookingContext booking;
  final List<SuggestedSlot> suggestions;
  final ValueChanged<SlotChoice?> onChanged;

  @override
  ConsumerState<SessionSlotChooser> createState() => _ChooserState();
}

class _ChooserState extends ConsumerState<SessionSlotChooser> {
  int _index = 0;
  bool _other = false, _allow = false;
  DateTime? _day;
  int? _minutes;

  BookingContext get _b => widget.booking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  DateTime get _otherDay =>
      _day ??
      (widget.suggestions.isEmpty
          ? dateOnly(DateTime.now())
          : widget.suggestions.first.day);

  String? get _conflict => !_other || _minutes == null
      ? null
      : conflictReason(_b.data, _otherDay, _b.staffId, _minutes!, _b.minutes);

  SlotChoice? _choice() {
    if (_other) {
      final m = _minutes;
      if (m == null) return null;
      final d = _otherDay;
      return SlotChoice(
        start: DateTime(d.year, d.month, d.day, m ~/ 60, m % 60),
        minutes: _b.minutes,
        conflict: _conflict,
        allowException: _allow,
      );
    }
    if (widget.suggestions.isEmpty) return null;
    return SlotChoice(
      start: widget.suggestions[_index].start,
      minutes: _b.minutes,
    );
  }

  void _report() => widget.onChanged(_choice());

  void _update(VoidCallback change) {
    setState(change);
    _report();
  }

  /// The day and the hour of "another time".
  List<Widget> _otherTime(BuildContext context, DateTime day) => [
    AppSelectField(
      label: 'תאריך',
      value: longDate(day),
      leadingIcon: AppIcons.calendar,
      onTap: () async {
        final d = await showAppDatePicker(context, initial: day);
        if (d != null && mounted) {
          _update(() {
            _day = dateOnly(d);
            _minutes = null;
          });
        }
      },
    ),
    const SizedBox(height: Space.lg),
    SlotPicker(
      day: day,
      staffId: _b.staffId,
      minutes: _b.minutes,
      data: _b.data,
      selected: _minutes,
      onChanged: (m) => _update(() => _minutes = m),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final s = widget.suggestions;
    final day = _otherDay;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalFieldLabel('מועדים פנויים אצל ${_b.artistName}'),
        if (s.isEmpty)
          Text(
            'לא נמצאו מועדים פנויים בתקופה הקרובה. אפשר לבחור מועד אחר.',
            style: AppText.bodySmall.copyWith(color: c.textSecondary),
          )
        else
          for (var i = 0; i < s.length; i++) ...[
            SlotRadioRow(
              slot: s[i],
              minutes: _b.minutes,
              selected: !_other && i == _index,
              nearest: i == 0,
              onTap: () => _update(() {
                _index = i;
                _other = false;
              }),
            ),
            if (!desk) const SizedBox(height: Space.sm),
          ],
        if (desk) ...[
          if (s.isEmpty) const SizedBox(height: Space.sm),
          DeskChoiceRow(
            title: 'מועד אחר',
            subtitle: 'בחירת יום ושעה',
            selected: _other,
            onTap: () => _update(() => _other = true),
          ),
        ] else ...[
          const SizedBox(height: Space.xs),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AppOptionToggle(
              label: 'מועד אחר',
              selected: _other,
              onChanged: (v) => _update(() => _other = v),
            ),
          ),
        ],
        if (_other) ...[
          SizedBox(height: desk ? Space.sm : Space.lg),
          if (desk)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.inset,
                borderRadius: Radii.circular(Radii.inner),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _otherTime(context, day),
              ),
            )
          else
            ..._otherTime(context, day),
          ConflictNotice(
            reason: _conflict,
            allow: _allow,
            onAllow: (v) => _update(() => _allow = v),
          ),
        ],
        const SizedBox(height: Space.lg),
        Row(
          children: [
            AppGlyphIcon(AppIcons.clock, size: Sizes.iconSm, color: c.iconSecondary),
            const SizedBox(width: Space.sm),
            Expanded(
              child: Text(
                _b.copied
                    ? 'משך: ${duration(_b.minutes)}, כמו הסשן הקודם'
                    : 'משך: ${duration(_b.minutes)}',
                style: AppText.bodySmall.copyWith(color: c.textSecondary),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One suggested time: a radio, when it is and how long it lasts. The selected row is accent-tinted, on a phone with a blue
/// border.
class SlotRadioRow extends StatelessWidget {
  const SlotRadioRow({
    super.key,
    required this.slot,
    required this.minutes,
    required this.selected,
    required this.onTap,
    this.nearest = false,
  });
  final SuggestedSlot slot;
  final int minutes;
  final bool selected;
  final bool nearest;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final end = slot.start.add(Duration(minutes: minutes));
    final length = '${duration(minutes)} · ${timeRange(slot.start, end)}';
    const closest = StatusBadge(
      label: 'הכי קרוב',
      tone: StatusTone.info,
      dot: false,
    );
    if (context.onDesk) {
      return DeskChoiceRow(
        title: slot.text,
        subtitle: length,
        trailing: nearest ? closest : null,
        selected: selected,
        onTap: onTap,
      );
    }
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.md,
      wash: true,
      semanticLabel: slot.text,
      builder: (_, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: const EdgeInsets.symmetric(
          horizontal: Space.lg,
          vertical: Space.md,
        ),
        decoration: BoxDecoration(
          color: selected
              ? c.bgAccentSubtle
              : (pressed ? c.bgSubtle : c.bgSurface),
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(
            color: selected ? c.borderFocus : c.borderDefault,
            width: Strokes.thin,
          ),
        ),
        child: Row(
          children: [
            AppRadio(selected: selected),
            const SizedBox(width: Space.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    slot.text,
                    style: AppText.labelLarge.copyWith(color: c.textPrimary),
                  ),
                  Text(
                    length,
                    style: AppText.caption.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
            if (nearest) closest,
          ],
        ),
      ),
    );
  }
}
