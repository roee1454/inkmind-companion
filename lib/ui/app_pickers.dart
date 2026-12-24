import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_desk.dart';
import 'app_glyph.dart';
import 'app_icons.dart';
import 'app_overlays.dart';
import 'app_picker_popover.dart';
import 'app_text_field.dart';
import 'app_wheel.dart';
import 'pressable.dart';

String formatTime(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

/// Box showing a time; tap opens the time picker sheet.
class AppTimeField extends StatelessWidget {
  const AppTimeField({
    super.key,
    required this.value,
    required this.onChanged,
    this.enabled = true,
    this.width = 96,
    this.minuteStep = 5,
    this.title = 'בחירת שעה',
  });

  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;
  final bool enabled;
  final double width;
  final int minuteStep;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      semanticLabel: title,
      onTap: enabled
          ? () async {
              final picked = await showAppTimePicker(
                context,
                initial: value,
                title: title,
                minuteStep: minuteStep,
              );
              if (picked != null) onChanged(picked);
            }
          : null,
      builder: (_, pressed) => Container(
        width: width,
        height: Sizes.controlMd - 4,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? c.bgSurface : c.bgSubtle,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(
            color: !enabled
                ? c.borderDefault
                : pressed
                ? c.borderFocus
                : c.borderStrong,
            width: pressed && enabled ? Strokes.thick : Strokes.thin,
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            formatTime(value),
            style: AppText.labelLarge.copyWith(color: enabled ? c.textPrimary : c.textDisabled),
          ),
        ),
      ),
    );
  }
}

/// One field that shows "from – to" and opens the time range picker.
class AppTimeRangeField extends StatelessWidget {
  const AppTimeRangeField({
    super.key,
    required this.from,
    required this.to,
    required this.onChanged,
    this.enabled = true,
    this.width = 168,
    this.minuteStep = 5,
    this.title = 'שעות פעילות',
  });

  final TimeOfDay from;
  final TimeOfDay to;
  final void Function(TimeOfDay from, TimeOfDay to) onChanged;
  final bool enabled;
  final double width;
  final int minuteStep;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      semanticLabel: title,
      onTap: enabled
          ? () async {
              final picked = await showAppTimeRangePicker(context, start: from, end: to, title: title, minuteStep: minuteStep);
              if (picked != null) onChanged(picked.$1, picked.$2);
            }
          : null,
      builder: (_, pressed) => Container(
        width: width,
        height: Sizes.controlMd - 4,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: enabled ? c.bgSurface : c.bgSubtle,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(
            color: !enabled ? c.borderDefault : pressed ? c.borderFocus : c.borderStrong,
            width: pressed && enabled ? Strokes.thick : Strokes.thin,
          ),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            '${formatTime(from)} – ${formatTime(to)}',
            style: AppText.labelLarge.copyWith(color: enabled ? c.textPrimary : c.textDisabled),
          ),
        ),
      ),
    );
  }
}

/// "Start" and "End" tabs above a time wheel.
class AppRangeTabs extends StatelessWidget {
  const AppRangeTabs({
    super.key,
    required this.start,
    required this.end,
    required this.activeIndex,
    required this.onChanged,
    this.startLabel = 'התחלה',
    this.endLabel = 'סיום',
  });

  final TimeOfDay start;
  final TimeOfDay end;
  final int activeIndex;
  final ValueChanged<int> onChanged;
  final String startLabel;
  final String endLabel;

  @override
  Widget build(BuildContext context) {
    final entries = [(startLabel, start), (endLabel, end)];
    return Row(
      children: [
        for (var i = 0; i < entries.length; i++) ...[
          if (i > 0) const SizedBox(width: Space.sm),
          Expanded(
            child: _RangeTab(
              label: entries[i].$1,
              time: entries[i].$2,
              active: i == activeIndex,
              onTap: () => onChanged(i),
            ),
          ),
        ],
      ],
    );
  }
}

class _RangeTab extends StatelessWidget {
  const _RangeTab({required this.label, required this.time, required this.active, required this.onTap});

