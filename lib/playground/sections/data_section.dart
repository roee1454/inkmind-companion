import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

/// Meters and charts: how much of a ceiling is used, what a month looked like day by day, and ranked bars.
class DataSection extends StatelessWidget {
  const DataSection({super.key});

  static const _claude = <double>[12, 18, 15, 22, 9, 4, 19, 17, 21, 16, 13, 24, 20, 6, 18, 23, 23];
  static const _whatsapp = <double>[1.5, 2.2, 1.8, 2.6, 1.1, 0.4, 2.4, 2.1, 2.5, 2.0, 1.7, 2.9, 2.4, 0.7, 2.3, 2.8, 2.6];

  @override
  Widget build(BuildContext context) {
    final series = DataColors.series(context);
    return PlaySection(
      title: 'נתונים ושימוש',
      children: [
        const PlayDemo(
          label: 'מד ניצול: תקין, קרוב לתקרה, חריגה',
          child: Column(
            spacing: 20,
            children: [
              UsageMeter(label: 'בקשות היום', valueText: '14 מתוך 100', used: 14, max: 100, caption: 'מתאפס בחצות'),
              UsageMeter(
                label: 'הודעות שירות בחינם',
                valueText: '860 מתוך 1,000',
                used: 860,
                max: 1000,
                tone: UsageTone.warn,
                caption: 'נשארו 140 הודעות חינם',
              ),
              UsageMeter(
                label: 'תקציב וואטסאפ',
                valueText: '34 מתוך 30 ₪',
                used: 34,
                max: 30,
                mark: 30,
                tone: UsageTone.over,
                caption: 'חריגה מאז 16 בדצמבר',
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'מד ניצול עם תחזית ופילוח',
          child: UsageMeter(
            label: 'תקציב החודש',
            valueText: '314 מתוך 510 ₪',
            used: 314,
            max: 510,
            forecast: 586,
            mark: 510,
            tone: UsageTone.warn,
            segments: [UsageSegment(280, series[0]), UsageSegment(34, series[1])],
            caption: 'צפי לסוף החודש: 586 ₪',
            captionEnd: 'עוד 14 ימים',
          ),
        ),
        PlayDemo(
          label: 'גרף יומי מוערם עם קו תקציב',
          child: DailyBarsChart(
            daysInMonth: 31,
            today: 17,
            values: [_claude, _whatsapp],
            series: [ChartSeries('Claude', series[0]), ChartSeries('וואטסאפ', series[1])],
            formatValue: (v) => '${v.round()} ₪',
            dayLabel: (d) => '$d בדצמבר',
            semanticsLabel: 'הוצאה יומית בדצמבר',
            forecastPerDay: 18.9,
            budgetPerDay: 16.5,
            budgetLabel: 'תקציב יומי 16 ₪',
          ),
        ),
        const PlayDemo(
          label: 'שורות עמודה: חלק מתוך שלם, עמודה מודגשת ותג',
          child: Column(
            spacing: 14,
            children: [
              BarRow(label: 'אינסטגרם', value: 19, max: 19, part: 7, detail: '7 לתור'),
              BarRow(label: 'המלצה של חבר', value: 8, max: 19, part: 5, detail: '5 לתור'),
              BarRow(label: 'המלצה של חבר', value: 8, figure: '5 מתוך 8', max: 8, part: 5),
              BarRow(label: 'כתבו ולא ביקשו לקבוע', value: 8, max: 19, strong: true),
              BarRow(
                label: 'מחכים לתשובה מהסטודיו',
                value: 4,
                max: 19,
                badge: StatusBadge(label: 'תלוי בסטודיו', tone: StatusTone.warning, dot: false),
              ),
            ],
          ),
        ),
        const PlayDemo(
          label: 'טבלת עמודות של מחשב',
          child: BarTable(
            columns: [('פניות', 52), ('לתור', 44)],
            rows: [
              BarTableRow(label: 'אינסטגרם', value: 19, max: 19, part: 7, figures: ['19', '7']),
              BarTableRow(label: 'המלצה של חבר', value: 8, max: 19, part: 5, figures: ['8', '5']),
            ],
          ),
        ),
        const PlayDemo(
          label: 'שלבים של מסלול',
          child: StepBars(
            steps: [('פנו לסטודיו', 46), ('ביקשו לקבוע', 38), ('קיבלו הצעת מחיר', 27), ('שריינו מועד', 20), ('תור מאושר', 17)],
          ),
        ),
        const PlayDemo(
          label: 'סמלי מותג',
          child: PlayWrap(
            children: [
              BrandTile(asset: 'assets/brands/claude.svg', label: 'Claude'),
              BrandTile(asset: 'assets/brands/whatsapp.svg', label: 'WhatsApp'),
              BrandTile(asset: 'assets/brands/groq.svg', label: 'Groq'),
              BrandTile(asset: 'assets/brands/groq.svg', label: 'Groq', size: 40),
            ],
          ),
        ),
      ],
    );
  }
}
