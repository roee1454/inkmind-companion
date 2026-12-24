import 'dart:math' show min;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/bot_journey.dart';
import '../logic/wording_rules.dart';
import '../settings_paths.dart';
import '../widgets/bot_desk.dart';
import '../widgets/bot_preview.dart';
import '../widgets/bot_step_desk.dart';
import '../widgets/bot_step_settings.dart';
import '../widgets/bot_widgets.dart';
import '../widgets/settings_frame.dart';
import 'bot_messages_screen.dart';

/// One step of the customer's way through the bot. On top, the settings of the step as rows; a row opens a sheet that
/// saves on its own. Then the messages the bot sends as they are in this step, and at the bottom what the customer
/// sees, filled with the settings above (read only).
class BotStepScreen extends ConsumerWidget {
  const BotStepScreen({super.key, required this.step});

  final BotStep step;

  @override
  Widget build(BuildContext context, WidgetRef ref) => BotPage(
    // On a computer the page is one place for all the steps, and the row under its name says which one is open.
    title: context.onCard ? 'הדרך של לקוח' : step.title,
    skeleton: context.onCard ? _DeskSkeleton(step: step) : null,
    builder: (context, data, canEdit) {
      if (context.onCard) return _DeskStep(step: step, data: data, canEdit: canEdit);
      final next = BotStep.ofNumber(step.number + 1);
      final s = BotStepSettings(context: context, ref: ref, data: data, canEdit: canEdit);
      final hasMessages = step.texts.isNotEmpty || step.templatesIn(data.catalog ?? const []).isNotEmpty;
      return ListView(
        padding: const EdgeInsets.only(bottom: Space.xxl),
        children: [
          BotStepHeader(step: step),
          if (!canEdit) const Padding(padding: EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0), child: ReadOnlyNotice()),
          BotIntro(step.intro),
          ...s.groupsOf(step),
          if (hasMessages)
            SettingsGroup(
              title: 'ההודעות בשלב הזה',
              footer: step.templatesIn(data.catalog ?? const []).isEmpty
                  ? 'לחיצה על הודעה פותחת אותה לעריכה.'
                  : 'לחיצה על הודעה קבועה פותחת אותה לעריכה. לתבנית וואטסאפ אפשר לכתוב נוסח חדש, והוא נכנס לשימוש אחרי שמטא מאשרת אותו.',
              children: [
                for (final t in step.texts) textRow(context, ref, t, data, canEdit),
                for (final t in step.templatesIn(data.catalog ?? const [])) templateRow(context, t, data),
              ],
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.only(bottom: Space.xs),
                  child: SectionHeader(title: 'כך זה נראה ללקוח'),
                ),
                BotStepPreview(step: step, data: data),
              ],
            ),
          ),
          if (next != null)
            SettingsGroup(
              title: context.onPhone ? null : 'השלב הבא',
              children: [
                SettingsNavRow(
                  icon: next.icon,
                  title: context.onPhone ? 'השלב הבא: ${next.title}' : next.title,
                  subtitle: 'שלב ${next.number} מתוך ${BotStep.values.length}',
                  onTap: () => context.pushReplacement(SettingsPaths.botStep(next.number)),
                ),
              ],
            ),
        ],
      );
    },
  );
}

/// A step on a computer: the way through the steps on top, then what the step does, its settings, its messages, and what
/// the customer sees. A large window has room for the last beside the rest; elsewhere it opens on a press.
class _DeskStep extends ConsumerStatefulWidget {
  const _DeskStep({required this.step, required this.data, required this.canEdit});

  final BotStep step;
  final BotPageData data;
  final bool canEdit;

  @override
  ConsumerState<_DeskStep> createState() => _DeskStepState();
}

class _DeskStepState extends ConsumerState<_DeskStep> {
  /// What the customer sees is open under the settings.
  var _seen = false;

  /// Beside the settings, what the customer sees is this wide, this far from them.
  static const double _aside = 380;
  static const double _gap = 48;

