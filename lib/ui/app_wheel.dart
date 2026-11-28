import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

const double wheelItemExtent = 44;
const double wheelHeight = 220;

const hebrewMonths = [
  'ינואר',
  'פברואר',
  'מרץ',
  'אפריל',
  'מאי',
  'יוני',
  'יולי',
  'אוגוסט',
  'ספטמבר',
  'אוקטובר',
  'נובמבר',
  'דצמבר',
];

enum WheelKind { number, label }

/// One scrolling column. The selected row is big and bold, its neighbours
/// fade out with distance.
class WheelColumn extends StatefulWidget {
  const WheelColumn({
    super.key,
    required this.itemCount,
    required this.selectedIndex,
    required this.onChanged,
    required this.labelOf,
    this.looping = false,
    this.kind = WheelKind.number,
  });

  final int itemCount;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final String Function(int index) labelOf;
  final bool looping;
  final WheelKind kind;

  @override
  State<WheelColumn> createState() => _WheelColumnState();
}

class _WheelColumnState extends State<WheelColumn> {
  late final FixedExtentScrollController _controller = FixedExtentScrollController(
    initialItem: widget.selectedIndex,
  );
  late int _selected = widget.selectedIndex;

  @override
  void didUpdateWidget(WheelColumn old) {
    super.didUpdateWidget(old);
    if (widget.selectedIndex != _selected && widget.selectedIndex != old.selectedIndex) {
      _selected = widget.selectedIndex;
      if (_controller.hasClients) _controller.jumpToItem(_selected);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  int _distance(int index) {
    var d = (index - _selected).abs();
    if (widget.looping) d = d > widget.itemCount ~/ 2 ? widget.itemCount - d : d;
    return d;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget item(BuildContext context, int index) {
      if (!widget.looping && (index < 0 || index >= widget.itemCount)) return const SizedBox.shrink();
      final i = widget.looping ? index % widget.itemCount : index;
      final d = _distance(i);
      final number = widget.kind == WheelKind.number;
      final (TextStyle style, Color color) = switch (d) {
        0 => (number ? AppText.wheelNumberSelected : AppText.wheelLabelSelected, c.textBrand),
        1 => (number ? AppText.wheelNumberNear : AppText.wheelLabelNear, c.textSecondary),
        _ => (number ? AppText.wheelNumberFar : AppText.wheelLabelFar, c.textTertiary),
      };
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => _controller.animateToItem(
          index,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        ),
        child: Center(
          child: Text(widget.labelOf(i), style: style.copyWith(color: color), maxLines: 1),
        ),
      );
    }

    return SizedBox(
      height: wheelHeight,
      child: ListWheelScrollView.useDelegate(
        controller: _controller,
        itemExtent: wheelItemExtent,
        diameterRatio: 100,
        perspective: 0.0001,
        physics: const FixedExtentScrollPhysics(),
        onSelectedItemChanged: (index) {
          final i = widget.looping ? index % widget.itemCount : index;
          HapticFeedback.selectionClick();
          setState(() => _selected = i);
          widget.onChanged(i);
        },
        childDelegate: widget.looping
            ? ListWheelChildLoopingListDelegate(
                children: [for (var i = 0; i < widget.itemCount; i++) Builder(builder: (ctx) => item(ctx, i))],
              )
            : ListWheelChildBuilderDelegate(builder: item, childCount: widget.itemCount),
      ),
    );
  }
}

/// Highlight behind the middle row of a wheel.
class WheelBand extends StatelessWidget {
  const WheelBand({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      height: wheelItemExtent,
      decoration: BoxDecoration(
        color: context.colors.bgAccentSubtle,
        borderRadius: Radii.circular(Radii.md),
      ),
    ),
  );
}

String _two(int n) => n.toString().padLeft(2, '0');

/// Hours and minutes. Hours sit on the left, minutes on the right, in every
/// language, as in the design.
class TimeWheel extends StatelessWidget {
  const TimeWheel({super.key, required this.value, required this.onChanged, this.minuteStep = 1});

  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onChanged;
  final int minuteStep;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final minuteCount = 60 ~/ minuteStep;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          const Positioned.fill(child: WheelBand()),
          Row(
            children: [
              Expanded(
                child: WheelColumn(
                  itemCount: 24,
                  selectedIndex: value.hour,
                  looping: true,
                  labelOf: _two,
                  onChanged: (h) => onChanged(TimeOfDay(hour: h, minute: value.minute)),
                ),
              ),
              SizedBox(
                width: Space.xl,
                height: wheelHeight,
                child: Center(
                  child: Text(':', style: AppText.wheelNumberSelected.copyWith(color: c.textBrand)),
                ),
              ),
              Expanded(
                child: WheelColumn(
                  itemCount: minuteCount,
                  selectedIndex: (value.minute ~/ minuteStep).clamp(0, minuteCount - 1),
                  looping: true,
                  labelOf: (i) => _two(i * minuteStep),
                  onChanged: (m) => onChanged(TimeOfDay(hour: value.hour, minute: m * minuteStep)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Day, month and year, day on the right.
class DateWheel extends StatelessWidget {
  const DateWheel({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstYear,
    required this.lastYear,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final int firstYear;
  final int lastYear;

  DateTime _with({int? year, int? month, int? day}) {
    final y = year ?? value.year;
    final m = month ?? value.month;
    final d = (day ?? value.day).clamp(1, daysInMonth(y, m));
    return DateTime(y, m, d);
  }

  @override
  Widget build(BuildContext context) {
    final days = daysInMonth(value.year, value.month);
    return Stack(
      children: [
        const Positioned.fill(child: WheelBand()),
        Row(
          children: [
            Expanded(
              flex: 84,
              child: WheelColumn(
                key: ValueKey('day$days'),
                itemCount: days,
                selectedIndex: value.day - 1,
                labelOf: (i) => '${i + 1}',
                onChanged: (i) => onChanged(_with(day: i + 1)),
              ),
            ),
            Expanded(
              flex: 140,
              child: WheelColumn(
                itemCount: 12,
                selectedIndex: value.month - 1,
                looping: true,
                kind: WheelKind.label,
                labelOf: (i) => hebrewMonths[i],
                onChanged: (i) => onChanged(_with(month: i + 1)),
              ),
            ),
            Expanded(
              flex: 108,
              child: WheelColumn(
                itemCount: lastYear - firstYear + 1,
                selectedIndex: value.year - firstYear,
                labelOf: (i) => '${firstYear + i}',
                onChanged: (i) => onChanged(_with(year: firstYear + i)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Month and year (billing periods, reports).
class MonthWheel extends StatelessWidget {
  const MonthWheel({
    super.key,
    required this.value,
    required this.onChanged,
    required this.firstYear,
    required this.lastYear,
  });

  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  final int firstYear;
  final int lastYear;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: WheelBand()),
        Row(
          children: [
            Expanded(
              flex: 200,
              child: WheelColumn(
                itemCount: 12,
                selectedIndex: value.month - 1,
                looping: true,
                kind: WheelKind.label,
                labelOf: (i) => hebrewMonths[i],
                onChanged: (i) => onChanged(DateTime(value.year, i + 1)),
              ),
            ),
            Expanded(
              flex: 132,
              child: WheelColumn(
                itemCount: lastYear - firstYear + 1,
                selectedIndex: value.year - firstYear,
                labelOf: (i) => '${firstYear + i}',
                onChanged: (i) => onChanged(DateTime(firstYear + i, value.month)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
