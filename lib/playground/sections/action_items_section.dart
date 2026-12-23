import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

/// Things that wait for a person: the strip into the queue, a row of the queue, the line above a composer.
class ActionItemsSection extends StatefulWidget {
  const ActionItemsSection({super.key});

  @override
  State<ActionItemsSection> createState() => _ActionItemsSectionState();
}

class _ActionItemsSectionState extends State<ActionItemsSection> {
  int _page = 0;

  @override
  Widget build(BuildContext context) {
    return PlaySection(
      title: 'דברים שמחכים להחלטה',
      children: [
        const PlayDemo(
          label: 'סימן לפי סוג',
          child: PlayWrap(
            children: [
              ToneMark(icon: AppIcons.bot, tone: MarkTone.danger),
              ToneMark(icon: AppIcons.price, tone: MarkTone.info),
              ToneMark(icon: AppIcons.calendar, tone: MarkTone.brand),
              ToneMark(icon: AppIcons.wallet, tone: MarkTone.success),
              ToneMark(icon: AppIcons.health, tone: MarkTone.warning),
              ToneMark(icon: AppIcons.deposit),
              MarkedAvatar(initials: 'דל', icon: AppIcons.price, tone: MarkTone.info),
            ],
          ),
        ),
        PlayDemo(
          label: 'פס כניסה לתור',
          child: AttentionStrip(
            title: '7 החלטות מחכות לך',
            subtitle: 'הוותיקה מחכה מלפני 3 שעות',
            marks: const [(AppIcons.bot, MarkTone.danger), (AppIcons.price, MarkTone.info), (AppIcons.wallet, MarkTone.success)],
            onTap: () {},
          ),
        ),
        PlayDemo(
          label: 'שורה שמחכה להחלטה',
          padded: false,
          child: Column(
            children: [
              ActionListRow(
                leading: const MarkedAvatar(initials: 'דל', icon: AppIcons.price, tone: MarkTone.info),
                title: 'דנה לוי',
                label: 'מחכה להערכת מחיר',
                labelTone: MarkTone.info,
                detail: 'פרח לוטוס בקו דק · שורש כף היד · 6 ס״מ · 2 תמונות',
                meta: 'לפני 3 שעות',
                metaWarning: true,
                onTap: () {},
                actions: [
                  AppButton(label: 'לשלוח הערכה', size: AppButtonSize.small, onPressed: () {}),
                  AppButton(label: 'צריך ייעוץ קודם', size: AppButtonSize.small, style: AppButtonStyle.inverse, onPressed: () {}),
                ],
              ),
              ActionListRow(
                leading: const MarkedAvatar(initials: 'יכ', icon: AppIcons.calendar, tone: MarkTone.brand, blackened: true),
                title: 'יוסי כהן',
                titleTrailing: const StatusBadge(label: 'מושחר', tone: StatusTone.danger, icon: AppIcons.warning),
                label: 'בחר מועד. לאשר?',
                labelTone: MarkTone.brand,
                detail: 'פגישת ייעוץ · יום שני 09:00',
                meta: 'לפני שעה',
                onTap: () {},
                actions: [AppButton(label: 'לאשר', size: AppButtonSize.small, onPressed: () {})],
              ),
              ActionListRow(
                leading: const MarkedAvatar(initials: 'אש', icon: AppIcons.bot, tone: MarkTone.danger),
                title: 'אורי שמש',
                label: 'הבוט קרא לך',
                labelTone: MarkTone.danger,
                detail: 'ביקש לדבר עם אדם',
                meta: 'לפני 12 דקות',
                onTap: () {},
                actions: [AppButton(label: 'לשיחה', size: AppButtonSize.small, onPressed: () {})],
              ),
            ],
          ),
        ),
        PlayDemo(
          label: 'שורה מעל שורת הכתיבה, עם נקודות בין כמה',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.sm,
            children: [
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: PagerDots(count: 3, index: _page, onSelect: (i) => setState(() => _page = i)),
              ),
              PendingActionBar(
                icon: AppIcons.calendar,
                tone: MarkTone.brand,
                title: 'בחר/ה מועד. לאשר?',
                subtitle: 'פגישת ייעוץ · עם מאיה · יום ראשון · 21.12 · 11:00',
                actionLabel: 'לאשר',
                onAction: () {},
                onOpen: () {},
              ),
            ],
          ),
        ),
      ],
    );
  }
}
