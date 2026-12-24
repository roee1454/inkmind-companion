import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/customer_bot_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

/// "מידע על הסטודיו": what the studio tells the bot about itself, in its own words. The bot reads it before every reply
/// and answers from it. It is information and never orders, and the page says so: a studio that writes "answer shorter"
/// here would otherwise wait for a change that never comes.
class BotContextScreen extends ConsumerWidget {
  const BotContextScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      fill: true,
      title: 'מידע על הסטודיו',
      backTo: SettingsPaths.customerBot,
      body: SectionView<CustomerBotSettings>(
        value: ref.watch(customerBotProvider),
        onRetry: ref.read(customerBotProvider.notifier).retry,
        skeleton: const FormSkeleton(fields: 2),
        builder: (context, bot) => BotContextForm(text: bot.studioContext, canEdit: admin),
      ),
    );
  }
}

/// The form without any loading of its own (the same widget fills the tests).
class BotContextForm extends ConsumerStatefulWidget {
  const BotContextForm({super.key, required this.text, required this.canEdit});

  /// What is saved now.
  final String text;
  final bool canEdit;

  @override
  ConsumerState<BotContextForm> createState() => _BotContextFormState();
}

class _BotContextFormState extends ConsumerState<BotContextForm> with SubmitMixin {
  static const _field = 'botContext';
  static const _hint =
      'למשל:\n'
      'הסטודיו בקומה השנייה, בלי מעלית.\n'
      'חניה בכחול־לבן ברחוב.\n'
      'הסטודיו עושה קו דק וכיתוב. לא עושה צבע.\n'
      'מחיר מינימום לקעקוע: 400 ₪.';

  late final _text = TextEditingController(text: widget.text);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// The server keeps the text trimmed, so a space at the end is not a change.
  String get _typed => _text.text.trim();

  Future<void> _save() => send(
    {_field: botContextTooLong(_text.text)},
    () => ref.read(customerBotProvider.notifier).save({_field: _typed}),
    done: 'המידע נשמר',
  );

  @override
  Widget build(BuildContext context) {
    if (!widget.canEdit) return _ReadOnly(text: widget.text);
    final tooLong = botContextTooLong(_text.text);
    return SettingsForm(
      dirty: _typed != widget.text,
      busy: busy,
      canSave: tooLong == null,
      onSave: _save,
      children: [
        ?errorBanner,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.md,
          children: [
            const _Lead('ספרו לבוט על הסטודיו במילים שלכם. הוא קורא את זה לפני כל תשובה, ועונה מזה כשלקוח שואל.'),
            Semantics(
              container: true,
              label: 'מידע על הסטודיו',
              child: AppTextArea(
                controller: _text,
                hint: _hint,
                maxLength: botContextMax,
                minLines: 8,
                maxLines: 16,
                enforceMax: false,
                enabled: !busy,
                errorText: tooLong ?? fieldError(_field),
                onChanged: (_) {
                  clearError(_field);
                  setState(() {});
                },
              ),
            ),
            const _Ideas(),
          ],
        ),
        const AppBanner(
          message:
              'זה מידע, לא הוראות. הבוט לא משנה לפיו את סגנון הדיבור או את סדר קביעת התור. '
              'שעות, מקדמה וביטולים נקבעים בהגדרות שלהם.',
          tone: FeedbackTone.neutral,
        ),
        const _FaqLink(title: 'צריך תשובה מילה במילה?', subtitle: 'תשובה קבועה, נשלחת כמו שכתבתם'),
      ],
    );
  }
}

/// What a member who may not change the settings sees: the text as the bot reads it.
class _ReadOnly extends StatelessWidget {
  const _ReadOnly({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SettingsForm(
      readOnly: true,
      children: [
        if (text.isEmpty)
          const _Lead('הסטודיו עוד לא כתב מידע לבוט. כשבעלים או מנהל יכתבו אותו, הוא יופיע כאן.')
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              const _Lead('זה מה שהסטודיו כתב לבוט. הוא קורא את זה לפני כל תשובה, ועונה מזה כשלקוח שואל.'),
              SettingsCard(child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
            ],
          ),
        const _FaqLink(title: 'תשובות קבועות', subtitle: 'נשלחות ללקוח כמו שנכתבו'),
      ],
    );
  }
}

class _Lead extends StatelessWidget {
  const _Lead(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.xs),
    child: Text(text, style: AppText.bodySmall.copyWith(color: context.colors.textSecondary)),
  );
}

/// What is worth writing, as plain text under the field: lines to read, so they do not look like rows to press.
class _Ideas extends StatelessWidget {
  const _Ideas();

  static const _lines = [
    'איך מגיעים: קומה, כניסה, חניה',
    'מה הסטודיו עושה ומה לא: סגנונות, קאבר־אפ, צבע',
    'מחיר מינימום או מחיר לשעה, אם יש',
    'גיל מינימלי ומה להביא',
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final style = AppText.bodySmall.copyWith(color: c.textSecondary);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Space.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Space.xs,
        children: [
          Text('מה כדאי לכתוב', style: AppText.labelMedium.copyWith(color: c.textPrimary)),
          for (final line in _lines)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.sm,
              children: [
                ExcludeSemantics(child: Text('•', style: style)),
                Expanded(child: Text(line, style: style)),
              ],
            ),
        ],
      ),
    );
  }
}

/// The way to the other half of what the bot knows: answers it sends word for word.
class _FaqLink extends StatelessWidget {
  const _FaqLink({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    title: title,
    margin: EdgeInsets.zero,
    children: [
      SettingsNavRow(
        icon: AppIcons.helpCircle,
        title: 'שאלות נפוצות',
        subtitle: subtitle,
        onTap: () => context.push(SettingsPaths.botFaq),
      ),
    ],
  );
}