  final String label;
  final TimeOfDay time;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Pressable(
      onTap: onTap,
      semanticLabel: label,
      builder: (_, _) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        height: 60,
        decoration: BoxDecoration(
          color: active ? c.bgAccentSubtle : Colors.transparent,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(
            color: active ? c.borderFocus : c.borderDefault,
            width: active ? Strokes.thick : Strokes.thin,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: AppText.labelSmall.copyWith(color: active ? c.textSecondary : c.textTertiary)),
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(
                formatTime(time),
                style: AppText.labelLarge.copyWith(color: active ? c.textBrand : c.textPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AppSlot {
  const AppSlot(this.time, {this.taken = false});

  final String time;

  /// Already booked: shown but not selectable.
  final bool taken;
}

/// Grid of bookable times; three to a row.
class AppSlotGrid extends StatelessWidget {
  const AppSlotGrid({
    super.key,
    required this.slots,
    required this.selected,
    required this.onSelected,
    this.columns = 3,
  });

  final List<AppSlot> slots;
  final String? selected;
  final ValueChanged<String> onSelected;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final rows = <List<AppSlot>>[
      for (var i = 0; i < slots.length; i += columns) slots.sublist(i, (i + columns).clamp(0, slots.length)),
    ];
    return Column(
      children: [
        for (final row in rows) ...[
          Row(
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) const SizedBox(width: Space.sm),
                Expanded(
                  child: i < row.length
                      ? _SlotChip(
                          slot: row[i],
                          selected: row[i].time == selected,
                          onTap: () => onSelected(row[i].time),
                          colors: c,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
          if (row != rows.last) SizedBox(height: context.onDesk ? Space.sm : Space.md),
        ],
      ],
    );
  }
}

class _SlotChip extends StatelessWidget {
  const _SlotChip({required this.slot, required this.selected, required this.onTap, required this.colors});

  final AppSlot slot;
  final bool selected;
  final VoidCallback onTap;
  final AppColors colors;

  @override
  Widget build(BuildContext context) {
    final c = colors;
    final taken = slot.taken;
    // On a card a free hour is a quiet tile, and one that is taken only its struck-through words.
    final desk = context.onDesk;
    return Pressable(
      onTap: taken ? null : onTap,
      semanticLabel: slot.time,
      builder: (_, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: desk ? 36 : Sizes.controlMd - 4,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: taken
              ? (desk ? Colors.transparent : c.bgSubtle)
              : selected
              ? (pressed ? c.actionPrimaryPressed : c.actionPrimary)
              : (pressed ? c.bgSubtle : desk ? context.inset : c.bgSurface),
          borderRadius: Radii.circular(Radii.md),
          border: (taken || selected || desk) ? null : Border.all(color: c.borderStrong),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Text(
            slot.time,
            style: AppText.labelLarge.copyWith(
              color: taken
                  ? c.textDisabled
                  : selected
                  ? c.textOnPrimary
                  : c.textPrimary,
              decoration: taken && desk ? TextDecoration.lineThrough : null,
            ),
          ),
        ),
      ),
    );
  }
}

/// Modal sheet that edits a draft value and returns it on confirm.
Future<T?> showAppPickerSheet<T>(
  BuildContext context, {
  required String title,
  String? subtitle,
  required T initial,
  required Widget Function(BuildContext context, T value, ValueChanged<T> set) bodyBuilder,
  String confirmLabel = 'אישור',
  String cancelLabel = 'ביטול',
}) {
  return showAdaptiveSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    constraints: sheetConstraints(context),
    builder: (sheetContext) => _PickerSheet<T>(
      title: title,
      subtitle: subtitle,
      initial: initial,
      bodyBuilder: bodyBuilder,
      confirmLabel: confirmLabel,
      cancelLabel: cancelLabel,
    ),
  );
}

class _PickerSheet<T> extends StatefulWidget {
  const _PickerSheet({
    required this.title,
    required this.subtitle,
    required this.initial,
    required this.bodyBuilder,
    required this.confirmLabel,
    required this.cancelLabel,
  });

  final String title;
  final String? subtitle;
  final T initial;
  final Widget Function(BuildContext, T, ValueChanged<T>) bodyBuilder;
  final String confirmLabel;
  final String cancelLabel;

  @override
  State<_PickerSheet<T>> createState() => _PickerSheetState<T>();
}

class _PickerSheetState<T> extends State<_PickerSheet<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) {
    if (context.onDesk) {
      return AppSheetFrame(
        title: widget.title,
        subtitle: widget.subtitle,
        body: widget.bodyBuilder(context, _value, (v) => setState(() => _value = v)),
        footer: SheetActions(
          primaryLabel: widget.confirmLabel,
          onPrimary: () => Navigator.of(context).pop(_value),
          secondaryLabel: widget.cancelLabel,
          onSecondary: () => Navigator.of(context).pop(),
        ),
      );
    }
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(Space.lg, 0, Space.lg, Space.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetHeader(title: widget.title, subtitle: widget.subtitle),
            const SizedBox(height: Space.lg),
            widget.bodyBuilder(context, _value, (v) => setState(() => _value = v)),
            const SizedBox(height: Space.lg),
            SheetActions(
              primaryLabel: widget.confirmLabel,
              onPrimary: () => Navigator.of(context).pop(_value),
              secondaryLabel: widget.cancelLabel,
              onSecondary: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

Future<TimeOfDay?> showAppTimePicker(
  BuildContext context, {
  required TimeOfDay initial,
  String title = 'בחירת שעה',
  int minuteStep = 5,
}) => showAppPickerSheet<TimeOfDay>(
  context,
  title: title,
  initial: initial,
  bodyBuilder: (_, value, set) => TimeWheel(value: value, onChanged: set, minuteStep: minuteStep),
);

/// Start and end time in one sheet. Returns null when cancelled.
Future<(TimeOfDay, TimeOfDay)?> showAppTimeRangePicker(
  BuildContext context, {
  required TimeOfDay start,
  required TimeOfDay end,
  String title = 'שעות פעילות',
  int minuteStep = 5,
}) => showAppPickerSheet<(TimeOfDay, TimeOfDay, int)>(
  context,
  title: title,
  initial: (start, end, 0),
  bodyBuilder: (_, value, set) {
    final (s, e, active) = value;
    return Column(
      children: [
        AppRangeTabs(start: s, end: e, activeIndex: active, onChanged: (i) => set((s, e, i))),
        const SizedBox(height: Space.md),
        TimeWheel(
          // The wheel keeps its own scroll position, so a key per tab resets it.
          key: ValueKey(active),
          value: active == 0 ? s : e,
          minuteStep: minuteStep,
          onChanged: (t) => set(active == 0 ? (t, e, active) : (s, t, active)),
        ),
      ],
    );
  },
).then((r) => r == null ? null : (r.$1, r.$2));

/// A field that holds a day. On a computer the month opens under it, and a press on a day chooses it and closes; on a phone
/// it opens the sheet with the wheel.
class AppDateField extends StatelessWidget {
  const AppDateField({
    super.key,
    this.label,
    this.hint = 'בחירת תאריך',
    required this.value,
    required this.text,
    required this.onChanged,
    this.title = 'בחירת תאריך',
    this.firstYear,
    this.lastYear,
    this.opensAt,
    this.enabled = true,
    this.errorText,
    this.leadingIcon = AppIcons.calendar,
  });

  final String? label;
  final String hint;

  /// Null while no day is chosen.
  final DateTime? value;

  /// How the chosen day reads in the field.
  final String Function(DateTime day) text;
  final ValueChanged<DateTime> onChanged;

  /// Of the phone's sheet.
  final String title;

  /// The years on offer: from last year to three years ahead when null. The chosen day's own year is always among them.
  final int? firstYear;
  final int? lastYear;

  /// The day the picker opens on instead of the chosen one, such as today for a day that has passed.
  final DateTime? opensAt;
  final bool enabled;
  final String? errorText;

  /// On a phone. A computer's field has the calendar at its end.
  final AppGlyph? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    final shown = value == null ? null : text(value);
    final from = opensAt ?? value ?? DateTime.now();
    final first = _least(firstYear ?? from.year - 1, from.year);
    final last = _most(lastYear ?? from.year + 3, from.year);
    if (!context.onDesk) {
      return AppSelectField(
        label: label,
        hint: hint,
        value: shown,
        leadingIcon: leadingIcon,
        enabled: enabled,
        errorText: errorText,
        onTap: () async {
          final picked = await showAppDatePicker(context, initial: from, firstYear: first, lastYear: last, title: title);
          if (picked != null) onChanged(DateUtils.dateOnly(picked));
        },
      );
    }
    return AppPopover(
      panel: (context, close) => AppDateGrid(
        value: value,
        opensAt: from,
        first: DateTime(first),
        last: DateTime(last, 12, 31),
        onChanged: (day) {
          close();
          onChanged(day);
        },
      ),
      builder: (context, toggle, open) => AppSelectField(
        label: label,
        hint: hint,
        value: shown,
        endIcon: AppIcons.calendar,
        open: open,
        enabled: enabled,
        errorText: errorText,
        onTap: toggle,
      ),
    );
  }

  static int _least(int a, int b) => a < b ? a : b;
  static int _most(int a, int b) => a > b ? a : b;
}

/// The day picker in a sheet or a dialog of its own, for a place that has no field. A field is an [AppDateField].
Future<DateTime?> showAppDatePicker(
  BuildContext context, {
  required DateTime initial,
  int? firstYear,
  int? lastYear,
  String title = 'בחירת תאריך',
}) => showAppPickerSheet<DateTime>(
  context,
  title: title,
  initial: initial,
  bodyBuilder: (context, value, set) {
    final from = firstYear ?? initial.year - 1;
    final to = lastYear ?? initial.year + 3;
    return context.onDesk
        ? Center(child: AppDateGrid(value: value, onChanged: set, first: DateTime(from), last: DateTime(to, 12, 31)))
        : DateWheel(value: value, onChanged: set, firstYear: from, lastYear: to);
  },
);

Future<DateTime?> showAppMonthPicker(
  BuildContext context, {
  required DateTime initial,
  int? firstYear,
  int? lastYear,
  String title = 'בחירת חודש',
}) => showAppPickerSheet<DateTime>(
  context,
  title: title,
  initial: DateTime(initial.year, initial.month),
  bodyBuilder: (_, value, set) => MonthWheel(
    value: value,
    onChanged: set,
    firstYear: firstYear ?? initial.year - 2,
    lastYear: lastYear ?? initial.year + 2,
  ),
);

/// Pick one free slot of a day. Returns the slot text, e.g. "09:30".
Future<String?> showAppTimeSlotsPicker(
  BuildContext context, {
  required List<AppSlot> slots,
  String? selected,
  String title = 'בחירת שעה',
  String? subtitle,
}) => showAppPickerSheet<String?>(
  context,
  title: title,
  subtitle: subtitle,
  initial: selected,
  bodyBuilder: (_, value, set) => AppSlotGrid(slots: slots, selected: value, onSelected: set),
);
