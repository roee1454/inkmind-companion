import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/bot_journey.dart';
import '../sheets/bot_sheets.dart';
import '../state/settings_state.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';

/// "מעקב לקוחות": when staff hear about a customer who went quiet. These run beside the bot, on the staff side: a
/// follow-up after a consultation, when an inquiry or a consultation counts as lost, and when a customer is dormant.
class CustomerTrackingScreen extends ConsumerWidget {
  const CustomerTrackingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final card = context.onCard;
    return SettingsPageFrame(
      title: 'מעקב לקוחות',
      subtitle: 'מה קורה כשלקוח משתתק, ואחרי כמה זמן. זה פועל ליד הבוט, לא דרכו.',
      fill: true,
      body: SectionView<ProjectPolicy>(
        value: ref.watch(projectPolicyProvider),
        onRetry: ref.read(projectPolicyProvider.notifier).retry,
        skeleton: card ? _DeskList(policy: null, canEdit: admin) : null,
        builder: (context, p) {
          if (card) return _DeskList(policy: p, canEdit: admin);
          Widget row(_Count n) {
            final value = n.read(p) ?? n.fallback;
            return BotValueRow(
              title: context.onPhone ? n.phoneTitle : n.title,
              subtitle: context.explain(n.subtitle),
              value: n.labelOf(value),
              onTap: !admin
                  ? null
                  : () async {
                      final v = await showBotWheelSheet(
                        context,
                        title: context.onPhone ? n.phoneTitle : n.title,
                        subtitle: n.subtitle,
                        choices: withCurrent(n.choices, value),
                        current: value,
                        labelOf: n.labelOf,
                      );
                      if (v == null || v == value || !context.mounted) return;
                      await saveBotSetting(context, () => ref.read(projectPolicyProvider.notifier).save({n.key: v}));
                    },
            );
          }

          return ListView(
            padding: const EdgeInsets.only(bottom: Space.xxl),
            children: [
              if (!admin) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
              const BotIntro('מתי הצוות שומע על לקוח שהשתתק. זה קורה ליד הבוט, לא דרכו: הלקוח לא מקבל הודעה מזה.'),
              SettingsGroup(title: 'אחרי ייעוץ', children: [row(_counts[0]), row(_counts[1])]),
              SettingsGroup(title: 'פנייה ולקוח רדום', children: [row(_counts[2]), row(_counts[3])]),
            ],
          );
        },
      ),
    );
  }
}

/// The four settings on a computer: each line reads as a sentence, what happens and after how long, and the number is
/// chosen from a list that opens in place. Without a [policy] yet, the lines stand and only their values are loading.
class _DeskList extends ConsumerStatefulWidget {
  const _DeskList({required this.policy, required this.canEdit});

  final ProjectPolicy? policy;
  final bool canEdit;

  @override
  ConsumerState<_DeskList> createState() => _DeskListState();
}

class _DeskListState extends ConsumerState<_DeskList> {
  /// The settings on their way to the server, with the number that was chosen.
  final _saving = <String, int>{};

  Future<void> _save(_Count n, int value) async {
    setState(() => _saving[n.key] = value);
    await saveBotSetting(context, () => ref.read(projectPolicyProvider.notifier).save({n.key: value}));
    if (mounted) setState(() => _saving.remove(n.key));
  }

  Widget _line(_Count n) {
    final policy = widget.policy;
    final value = policy == null ? null : _saving[n.key] ?? n.read(policy) ?? n.fallback;
    String say(int v) => 'אחרי ${n.labelOf(v)}';
    return SettingsLine(
      title: n.title,
      note: n.deskNote,
      control: value == null
          ? AppSkeleton(width: widget.canEdit ? SettingsSelect.widthOf(context) : 84, height: widget.canEdit ? 46 : 16, radius: widget.canEdit ? Radii.inner : Radii.sm)
          : !widget.canEdit
          ? SettingsLineValue(say(value), strong: true)
          : SettingsSelect<int>(
              label: n.title,
              options: [for (final v in withCurrent(n.choices, value)) (say(v), v)],
              value: value,
              busy: _saving.containsKey(n.key),
              onChanged: (v) => _save(n, v),
            ),
    );
  }

  @override
  Widget build(BuildContext context) => SettingsForm(
    readOnly: !widget.canEdit,
    children: [
      SettingsGroup(title: 'אחרי ייעוץ', margin: EdgeInsets.zero, children: [_line(_counts[0]), _line(_counts[1])]),
      SettingsGroup(title: 'פנייה ולקוח רדום', margin: EdgeInsets.zero, children: [_line(_counts[2]), _line(_counts[3])]),
    ],
  );
}

class _Count {
  const _Count(this.key, this.title, this.phoneTitle, this.subtitle, this.deskNote, this.fallback, this.choices, this.labelOf, this.read);

  final String key;
  final String title;

  /// The name with the number's meaning in it, so a phone needs no line under it.
  final String phoneTitle;
  final String subtitle;

  /// What the number does, on a computer: a whole sentence before the number at the end of its line.
  final String deskNote;

  /// What the server uses while the value is not decided.
  final int fallback;
  final List<int> choices;
  final String Function(int) labelOf;
  final int? Function(ProjectPolicy) read;
}

final _counts = [
  _Count(
    'consultationFollowupDays',
    'מעקב אחרי ייעוץ',
    'חוזרים ללקוח אחרי',
    'חוזרים ללקוח שהיה בייעוץ ולא קבע',
    'הודעה אחת ללקוח שהיה בייעוץ ולא קבע תור.',
    3,
    const [1, 2, 3, 5, 7, 10, 14],
    botDays,
    (p) => p.consultationFollowupDays,
  ),
  _Count(
    'consultationLostAfterDays',
    'ייעוץ שנעלם',
    'ייעוץ נחשב אבוד אחרי',
    'בלי תשובה, הלקוח נחשב אבוד',
    'הלקוח לא ענה ולא קבע תור, והפרויקט מסומן כאבוד.',
    30,
    const [7, 14, 21, 30, 45, 60, 90],
    botDays,
    (p) => p.consultationLostAfterDays,
  ),
  _Count(
    'inquiryLostAfterDays',
    'פנייה שנעלמה',
    'פנייה נחשבת אבודה אחרי',
    'פנייה חדשה בלי תשובה נחשבת אבודה',
    'אין תשובה לפנייה או להצעת המחיר, והפרויקט מסומן כאבוד.',
    7,
    const [3, 5, 7, 10, 14, 21, 30],
    botDays,
    (p) => p.inquiryLostAfterDays,
  ),
  _Count(
    'dormantAfterMonths',
    'לקוח רדום',
    'לקוח נחשב רדום אחרי',
    'בלי פרויקט חדש, הלקוח נחשב רדום',
    'לא היה בסטודיו ואין לו פרויקט פתוח.',
    12,
    const [3, 6, 9, 12, 18, 24, 36],
    botMonths,
    (p) => p.dormantAfterMonths,
  ),
];
