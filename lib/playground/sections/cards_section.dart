import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class CardsSection extends StatefulWidget {
  const CardsSection({super.key});

  @override
  State<CardsSection> createState() => _CardsSectionState();
}

class _CardsSectionState extends State<CardsSection> {
  int? _preset = 200;
  bool _open = true;
  bool _sundayActive = true;
  bool _fridayActive = false;
  TimeOfDay _from = const TimeOfDay(hour: 9, minute: 0);
  TimeOfDay _to = const TimeOfDay(hour: 17, minute: 0);

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'כרטיסים ותהליכים',
      children: [
        PlayDemo(
          label: 'כרטיס תור · כל הסטטוסים',
          child: Column(
            spacing: 12,
            children: [
              AppointmentCard(time: '14:30 – 16:00', clientName: 'דנה לוי', service: 'קעקוע בינוני · יואב', status: AppointmentStatus.confirmed, deposit: 1250, onTap: () {}),
              const AppointmentCard(time: '17:00 – 18:00', clientName: 'רון כהן', service: 'ייעוץ · יואב', status: AppointmentStatus.pending, deposit: 300),
              const AppointmentCard(time: '10:00 – 11:30', clientName: 'מאיה אברהם', service: 'קעקוע קטן · נועה', status: AppointmentStatus.cancelled),
              const AppointmentCard(time: '09:00 – 10:00', clientName: 'איתי שמש', service: 'תיקון · נועה', status: AppointmentStatus.completed, deposit: 150),
              const AppointmentCard(time: '15:00 – 16:00', clientName: 'יוסי כהן', service: 'תיקון · נועה', status: AppointmentStatus.confirmed, blackened: true),
              const AppointmentCard(time: '12:00 – 13:00', clientName: 'נועם בר', service: 'קעקוע גדול · יואב', status: AppointmentStatus.noShow),
            ],
          ),
        ),
        const PlayDemo(
          label: 'בלוק ביומן',
          child: Column(
            spacing: 8,
            children: [
              EventBlock(title: 'דנה לוי', time: '09:00 – 10:00', status: EventStatus.confirmed, compact: true),
              EventBlock(title: 'רון כהן', time: '10:30 – 12:00', status: EventStatus.pending, subtitle: 'קעקוע בינוני'),
              EventBlock(title: 'מאיה אברהם', time: '13:00 – 14:00', status: EventStatus.cancelled, subtitle: 'קעקוע קטן'),
              EventBlock(title: 'יוסי כהן', time: '15:00 – 16:00', status: EventStatus.confirmed, subtitle: 'תיקון', warning: true),
              EventBlock(title: 'חג', time: 'כל היום', status: EventStatus.closure, subtitle: 'הסטודיו סגור'),
            ],
          ),
        ),
        PlayDemo(
          label: 'רשת שעות (מחשב)',
          child: SizedBox(
            height: 360,
            child: TimeGrid(
              startHour: 10,
              endHour: 16,
              now: (column: 1, minutes: 12 * 60 + 20),
              columns: [
                TimeGridColumn(title: 'ראשון', subtitle: '21.12', note: '3 תורים', events: [
                  TimeGridEvent(start: 600, end: 690, title: 'דנה לוי', subtitle: 'סשן 1 מתוך 2 · ורד על הירך', colorKey: 'yoav', onTap: () {}),
                  TimeGridEvent(start: 800, end: 880, title: 'יוסי כהן', subtitle: 'ייעוץ', colorKey: 'noa', warning: true, onTap: () {}),
                  TimeGridEvent(start: 660, end: 780, title: 'רון כהן', subtitle: 'סשן 1 · כתובת על הצלע', colorKey: 'noa', tentative: true, onTap: () {}),
                ]),
                TimeGridColumn(title: 'שני', subtitle: '22.12', highlighted: true, note: 'תור אחד', events: [
                  TimeGridEvent(start: 720, end: 900, title: 'מאיה אברהם', subtitle: 'סשן 2 מתוך 3 · שרוול מלא', colorKey: 'yoav', onTap: () {}),
                  const TimeGridEvent(start: 600, end: 660, title: 'הפסקה', blocked: true),
                ]),
                const TimeGridColumn(title: 'שלישי', subtitle: '23.12', closedLabel: 'חנוכה', closedDetail: 'הסטודיו סגור'),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'שבוע לפי אמן (מחשב)',
          child: SizedBox(
            height: 320,
            child: WeekBoard(
              legend: 'ממתין לאישור',
              days: const [
                TimeGridColumn(title: 'ראשון', subtitle: '21.12', note: '2 תורים'),
                TimeGridColumn(title: 'שני', subtitle: '22.12', highlighted: true, note: 'תור אחד'),
                TimeGridColumn(title: 'שבת', subtitle: '27.12', closedLabel: 'סגור', slim: true),
              ],
              rows: [
                WeekBoardRow(name: 'יואב', initials: 'יל', colorKey: 'yoav', cells: [
                  WeekBoardCell(events: [
                    TimeGridEvent(start: 600, end: 690, title: 'דנה לוי', colorKey: 'yoav', onTap: () {}),
                    TimeGridEvent(start: 720, end: 780, title: 'רון כהן', colorKey: 'yoav', tentative: true, onTap: () {}),
                  ]),
                  const WeekBoardCell(offLabel: 'לא עובד'),
                  const WeekBoardCell(),
                ]),
                WeekBoardRow(name: 'נועה', initials: 'נב', colorKey: 'noa', cells: [
                  const WeekBoardCell(events: [TimeGridEvent(start: 780, end: 840, title: 'הפסקה', blocked: true)]),
                  WeekBoardCell(events: [TimeGridEvent(start: 660, end: 780, title: 'מאיה אברהם', colorKey: 'noa', onTap: () {})]),
                  const WeekBoardCell(),
                ]),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'חודש (מחשב)',
          child: SizedBox(
            height: 420,
            child: MonthGrid(
              weekdays: const ['ראשון', 'שני', 'שלישי', 'רביעי', 'חמישי', 'שישי', 'שבת'],
              days: [
                for (var i = 0; i < 35; i++)
                  MonthGridDay(
                    date: DateTime(2026, 11, 29 + i),
                    inMonth: i >= 2 && i < 33,
                    today: i == 22,
                    closedLabel: i % 7 == 6 ? 'סגור' : null,
                    onTap: () {},
                    events: switch (i) {
                      9 => [TimeGridEvent(start: 600, end: 690, title: 'דנה לוי', colorKey: 'yoav', onTap: () {})],
                      22 => [
                        TimeGridEvent(start: 600, end: 690, title: 'דנה לוי', colorKey: 'yoav', onTap: () {}),
                        TimeGridEvent(start: 660, end: 780, title: 'רון כהן', colorKey: 'noa', tentative: true, onTap: () {}),
                        const TimeGridEvent(start: 840, end: 900, title: 'הפסקה', blocked: true),
                        TimeGridEvent(start: 900, end: 960, title: 'מאיה אברהם', colorKey: 'yoav', onTap: () {}),
                        TimeGridEvent(start: 960, end: 1020, title: 'נועם בר', colorKey: 'noa', onTap: () {}),
                      ],
                      _ => const [],
                    },
                  ),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'פאנל של דף הבית',
          child: AppPanel(
            title: 'מחכה לך',
            count: 2,
            actionLabel: 'לכל השיחות',
            onAction: () {},
            child: Column(children: [
              AppListRow(title: 'אורן כהן', subtitle: 'בקשת ביטול', onTap: () {}),
              AppListRow(title: 'דנה לוי', subtitle: 'הבוט העביר אליך', showDivider: false, onTap: () {}),
            ]),
          ),
        ),
        PlayDemo(
          label: 'סכומים מוכנים',
          child: AmountPresets(values: const [100, 200, 300], selected: _preset, onSelected: (v) => setState(() => _preset = v)),
        ),
        PlayDemo(
          label: 'שעות פעילות',
          child: Column(
            children: [
              DayHoursRow(
                day: 'ראשון',
                active: _sundayActive,
                onToggle: (v) => setState(() => _sundayActive = v),
                from: _from,
                to: _to,
                onRangeChanged: (f, t) => setState(() {
                  _from = f;
                  _to = t;
                }),
                onAddWindow: () {},
              ),
              DayHoursRow(
                day: 'שישי',
                active: _fridayActive,
                onToggle: (v) => setState(() => _fridayActive = v),
                from: _from,
                to: _to,
                onRangeChanged: (f, t) => setState(() {
                  _from = f;
                  _to = t;
                }),
              ),
            ],
          ),
        ),
        const PlayDemo(
          label: 'ציר שלבי פרויקט',
          padded: false,
          child: StageTimeline(
            steps: [
              TimelineStepData(label: 'פנייה', date: '02.11', state: TimelineState.done),
              TimelineStepData(label: 'ייעוץ נקבע', date: '04.11', state: TimelineState.done),
              TimelineStepData(label: 'ייעוץ בוצע', date: '09.11', state: TimelineState.done),
              TimelineStepData(label: 'הצעת מחיר', date: '10.11', state: TimelineState.done),
              TimelineStepData(label: 'תור נקבע', date: '12.11', state: TimelineState.current),
              TimelineStepData(label: 'בעבודה', date: 'בהמשך', state: TimelineState.upcoming),
              TimelineStepData(label: 'הושלם', date: 'בהמשך', state: TimelineState.upcoming),
            ],
          ),
        ),
        const PlayDemo(
          label: 'שלבי פרויקט לרוחב (מחשב)',
          child: StageTrack(
            steps: [
              TimelineStepData(label: 'פנייה', date: 'בוצע', state: TimelineState.done),
              TimelineStepData(label: 'הצעת מחיר', date: 'בוצע', state: TimelineState.done),
              TimelineStepData(label: 'בעבודה', date: 'מאז 18.12', state: TimelineState.current),
              TimelineStepData(label: 'הושלם', date: 'בהמשך', state: TimelineState.upcoming),
            ],
          ),
        ),
        PlayDemo(
          label: 'הכנת הסטודיו · שלבים',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [
              for (final current in [1, 2, 3, 4])
                StageStepper(labels: const ['לפני שמתחילים', 'שהבוט יענה טוב יותר', 'לסיום'], current: current),
            ],
          ),
        ),
        PlayDemo(
          label: 'פס הכנה במסכים הראשיים',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              SetupStrip(title: 'הבוט עוד לא קובע תורים', detail: 'חסר: יומן גוגל, תשלום ומקדמה', onTap: () {}),
              SetupStrip(
                title: 'הבוט מוכן לקבוע תורים',
                detail: 'אפשר להמשיך לשלב הבא בהגדרות',
                icon: AppIcons.check,
                tone: StatusTone.success,
                onTap: () {},
                onClose: () {},
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'חיבורים · כל המצבים',
          child: Column(
            spacing: 12,
            children: [
              IntegrationCard(
                brandAsset: 'assets/brands/google_calendar.svg',
                title: 'יומן גוגל',
                description: 'התורים מופיעים ביומן שלך',
                status: IntegrationStatus.notConnected,
                benefits: const ['תורים חדשים מופיעים ביומן אוטומטית', 'שינוי או ביטול מתעדכנים בזמן אמת'],
                onAction: () {},
              ),
              IntegrationCard(icon: AppIcons.calendar, title: 'יומן גוגל', description: 'ממתין לאישור בחלון של גוגל', status: IntegrationStatus.waiting, onAction: () {}),
              IntegrationCard(icon: AppIcons.calendar, title: 'יומן גוגל', description: 'מסונכרן לפני 3 דקות', status: IntegrationStatus.connected, onAction: () {}),
              IntegrationCard(
                icon: AppIcons.calendar,
                title: 'יומן גוגל',
                description: 'לא הצלחנו להתחבר',
                status: IntegrationStatus.failed,
                errorMessage: 'ההרשאה נדחתה. אשרו גישה ליומן ונסו שוב.',
                onAction: () => setState(() => _open = !_open),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
