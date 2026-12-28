import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';
import '../play_widgets.dart';

/// What a finger does to a row of a list and to a message, with nothing behind it. On a computer the same rows and
/// messages answer the mouse: the right button, and the buttons that show under it.
class GesturesSection extends StatefulWidget {
  const GesturesSection({super.key});

  @override
  State<GesturesSection> createState() => _GesturesSectionState();
}

class _GesturesSectionState extends State<GesturesSection> {
  static const _people = ['דנה לוי', 'יוסי כהן', 'נועה בן־דוד'];

  final _unread = {_people.first};
  final _pinned = <String>{};
  final _away = <String>{};

  /// How many weeks from this one.
  int _week = 0;

  BubbleQuote? _answering;
  String? _emoji = '🔥';

  static const _question = 'ויש חניה ליד הסטודיו?';

  List<String> get _shown => [
    for (final pinned in [true, false])
      for (final p in _people)
        if (_pinned.contains(p) == pinned && !_away.contains(p)) p,
  ];

  void _flip(Set<String> set, String name) => setState(() => set.contains(name) ? set.remove(name) : set.add(name));

  void _putAway(String name) {
    _flip(_away, name);
    AppToast.show(context, 'השיחה הועברה לארכיון', tone: FeedbackTone.success, actionLabel: 'ביטול', onAction: () => _flip(_away, name));
  }

  void _answer() => setState(() => _answering = const BubbleQuote(name: 'דנה לוי', text: _question));

  Widget _row(String name) {
    final unread = _unread.contains(name), pinned = _pinned.contains(name);
    final read = unread ? AppIcons.markRead : AppIcons.markUnread, pin = pinned ? AppIcons.pinOff : AppIcons.pin;
    return AppPullRow(
      left: [
        PullAction(label: unread ? 'נקרא' : 'לא נקרא', icon: read, early: true, onDone: () => _flip(_unread, name)),
        PullAction(label: pinned ? 'שחרור' : 'הצמדה', icon: pin, onDone: () => _flip(_pinned, name)),
      ],
      right: [PullAction(label: 'לארכיון', icon: AppIcons.archive, leaves: true, onDone: () => _putAway(name))],
      child: AppLift(
        inset: 10,
        radius: 18,
        entries: () => [
          AppMenuEntry(label: unread ? 'סימון כנקרא' : 'סימון כלא נקרא', icon: read, onSelected: () => _flip(_unread, name)),
          AppMenuEntry(label: pinned ? 'ביטול ההצמדה' : 'הצמדה למעלה', icon: pin, onSelected: () => _flip(_pinned, name)),
          AppMenuEntry(label: 'העברה לארכיון', icon: AppIcons.archive, onSelected: () => _putAway(name)),
        ],
        child: AppListRow(
          title: name,
          subtitle: 'אפשר לקבוע ליום שלישי?',
          unread: unread,
          closesGroup: pinned && _shown.where(_pinned.contains).last == name,
          leading: AppAvatar(initials: name.characters.first, colorKey: name),
          trailing: ConversationTrailing(time: '14:30', unread: unread, pinned: pinned),
          onTap: () {},
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = _shown;
    return PlaySection(
      title: 'מחוות על שורות והודעות',
      children: [
        PlayDemo(
          label: 'שורה: גרירה לכל צד, לחיצה ארוכה',
          padded: false,
          child: PullGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, name) in rows.indexed) ListGlide(key: ValueKey(name), index: i, list: rows, child: _row(name)),
                if (rows.isEmpty) AppButton(label: 'להחזיר את כולן', style: AppButtonStyle.tertiary, onPressed: () => setState(_away.clear)),
              ],
            ),
          ),
        ),
        PlayDemo(
          label: 'כרטיס בתוך שולי הדף: הנייר שנגרר הוא הדף עצמו',
          padded: false,
          child: PullGroup(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.lg),
              child: AppTouchRow(
                left: [PullAction(label: 'שיחה', icon: AppIcons.chat, onDone: () => AppToast.show(context, 'שיחה'))],
                right: [
                  PullAction(label: 'אישור', icon: AppIcons.check, onDone: () => AppToast.show(context, 'אישור')),
                  PullAction(label: 'מועד', icon: AppIcons.clock, onDone: () => AppToast.show(context, 'מועד')),
                ],
                menu: () => [AppMenuEntry(label: 'פרטי התור', icon: AppIcons.calendar, onSelected: () => AppToast.show(context, 'פרטי התור'))],
                gutter: Space.lg,
                gap: Space.md,
                child: AppointmentCard(time: '10:00 – 12:00', clientName: 'דנה לוי', service: 'סשן קעקוע · מיכל לוי', status: AppointmentStatus.pending, initials: 'דל', onTap: () {}),
              ),
            ),
          ),
        ),
        PlayDemo(
          label: 'דפדוף באצבע: הבא מגיע משמאל',
          child: PageTurn(
            onTurn: (by) => setState(() => _week += by),
            page: (context, by) => Text(
              _week + by == 0 ? 'השבוע' : 'שבוע ${_week + by > 0 ? 'קדימה' : 'אחורה'}: ${(_week + by).abs()}',
              textAlign: TextAlign.center,
              style: AppText.titleSmall.copyWith(color: context.colors.textPrimary),
            ),
          ),
        ),
        PlayDemo(
          label: 'הודעה: גרירה שמאלה לתשובה, לחיצה ארוכה, לחיצה כפולה לתגובות',
          padded: false,
          child: InkStage(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.all(Space.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 8,
                    children: [
                      MessageTouch(
                        sender: MessageSender.client,
                        words: true,
                        studioReaction: _emoji,
                        onAnswer: _answer,
                        entries: () => [
                          AppMenuEntry(label: 'תשובה', icon: AppIcons.reply, onSelected: _answer),
                          AppMenuEntry(label: 'העתקת הטקסט', icon: AppIcons.copy, onSelected: () => copyText(context, _question)),
                        ],
                        reactions: () => LiftReactions(picked: _emoji, more: LiftReactions.all, onPick: (e) => setState(() => _emoji = e)),
                        child: const MessageBubble(text: _question, sender: MessageSender.client, time: '14:40'),
                      ),
                      const MessageTouch(
                        sender: MessageSender.staff,
                        words: true,
                        customerReaction: '🙏',
                        quote: BubbleQuote(name: 'דנה לוי', text: _question),
                        child: MessageBubble(text: 'כן, חניון ציבורי ממש מול הסטודיו.', sender: MessageSender.staff, time: '14:52', status: DeliveryStatus.read),
                      ),
                    ],
                  ),
                ),
                InkFloor(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnswerStrip(answering: _answering, onClose: () => setState(() => _answering = null)),
                      ComposerBar(onSend: (_) => setState(() => _answering = null)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