  static Map<BotStep, String> _waits(BotPageData d) => {
    if (!d.policy.hasPaymentInstructions) BotStep.formDeposit: 'חסרות הוראות תשלום',
    if (!d.project.touchUpDecided) BotStep.after: 'להחלטה',
  };

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _Way(step: widget.step, waits: _waits(widget.data)),
      Expanded(
        child: LayoutBuilder(
          builder: (context, box) {
            final column = min(SettingsColumn.textWidth(context), box.maxWidth - DeskSizes.edge * 2 - _gap - _aside);
            final beside = column >= 640;
            return SingleChildScrollView(
              padding: const EdgeInsets.only(top: Space.sm, bottom: Space.xxl),
              child: !beside
                  ? SettingsColumn(child: _parts(context, fold: true))
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: column + DeskSizes.edge * 2, child: SettingsColumn(child: _parts(context, fold: false))),
                        const SizedBox(width: _gap - DeskSizes.edge),
                        SizedBox(
                          width: _aside,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            spacing: Space.sm,
                            children: [
                              const SectionHeader(title: 'כך זה נראה ללקוח'),
                              BotStepPreview(step: widget.step, data: widget.data),
                            ],
                          ),
                        ),
                      ],
                    ),
            );
          },
        ),
      ),
    ],
  );

  Widget _parts(BuildContext context, {required bool fold}) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 20,
    children: [
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.xs,
        children: [
          if (!widget.canEdit) const ReadOnlyNotice(),
          BotNote(widget.step.intro),
        ],
      ),
      BotStepLines(step: widget.step, data: widget.data, canEdit: widget.canEdit),
      ?_messages(context),
      if (fold) _preview(context),
    ],
  );

  Widget? _messages(BuildContext context) {
    final data = widget.data;
    final templates = widget.step.templatesIn(data.catalog ?? const []);
    // Every step but the last sends fixed messages; without them only the templates can be missing.
    final missing = data.templatesFailed && widget.step != BotStep.formDeposit && widget.step != BotStep.cancel;
    if (widget.step.texts.isEmpty && templates.isEmpty && !missing) return null;
    return SettingsGroup(
      title: 'ההודעות בשלב הזה',
      margin: EdgeInsets.zero,
      children: [
        for (final t in widget.step.texts)
          BotTextLine(
            title: t.label,
            text: wordingLine(data.sample.fill(data.bot.texts[t.key] ?? '')),
            icon: AppIcons.chat,
            glyph: widget.canEdit ? AppIcons.edit : AppIcons.eye,
            minHeight: 58,
            onTap: () => openBotText(context, ref, t, data, widget.canEdit),
          ),
        for (final t in templates)
          BotTextLine(
            title: t.label,
            tag: 'תבנית',
            text: templateLine(data.sentText(t)) ?? t.when,
            icon: AppIcons.mail,
            end: templateBadge(t, data),
            minHeight: 58,
            onTap: () => context.push(SettingsPaths.botTemplate(t.name)),
          ),
        if (missing) const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: BotNote('תבניות הוואטסאפ לא נטענו.')),
      ],
    );
  }

  Widget _preview(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: 1, color: c.borderHair),
        Semantics(
          expanded: _seen,
          child: Pressable(
            onTap: () => setState(() => _seen = !_seen),
            borderRadius: Radii.sm,
            motion: PressMotion.none,
            hoverTint: false,
            builder: (_, _) => ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Row(
                spacing: 10,
                children: [
                  const Expanded(child: SectionHeader(title: 'כך זה נראה ללקוח')),
                  if (_seen) Text('לקריאה בלבד', style: context.under.copyWith(color: c.textSecondary)),
                  AppGlyphIcon(_seen ? AppIcons.chevronUp : AppIcons.chevronDown, size: 18, color: c.iconSecondary),
                ],
              ),
            ),
          ),
        ),
        if (_seen) BotStepPreview(step: widget.step, data: widget.data),
      ],
    );
  }
}

/// The way through the steps, over the page that scrolls. A press opens the step in this one's place, so the way back leads
/// to the bot's page and not through every step that was seen.
class _Way extends StatelessWidget {
  const _Way({required this.step, this.waits = const {}});

  final BotStep step;
  final Map<BotStep, String> waits;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Space.sm),
    child: SettingsColumn(
      child: BotStepWay(current: step, waits: waits, onOpen: (s) => context.pushReplacement(SettingsPaths.botStep(s.number))),
    ),
  );
}

class _DeskSkeleton extends StatelessWidget {
  const _DeskSkeleton({required this.step});

  final BotStep step;

  @override
  Widget build(BuildContext context) {
    final field = AppSkeleton(width: SettingsSelect.widthOf(context), height: 46, radius: Radii.inner);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Way(step: step),
        Expanded(
          child: SettingsForm(
            children: [
              BotNote(step.intro),
              for (final widths in const [[120.0, 104.0], [110.0, 96.0]])
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Padding(padding: EdgeInsets.symmetric(vertical: 7), child: AppSkeleton(width: 96, height: 18)),
                    for (final w in widths) SettingsLineSkeleton(titleWidth: w, end: field),
                  ],
                ),
            ],
          ),
        ),
      ],
    );
  }
}
