import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class OverlaysSection extends StatefulWidget {
  const OverlaysSection({super.key});

  @override
  State<OverlaysSection> createState() => _OverlaysSectionState();
}

class _OverlaysSectionState extends State<OverlaysSection> {
  String _result = '';
  DateTime? _date;
  TimeOfDay? _time;

  void _say(String text) => setState(() => _result = text);

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'חלונות ובוחרים',
      note: 'דיאלוג ודף תחתון. בוחרי התאריך והשעה נמצאים בסעיף "בוחרים".',
      children: [
        PlayDemo(
          label: 'דיאלוג ודף תחתון',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AppButton(
                label: 'דיאלוג אישור',
                style: AppButtonStyle.secondary,
                onPressed: () async {
                  final ok = await showAppDialog(
                    context,
                    title: 'ביטול תור',
                    subtitle: 'יום חמישי, 14:00',
                    body: 'התור יבוטל והלקוח יקבל הודעה בוואטסאפ. אי אפשר לבטל את הפעולה.',
                    confirmLabel: 'ביטול התור',
                    cancelLabel: 'חזרה',
                    destructive: true,
                  );
                  _say(ok == true ? 'אושר' : 'בוטל');
                },
              ),
              AppButton(
                label: 'דף תחתון',
                style: AppButtonStyle.secondary,
                onPressed: () => showAppSheet<void>(
                  context,
                  title: 'בחירת מועד',
                  subtitle: 'בחרו תאריך ושעה לתור',
                  body: const AppBanner(message: 'כאן יופיע בורר התאריך והשעה.'),
                  footer: Builder(
                    builder: (sheetContext) => SheetActions(
                      primaryLabel: 'אישור',
                      onPrimary: () => Navigator.of(sheetContext).pop(),
                      secondaryLabel: 'ביטול',
                      onSecondary: () => Navigator.of(sheetContext).pop(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'אקורדיון רוחבי: שורות מלאות, תקציר הבחירה וספירה',
          padded: false,
          child: AppAccordion(
            allowMultiple: true,
            initiallyOpen: const {0},
            sections: [
              AppAccordionSection(
                title: 'סטטוס',
                count: 2,
                summary: 'אושר, ממתין',
                child: Wrap(spacing: 8, runSpacing: 8, children: const [
                  AppChip(label: 'אושר', selected: true),
                  AppChip(label: 'ממתין', selected: true),
                  AppChip(label: 'הושלם'),
                ]),
              ),
              const AppAccordionSection(title: 'מחיר', child: Text('עד ₪500, ₪500 - ₪1,500')),
              const AppAccordionSection(title: 'פרויקט', child: Text('בחירת פרויקטים')),
            ],
          ),
        ),
        PlayDemo(
          label: 'מגירה מהצד (סינון היומן)',
          child: AppButton(
            label: 'פתיחת מגירה',
            style: AppButtonStyle.secondary,
            onPressed: () => showAppDrawer<void>(
              context,
              title: 'סינון',
              subtitle: 'בחירה מרובה בכל סעיף',
              builder: (_) => const AppAccordion(sections: [
                AppAccordionSection(title: 'אמן', child: Text('כל האמנים')),
                AppAccordionSection(title: 'סטטוס', child: Text('אושר, ממתין')),
              ]),
              footerBuilder: (c) => AppButton(label: 'הצגת תוצאות', expand: true, onPressed: () => Navigator.of(c).pop()),
            ),
          ),
        ),
        PlayDemo(
          label: 'בוחר תאריך ושעה (גלגלות)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              AppSelectField(
                label: 'תאריך',
                hint: 'בחרו תאריך',
                leadingIcon: AppIcons.calendar,
                value: _date == null ? null : '${_date!.day}.${_date!.month}.${_date!.year}',
                onTap: () async {
                  final d = await showAppDatePicker(context, initial: _date ?? DateTime.now());
                  if (d != null) setState(() => _date = d);
                },
              ),
              AppSelectField(
                label: 'שעה',
                hint: 'בחרו שעה',
                leadingIcon: AppIcons.clock,
                value: _time == null ? null : formatTime(_time!),
                onTap: () async {
                  final t = await showAppTimePicker(context, initial: _time ?? TimeOfDay.now());
                  if (t != null) setState(() => _time = t);
                },
              ),
            ],
          ),
        ),
        if (_result.isNotEmpty) Text('תוצאה אחרונה: $_result'),
      ],
    );
  }
}
