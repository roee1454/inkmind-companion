import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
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
    return SettingsPageFrame(
      title: 'מעקב לקוחות',
      body: SectionView<ProjectPolicy>(
        value: ref.watch(projectPolicyProvider),
        onRetry: ref.read(projectPolicyProvider.notifier).retry,
        builder: (context, p) {
          Widget row(_Count n) {
            final value = n.read(p) ?? n.fallback;
            return BotValueRow(
              title: n.title,
              subtitle: n.subtitle,
              value: n.labelOf(value),
              onTap: !admin
                  ? null
                  : () async {
                      final v = await showBotWheelSheet(
                        context,
                        title: n.title,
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

class _Count {
  const _Count(this.key, this.title, this.subtitle, this.fallback, this.choices, this.labelOf, this.read);

  final String key;
  final String title;
  final String subtitle;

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
    'חוזרים ללקוח שהיה בייעוץ ולא קבע',
    3,
    const [1, 2, 3, 5, 7, 10, 14],
    botDays,
    (p) => p.consultationFollowupDays,
  ),
  _Count(
    'consultationLostAfterDays',
    'ייעוץ שנעלם',
    'בלי תשובה, הלקוח נחשב אבוד',
    30,
    const [7, 14, 21, 30, 45, 60, 90],
    botDays,
    (p) => p.consultationLostAfterDays,
  ),
  _Count(
    'inquiryLostAfterDays',
    'פנייה שנעלמה',
    'פנייה חדשה בלי תשובה נחשבת אבודה',
    7,
    const [3, 5, 7, 10, 14, 21, 30],
    botDays,
    (p) => p.inquiryLostAfterDays,
  ),
  _Count(
    'dormantAfterMonths',
    'לקוח רדום',
    'בלי פרויקט חדש, הלקוח נחשב רדום',
    12,
    const [3, 6, 9, 12, 18, 24, 36],
    botMonths,
    (p) => p.dormantAfterMonths,
  ),
];
