import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class PickersSection extends StatefulWidget {
  const PickersSection({super.key});

  @override
  State<PickersSection> createState() => _PickersSectionState();
}

class _PickersSectionState extends State<PickersSection> {
  TimeOfDay _time = const TimeOfDay(hour: 14, minute: 30);
  DateTime _date = DateTime(2026, 11, 12);
  DateTime _month = DateTime(2026, 11);
  TimeOfDay _start = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _end = const TimeOfDay(hour: 17, minute: 30);
  int _rangeTab = 0;
  String? _slot = '11:30';
  String _last = '';

  static const _slots = [
    AppSlot('09:00'),
    AppSlot('09:30'),
    AppSlot('10:00', taken: true),
    AppSlot('10:30', taken: true),
    AppSlot('11:00'),
    AppSlot('11:30'),
    AppSlot('12:00'),
    AppSlot('12:30', taken: true),
    AppSlot('13:00'),
  ];

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'בוחרים',
      note: 'גלגלות שעה, תאריך וחודש, בורר טווח ובורר שעות פנויות. הגלגלות גוללות בגרירה ובלחיצה.',
      children: [
        PlayDemo(label: 'גלגל שעה · שעות משמאל, דקות מימין', child: TimeWheel(value: _time, minuteStep: 5, onChanged: (t) => setState(() => _time = t))),
        PlayDemo(
          label: 'גלגל תאריך · יום, חודש, שנה',
          child: DateWheel(value: _date, firstYear: 2025, lastYear: 2029, onChanged: (d) => setState(() => _date = d)),
        ),
        PlayDemo(
          label: 'גלגל חודש',
          child: MonthWheel(value: _month, firstYear: 2024, lastYear: 2028, onChanged: (d) => setState(() => _month = d)),
        ),
        PlayDemo(
          label: 'טווח שעות',
          child: Column(
            children: [
              AppRangeTabs(start: _start, end: _end, activeIndex: _rangeTab, onChanged: (i) => setState(() => _rangeTab = i)),
              const SizedBox(height: 12),
              TimeWheel(
                key: ValueKey(_rangeTab),
                value: _rangeTab == 0 ? _start : _end,
                minuteStep: 5,
                onChanged: (t) => setState(() => _rangeTab == 0 ? _start = t : _end = t),
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'שעות פנויות',
          child: AppSlotGrid(slots: _slots, selected: _slot, onSelected: (s) => setState(() => _slot = s)),
        ),
        PlayDemo(
          label: 'שדה שעה',
          child: PlayWrap(
            children: [
              AppTimeField(value: _start, onChanged: (t) => setState(() => _start = t)),
              AppTimeField(value: _end, onChanged: (_) {}, enabled: false),
            ],
          ),
        ),
        PlayDemo(
          label: 'כל בוחר בדף תחתון',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AppButton(
                label: 'בחירת שעה',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final t = await showAppTimePicker(context, initial: _time);
                  if (t != null) setState(() => _last = 'שעה ${formatTime(t)}');
                },
              ),
              AppButton(
                label: 'שעות פעילות',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final r = await showAppTimeRangePicker(context, start: _start, end: _end);
                  if (r != null) setState(() => _last = 'טווח ${formatTime(r.$1)}–${formatTime(r.$2)}');
                },
              ),
              AppButton(
                label: 'בחירת תאריך',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final d = await showAppDatePicker(context, initial: _date);
                  if (d != null) setState(() => _last = 'תאריך ${d.day}.${d.month}.${d.year}');
                },
              ),
              AppButton(
                label: 'בחירת חודש',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final d = await showAppMonthPicker(context, initial: _month);
                  if (d != null) setState(() => _last = 'חודש ${hebrewMonths[d.month - 1]} ${d.year}');
                },
              ),
              AppButton(
                label: 'שעות פנויות',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final s = await showAppTimeSlotsPicker(context, slots: _slots, selected: _slot, subtitle: 'יום חמישי, 12 בנובמבר');
                  if (s != null) setState(() => _last = 'משבצת $s');
                },
              ),
              if (_last.isNotEmpty) Text('נבחר: $_last'),
            ],
          ),
        ),
      ],
    );
  }
}
