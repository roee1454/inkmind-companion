import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';
import '../play_widgets.dart';

class DisplaySection extends StatelessWidget {
  const DisplaySection({super.key});

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'הצגת מידע',
      children: [
        const PlayDemo(
          label: 'תגי סטטוס',
          child: PlayWrap(
            children: [
              StatusBadge(label: 'ממתין'),
              StatusBadge(label: 'בשיחה', tone: StatusTone.info),
              StatusBadge(label: 'מאושר', tone: StatusTone.success),
              StatusBadge(label: 'ממתין לאימות', tone: StatusTone.warning),
              StatusBadge(label: 'בוטל', tone: StatusTone.danger),
              StatusBadge(label: 'ללא נקודה', tone: StatusTone.success, dot: false),
              StatusBadge(label: 'מושחר', tone: StatusTone.danger, icon: AppIcons.warning),
            ],
          ),
        ),
        const PlayDemo(
          label: 'אווטאר',
          child: PlayWrap(
            children: [
              AppAvatar(initials: 'דל', size: AvatarSize.small),
              AppAvatar(initials: 'דל'),
              AppAvatar(initials: 'דל', size: AvatarSize.large),
              AppAvatar(),
              AvatarStack(initials: ['דל', 'רכ', 'מא', 'יש', 'נב']),
            ],
          ),
        ),
        const PlayDemo(
          label: 'אווטאר של לקוח מושחר',
          child: PlayWrap(
            children: [
              AppAvatar(initials: 'יכ', size: AvatarSize.small, blackened: true),
              AppAvatar(initials: 'יכ', blackened: true),
              AppAvatar(initials: 'יכ', size: AvatarSize.large, blackened: true),
              AppAvatar(blackened: true),
              MarkedAvatar(initials: 'יכ', icon: AppIcons.calendar, tone: MarkTone.brand, blackened: true),
              WarningMark(),
            ],
          ),
        ),
        PlayDemo(
          label: 'שורות רשימה',
          padded: false,
          child: Column(
            children: [
              AppListRow(
                title: 'דנה לוי',
                subtitle: '050-123-4567',
                leading: const AppAvatar(initials: 'דל'),
                showChevron: true,
                onTap: () {},
              ),
              AppListRow(
                title: 'רון כהן',
                subtitle: 'מתי אפשר לקבוע תור לשבוע הבא?',
                unread: true,
                leading: const AppAvatar(initials: 'רכ'),
                trailing: const ConversationTrailing(time: '14:32', unreadCount: 2),
                onTap: () {},
              ),
              AppListRow(
                title: 'יוסי כהן',
                subtitle: 'שילמתי, הנה הקבלה',
                titleTrailing: const StatusBadge(label: 'מושחר', tone: StatusTone.danger, icon: AppIcons.warning),
                leading: const AppAvatar(initials: 'יכ', blackened: true),
                trailing: const ConversationTrailing(time: '09:10'),
                onTap: () {},
              ),
              AppListRow(
                title: 'מאיה אברהם',
                subtitle: 'תודה רבה, נתראה ביום חמישי',
                leading: const AppAvatar(initials: 'מא'),
                trailing: const ConversationTrailing(time: 'אתמול'),
                showDivider: false,
                onTap: () {},
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'טבלה (מחשב), עם תפריט קליק ימני',
          child: AppTable(
            columns: const [AppTableColumn('מקום'), AppTableColumn('לקוח', flex: 3), AppTableColumn('מחכה ל', flex: 4)],
            rows: [
              AppTableRow(
                onTap: () {},
                menu: [AppMenuEntry(label: 'כרטיס הלקוח', icon: AppIcons.user, onSelected: () {})],
                cells: const [Text('1'), Text('נועה בן־דוד'), Text('מקום פנוי בימי ראשון')],
              ),
              AppTableRow(onTap: () {}, cells: const [Text('2'), Text('עמית גולן'), Text('תור מוקדם יותר')]),
            ],
          ),
        ),
        const PlayDemo(label: 'עמודים של רשימה (מחשב): שבעה מספרים, חמישה בחלונית צרה, ומילים במקום צר מאוד', child: _PagerDemo()),
        PlayDemo(
          label: 'רשימה בעמודים (מחשב): בכל עמוד השורות שנכנסות בגובה, בלי גלילה',
          padded: false,
          child: SizedBox(
            height: 300,
            child: PagedList(
              count: 14,
              extent: 49,
              itemBuilder: (_, i) => AppListRow(
                title: 'לקוח ${i + 1}',
                subtitle: '050-000-00${(i + 10)}',
                dense: true,
                leading: AppAvatar(initials: '${i + 1}', colorKey: '$i', size: AvatarSize.small),
                onTap: () {},
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'טבלה בתוך רשומה: שורה שדורשת טיפול, תפריט וסוף שנפתח',
          padded: false,
          child: AppTable(
            arrows: true,
            columns: const [AppTableColumn('תור', flex: 3), AppTableColumn('סטטוס', flex: 4)],
            rows: [
              AppTableRow(
                warning: true,
                onTap: () {},
                menu: [AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: () {})],
                cells: const [
                  Text('סשן 3'),
                  Align(alignment: AlignmentDirectional.centerStart, child: StatusBadge(label: 'ממתין לסגירה', tone: StatusTone.warning)),
                ],
              ),
              AppTableRow(
                onTap: () {},
                cells: const [
                  Text('סשן 2'),
                  Align(alignment: AlignmentDirectional.centerStart, child: StatusBadge(label: 'הושלם')),
                ],
              ),
            ],
            footer: AppLinkText('עוד 4 תורים', onTap: () {}),
          ),
        ),
        const PlayDemo(
          label: 'נתונים במבט אחד',
          child: AppStatRow(
            stats: [
              AppStat('שולם', '₪2,250'),
              AppStat('יתרה לתשלום', '₪1,100', tone: StatusTone.danger),
              AppStat('ממתין לאימות', '₪350', tone: StatusTone.warning),
            ],
          ),
        ),
        PlayDemo(
          label: 'ראש של רשומה ואזור עם פעולה (מחשב)',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 16,
            children: [
              RecordHeader(
                title: 'דנה לוי',
                leading: const AppAvatar(initials: 'דל', size: AvatarSize.large),
                badges: const [StatusBadge(label: 'לקוח', tone: StatusTone.success)],
                details: const [Text('050-123-4567')],
                actions: [AppIconButton(icon: AppIcons.more, semanticLabel: 'פעולות', onPressed: () {})],
              ),
              RecordSection(title: 'תורים (6)', actionLabel: 'קביעת תור', onAction: () {}, child: const Text('התוכן של האזור')),
            ],
          ),
        ),
        PlayDemo(
          label: 'קישור פנימי בתוך טקסט',
          child: PlayWrap(
            children: [
              AppLinkText('דנה לוי', icon: AppIcons.user, onTap: () {}),
              AppLinkText('קעקוע שרוול · זרוע ימין', onTap: () {}),
              const AppLinkText('רשומה שנמחקה', onTap: null),
            ],
          ),
        ),
        PlayDemo(
          label: 'שורות של דברים קשורים',
          padded: false,
          child: AppLinkList(
            rows: [
              AppLinkRow(icon: AppIcons.user, leading: const AppAvatar(initials: 'דל', size: AvatarSize.small), label: 'לקוח', value: 'דנה לוי', detail: '050-123-4567', onTap: () {}),
              AppLinkRow(icon: AppIcons.chat, label: 'שיחה בוואטסאפ', value: 'השיחה עם דנה', detail: 'הודעה אחרונה היום, 17:20', onTap: () {}),
              AppLinkRow(icon: AppIcons.healthSigned, label: 'הצהרת בריאות', value: 'חתומה · 28.11.2025', onTap: () {}),
              AppLinkRow(icon: AppIcons.calendar, value: 'הצגה ביומן', onTap: () {}),
            ],
          ),
        ),
        PlayDemo(
          label: 'שורות צפופות (מחשב)',
          padded: false,
          child: Column(
            children: [
              AppListRow(title: 'פרויקטים', subtitle: 'עמוד', dense: true, selected: true, showDivider: false, leading: const AppAvatar(initials: 'פר', size: AvatarSize.small), onTap: () {}),
              AppListRow(title: 'דנה לוי', subtitle: '050-123-4567', dense: true, showDivider: false, leading: const AppAvatar(initials: 'דל', size: AvatarSize.small), onTap: () {}),
            ],
          ),
        ),
        const PlayDemo(
          label: 'כותרת אזור וזוגות מפתח-ערך',
          child: Column(
            children: [
              SectionHeader(title: 'התורים של היום', actionLabel: 'הצג הכל'),
              KeyValueRow(label: 'שירות', value: 'קעקוע בינוני'),
              KeyValueRow(label: 'פיקדון', valueWidget: AmountDisplay(300, size: AmountSize.small)),
              KeyValueRow(label: 'סטטוס', valueWidget: StatusBadge(label: 'מאושר', tone: StatusTone.success)),
            ],
          ),
        ),
        const PlayDemo(
          label: 'סכומים',
          child: Wrap(
            spacing: 24,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              AmountDisplay(1250),
              AmountDisplay(1250, style: AmountStyle.voided),
              AmountDisplay(1250, style: AmountStyle.refund),
              AmountDisplay(0, style: AmountStyle.waived),
              AmountDisplay(1250, size: AmountSize.small),
              AmountDisplay(1250, size: AmountSize.small, style: AmountStyle.refund),
            ],
          ),
        ),
        const PlayDemo(
          label: 'שלד טעינה',
          child: Column(
            children: [
              ListRowSkeleton(),
              ListRowSkeleton(),
              SizedBox(height: 8),
              AppSkeleton.block(),
            ],
          ),
        ),
        PlayDemo(
          label: 'מצב ריק',
          child: AppEmptyState(
            icon: AppIcons.users,
            title: 'עדיין אין לקוחות',
            description: 'לקוחות חדשים יופיעו כאן אחרי השיחה הראשונה.',
            actionLabel: 'הוספת לקוח',
            onAction: () {},
          ),
        ),
      ],
    );
  }
}

/// The pager in its three widths, each turning its own pages.
class _PagerDemo extends StatefulWidget {
  const _PagerDemo();

  @override
  State<_PagerDemo> createState() => _PagerDemoState();
}

class _PagerDemoState extends State<_PagerDemo> {
  final _pages = [4, 4, 4];

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final (i, width) in const [double.infinity, 400.0, 260.0].indexed)
        SizedBox(
          width: width,
          child: AppPager(page: _pages[i], pages: 12, more: i == 1, onPage: (page) => setState(() => _pages[i] = page)),
        ),
    ],
  );
}
