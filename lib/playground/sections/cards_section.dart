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
  bool _expanded = true;
  bool _calendarDone = false;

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
                TimeGridColumn(title: 'ראשון', subtitle: '21.12', badge: '2', events: [
                  TimeGridEvent(start: 600, end: 690, title: 'דנה לוי', subtitle: '10:00 – 11:30 · יואב', colorKey: 'yoav', onTap: () {}),
                  TimeGridEvent(start: 660, end: 780, title: 'רון כהן', subtitle: '11:00 – 13:00 · נועה', colorKey: 'noa', tentative: true, onTap: () {}),
                ]),
                TimeGridColumn(title: 'שני', subtitle: '22.12', highlighted: true, badge: '1', events: [
                  TimeGridEvent(start: 720, end: 900, title: 'מאיה אברהם', subtitle: '12:00 – 15:00 · יואב', colorKey: 'yoav', onTap: () {}),
                  const TimeGridEvent(start: 600, end: 660, title: 'הפסקה', blocked: true),
                ]),
                const TimeGridColumn(title: 'שלישי', subtitle: '23.12', closedLabel: 'חנוכה'),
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
        PlayDemo(
          label: 'רשימת הגדרה ראשונית',
          child: SetupChecklist(
            title: 'השלמת ההגדרות',
            expanded: _expanded,
            onToggle: () => setState(() => _expanded = !_expanded),
            onDismiss: () {},
            sections: [
              ChecklistSection('חיוניים', [
                const ChecklistEntry(icon: AppIcons.phone, title: 'חיבור וואטסאפ', description: 'הלקוחות כותבים לך ישירות', done: true),
                ChecklistEntry(icon: AppIcons.wallet, title: 'מקדמה ואופן תשלום', description: 'איך הלקוחות משלמים ומה גובה המקדמה', onTap: () {}),
                ChecklistEntry(icon: AppIcons.bot, title: 'הפעלת בוט ההזמנות', description: 'עונה ללקוחות ומתאם תורים', onTap: () {}),
              ]),
              ChecklistSection('מומלצים', [
                ChecklistEntry(
                  icon: AppIcons.calendar,
                  title: 'יומן גוגל',
                  description: 'תורים מסונכרנים ליומן שלך',
                  done: _calendarDone,
                  onTap: () => setState(() => _calendarDone = true),
                ),
                ChecklistEntry(icon: AppIcons.users, title: 'צוות', description: 'הזמנת אמנים ועובדים', onTap: () {}),
              ]),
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
