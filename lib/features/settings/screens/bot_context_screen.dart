import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../logic/customer_bot_format.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../widgets/bot_desk.dart';
import '../widgets/settings_frame.dart';
import '../widgets/submit_mixin.dart';

const _lead = 'ספרו לבוט על הסטודיו במילים שלכם. הוא קורא את זה לפני כל תשובה, ועונה מזה כשלקוח שואל.';
const _notOrders =
    'הבוט לא משנה לפיו את סגנון הדיבור או את סדר קביעת התור. '
    'שעות, מקדמה וביטולים נקבעים בהגדרות שלהם.';
const _faqTitle = 'צריך תשובה מילה במילה?';
const _faqNote = 'תשובה קבועה, נשלחת כמו שכתבתם';
const _readFaqTitle = 'תשובות קבועות';
const _readFaqNote = 'נשלחות ללקוח כמו שנכתבו';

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
        skeleton: context.onCard ? _DeskSkeleton(canEdit: admin) : const FormSkeleton(fields: 2),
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
    final field = Semantics(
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
    );
    if (context.onCard) {
      return SettingsForm(
        dirty: _typed != widget.text,
        busy: busy,
        canSave: tooLong == null,
        onSave: _save,
        children: [
          ?errorBanner,
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: [const BotNote(_lead), field]),
          const _DeskHelp(),
          const _DeskFaqLink(title: _faqTitle, note: _faqNote),
        ],
      );
    }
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
            if (!context.onPhone) const _Lead(_lead),
            field,
            // The words in the empty field already say what is worth writing.
            if (!context.onPhone) const _Ideas(),
          ],
        ),
        if (!context.onPhone) ...const [
          AppBanner(message: 'זה מידע, לא הוראות. $_notOrders', tone: FeedbackTone.neutral),
          _FaqLink(title: _faqTitle, subtitle: _faqNote),
        ],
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
    if (context.onCard) {
      return SettingsForm(
        readOnly: true,
        children: [
          if (text.isEmpty)
            const AppEmptyState(icon: AppIcons.fileText, title: 'הסטודיו עוד לא כתב מידע לבוט', description: 'כשבעלים או מנהל יכתבו אותו, הוא יופיע כאן.')
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.md,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionHeader(title: 'מה הסטודיו כתב לבוט'),
                    BotNote('הוא קורא את זה לפני כל תשובה, ועונה מזה כשלקוח שואל.'),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: Space.lg, vertical: 14),
                  decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
                  child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary)),
                ),
              ],
            ),
          const _DeskFaqLink(title: _readFaqTitle, note: _readFaqNote),
        ],
      );
    }
    return SettingsForm(
      readOnly: true,
      children: [
        if (text.isEmpty)
          context.onPhone
              ? const AppEmptyState(icon: AppIcons.fileText, title: 'הסטודיו עוד לא כתב מידע לבוט', description: '')
              : const _Lead('הסטודיו עוד לא כתב מידע לבוט. כשבעלים או מנהל יכתבו אותו, הוא יופיע כאן.')
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: Space.md,
            children: [
              if (!context.onPhone) const _Lead('זה מה שהסטודיו כתב לבוט. הוא קורא את זה לפני כל תשובה, ועונה מזה כשלקוח שואל.'),
              SettingsCard(child: Text(text, style: AppText.bodyMedium.copyWith(color: c.textPrimary))),
            ],
          ),
        if (!context.onPhone) const _FaqLink(title: _readFaqTitle, subtitle: _readFaqNote),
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
    child: Text(text, style: context.under.copyWith(color: context.colors.textSecondary)),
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
    final style = context.under.copyWith(color: c.textSecondary);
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

/// On a computer, under the field: what is worth writing, and what this text does not do, beside each other.
class _DeskHelp extends StatelessWidget {
  const _DeskHelp();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget part(String title, List<Widget> children) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs,
        children: [SectionHeader(title: title), ...children],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: MediaQuery.sizeOf(context).width < Breakpoints.wide ? 20 : 32,
      children: [
        part('מה כדאי לכתוב', [
          for (final line in _Ideas._lines)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 9,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 7),
                  child: SizedBox.square(dimension: 5, child: DecoratedBox(decoration: BoxDecoration(color: c.borderStrong, shape: BoxShape.circle))),
                ),
                Expanded(child: BotNote(line)),
              ],
            ),
        ]),
        part('זה מידע, לא הוראות', const [BotNote(_notOrders)]),
      ],
    );
  }
}

class _DeskFaqLink extends StatelessWidget {
  const _DeskFaqLink({required this.title, required this.note});

  final String title;
  final String note;

  @override
  Widget build(BuildContext context) => SettingsGroup(
    title: title,
    margin: EdgeInsets.zero,
    children: [BotOpenLine(title: 'שאלות נפוצות', value: note, onTap: () => context.push(SettingsPaths.botFaq))],
  );
}

class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton({required this.canEdit});

  final bool canEdit;

  @override
  Widget build(BuildContext context) => SettingsForm(
    readOnly: !canEdit,
    children: [
      if (canEdit)
        const Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: [BotNote(_lead), AppSkeleton(height: 252, radius: Radii.inner)])
      else
        const AppSkeleton(height: 200, radius: Radii.inner),
      if (canEdit) const _DeskHelp(),
      canEdit ? const _DeskFaqLink(title: _faqTitle, note: _faqNote) : const _DeskFaqLink(title: _readFaqTitle, note: _readFaqNote),
    ],
  );
}
