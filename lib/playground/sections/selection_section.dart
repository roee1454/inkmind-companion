import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

class SelectionSection extends StatefulWidget {
  const SelectionSection({super.key});

  @override
  State<SelectionSection> createState() => _SelectionSectionState();
}

class _SelectionSectionState extends State<SelectionSection> {
  bool _terms = true;
  bool _notify = true;
  bool _chat = false;
  final Set<String> _chips = {'קעקוע קטן'};
  int _segment = 0;
  int _tab = 0;
  int _toneTab = 1;
  int _nav = 1;
  int _look = 1;
  bool _calm = false;
  int _length = 120;
  String? _source;
  final Set<String> _statuses = {'מאושר'};
  bool _other = false;

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'בחירה וניווט',
      children: [
        PlayDemo(
          label: 'תיבת סימון',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              AppCheckbox(value: _terms, onChanged: (v) => setState(() => _terms = v), label: 'אני מאשר/ת את תנאי השימוש'),
              const AppCheckbox(value: false, onChanged: null, label: 'מושבת'),
              const AppCheckbox(value: true, onChanged: null, label: 'מושבת ומסומן'),
            ],
          ),
        ),
        const PlayDemo(
          label: 'כפתור רדיו',
          child: Row(spacing: 16, children: [AppRadio(selected: true), AppRadio(selected: false)]),
        ),
        PlayDemo(
          label: 'מתג',
          child: Column(
            spacing: 16,
            children: [
              _SwitchRow('התראות על הודעות חדשות', _notify, (v) => setState(() => _notify = v)),
              _SwitchRow('בוט פעיל בשיחה', _chat, (v) => setState(() => _chat = v)),
              const _SwitchRow('מושבת', false, null),
              const _SwitchRow('מושבת ופעיל', true, null),
            ],
          ),
        ),
        PlayDemo(
          label: 'צ׳יפ',
          child: PlayWrap(
            children: [
              for (final label in const ['קעקוע קטן', 'קעקוע בינוני', 'כיסוי', 'תיקון'])
                AppChip(
                  label: label,
                  selected: _chips.contains(label),
                  onSelected: (on) => setState(() => on ? _chips.add(label) : _chips.remove(label)),
                ),
              const AppChip(label: 'מושבת'),
            ],
          ),
        ),
        PlayDemo(
          label: 'בחירה אחת (צ׳יפים בטלפון, מתג או רשימה נפתחת במחשב)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              AppChoice<int>(
                options: const [('שעה', 60), ('שעתיים', 120), ('3 שעות', 180)],
                value: _length,
                onChanged: (v) => setState(() => _length = v ?? _length),
              ),
              AppChoice<String>(
                options: const [('אינסטגרם', 'instagram'), ('וואטסאפ', 'whatsapp'), ('פייסבוק', 'facebook'), ('טיקטוק', 'tiktok'), ('גוגל', 'google'), ('הפניה', 'referral')],
                value: _source,
                noneLabel: 'לא ידוע',
                onChanged: (v) => setState(() => _source = v),
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'כמה בחירות (צ׳יפים בטלפון, תיבות סימון במחשב)',
          child: AppMultiChoice<String>(
            options: const [('ממתין', 'ממתין'), ('מאושר', 'מאושר'), ('בוטל', 'בוטל')],
            selected: _statuses,
            onChanged: (v, on) => setState(() => on ? _statuses.add(v) : _statuses.remove(v)),
          ),
        ),
        PlayDemo(
          label: 'פעולות הוספה ואפשרות נוספת',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 16,
            children: [
              AppActionChoices(actions: [('שם הלקוח', () {}), ('תאריך התור', () {})]),
              AppOptionToggle(label: 'מועד אחר', selected: _other, onChanged: (v) => setState(() => _other = v)),
            ],
          ),
        ),
        PlayDemo(
          label: 'בורר מצבים',
          child: AppSegmentedControl(
            options: const ['שיחות', 'לקוחות', 'פרויקטים'],
            selectedIndex: _segment,
            onChanged: (i) => setState(() => _segment = i),
          ),
        ),
        PlayDemo(
          label: 'לשוניות',
          padded: false,
          child: AppTabs(
            tabs: const [AppTabData('היום'), AppTabData('שבוע'), AppTabData('הודעות', count: 3)],
            index: _tab,
            onChanged: (i) => setState(() => _tab = i),
          ),
        ),
        PlayDemo(
          label: 'טאבים עם נקודת סטטוס',
          child: AppTabs(
            tabs: const [
              AppTabData('סיכום'),
              AppTabData('Claude', tone: StatusTone.warning),
              AppTabData('WhatsApp', tone: StatusTone.danger),
              AppTabData('Groq'),
            ],
            index: _toneTab,
            onChanged: (i) => setState(() => _toneTab = i),
          ),
        ),
        PlayDemo(
          label: 'בחירה בין מראות, עם דוגמה לכל אחד',
          child: AppExampleGrid(
            columns: (width) => 2,
            count: IconLook.values.length,
            builder: (i, _) => AppExampleTile(
              title: i == 0 ? 'רגיל' : 'דיו',
              note: i == 0 ? 'קווים נקיים' : 'ציורים בכתם',
              selected: _look == i,
              onTap: () => setState(() => _look = i),
              example: DisplayScope(
                look: DisplayScope.of(context).withIcons(IconLook.values[i]),
                child: const SizedBox(height: 72, child: Center(child: AppGlyphIcon(AppIcons.calendar, size: 32))),
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'תוספת שאפשר להדליק, עם דוגמה',
          child: AppExampleTile.toggle(
            title: 'פחות תנועה',
            note: 'אפשר להוסיף לכל מראה',
            value: _calm,
            onChanged: (v) => setState(() => _calm = v),
            example: const SizedBox(height: 72, child: Center(child: AppGlyphIcon(AppIcons.calendar, size: 32))),
          ),
        ),
        PlayDemo(
          label: 'ניווט תחתון',
          padded: false,
          child: AppBottomNav(
            index: _nav,
            onChanged: (i) => setState(() => _nav = i),
            items: const [
              AppNavItem(icon: AppIcons.chat, label: 'שיחות', count: 3),
              AppNavItem(icon: AppIcons.calendar, label: 'יומן'),
              AppNavItem(icon: AppIcons.users, label: 'לקוחות', dot: true),
              AppNavItem(icon: AppIcons.more, label: 'עוד'),
            ],
          ),
        ),
      ],
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow(this.label, this.value, this.onChanged);

  final String label;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        AppSwitch(value: value, onChanged: onChanged, semanticLabel: label),
      ],
    );
  }
}
