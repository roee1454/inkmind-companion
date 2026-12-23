import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class InputsSection extends StatefulWidget {
  const InputsSection({super.key});

  @override
  State<InputsSection> createState() => _InputsSectionState();
}

class _InputsSectionState extends State<InputsSection> {
  String? _tattooType;
  int? _amount;
  String _name = '';
  final _long = TextEditingController(text: 'הסטודיו בקומה השנייה, בלי מעלית. חניה בכחול־לבן ברחוב.');

  @override
  void dispose() {
    _long.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'שדות קלט',
      note: 'מצבים: רגיל, פוקוס, מלא, שגיאה, מושבת. לחצו על שדה כדי לראות פוקוס.',
      children: [
        PlayDemo(
          label: 'שדה טקסט · שגיאה מופיעה כשהשם ריק',
          child: Column(
            spacing: 16,
            children: [
              AppTextField(
                label: 'שם הלקוח',
                hint: 'הקלידו כאן',
                helper: 'כפי שיופיע בהודעות',
                errorText: _name.trim().isEmpty ? 'יש להזין שם' : null,
                leadingIcon: AppIcons.user,
                onChanged: (v) => setState(() => _name = v),
              ),
              const AppTextField(label: 'מושבת', hint: 'לא ניתן לעריכה', enabled: false),
              const AppTextField(label: 'אימייל', hint: 'name@studio.co.il', ltr: true, keyboardType: TextInputType.emailAddress, leadingIcon: AppIcons.mail),
            ],
          ),
        ),
        const PlayDemo(label: 'קוד חד-פעמי', child: AppCodeField(label: 'קוד אימות', helper: '6 ספרות שנשלחו לאימייל')),
        const PlayDemo(label: 'טלפון', child: AppPhoneField()),
        const PlayDemo(label: 'חיפוש', child: AppSearchField(hint: 'חיפוש לקוחות')),
        const PlayDemo(
          label: 'שדה טקסט ארוך',
          child: AppTextArea(label: 'הערות', hint: 'הוסיפו הערה על הלקוח', helper: 'ההערה גלויה רק לצוות'),
        ),
        const PlayDemo(
          label: 'שדה טקסט ארוך · טקסט באנגלית נכתב משמאל',
          child: AppTextArea(label: 'הנוסח באנגלית', hint: 'Hi {name}, your slot is still held for you', ltr: true, maxLength: 1024),
        ),
        PlayDemo(
          label: 'שדה טקסט ארוך · מעבר למגבלה, בלי לחתוך',
          child: AppTextArea(
            label: 'מידע',
            controller: _long,
            maxLength: 40,
            enforceMax: false,
            errorText: _long.text.length > 40 ? 'ארוך מדי ב-${_long.text.length - 40} תווים.' : null,
            onChanged: (_) => setState(() {}),
          ),
        ),
        PlayDemo(
          label: 'סכום · מטבע קטן, מספר גדול',
          child: Column(
            spacing: 12,
            children: [
              AppAmountField(
                label: 'סכום הפיקדון',
                helper: 'הסכום בשקלים שלמים',
                onChanged: (v) => setState(() => _amount = v),
              ),
              Row(
                children: [
                  const Text('תצוגה:'),
                  const SizedBox(width: 8),
                  AmountDisplay(_amount ?? 0),
                ],
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'שדה טקסט · סכום (מטבע)',
          child: AppTextField.currency(label: 'מחיר מ-', helper: 'שקלים שלמים, עם מפרידי אלפים'),
        ),
        PlayDemo(
          label: 'בחירה מרשימה',
          child: AppSelectField(
            label: 'סוג הקעקוע',
            value: _tattooType,
            leadingIcon: AppIcons.folder,
            onTap: () async {
              final picked = await showAppOptionsSheet<String>(
                context,
                title: 'סוג הקעקוע',
                selected: _tattooType,
                options: const [
                  AppOption('קטן', 'קעקוע קטן'),
                  AppOption('בינוני', 'קעקוע בינוני'),
                  AppOption('גדול', 'קעקוע גדול'),
                  AppOption('כיסוי', 'כיסוי קעקוע ישן'),
                ],
              );
              if (picked != null) setState(() => _tattooType = picked);
            },
          ),
        ),
      ],
    );
  }
}
