import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/customer_bot_models.dart';
import '../data/settings_models.dart';
import '../data/template_wording_models.dart';
import '../logic/bot_journey.dart';
import '../settings_paths.dart';
import '../state/settings_state.dart';
import '../state/template_wordings_state.dart';
import 'settings_frame.dart';

/// Everything the "בוט לקוחות" pages read: the bot's own settings, the studio policy (payment, cancellation, health form,
/// review link) and the project policy (touch-up, healing, deposits in a project). Templates and FAQ load beside them and
/// may be missing.
class BotPageData {
  const BotPageData({
    required this.bot,
    required this.policy,
    required this.project,
    required this.templates,
    required this.catalog,
    required this.faq,
    this.wordings,
    this.templatesFailed = false,
  });

  final CustomerBotSettings bot;
  final StudioPolicy policy;
  final ProjectPolicy project;

  /// Null while the WhatsApp line has not answered (or failed): no template badge is shown then.
  final List<WhatsAppTemplate>? templates;

  /// Every template the bot sends (the server's one catalog); null with `templates`.
  final List<BotTemplate>? catalog;
  final List<FaqEntry>? faq;

  /// The studio's own wordings of the templates; null while they have not come (or failed): the pages then show the
  /// originals only.
  final TemplateWordingsData? wordings;

  /// The WhatsApp line did not answer: [templates] and [catalog] are missing and are not on their way.
  final bool templatesFailed;

  /// The Hebrew text customers get for [t] now, filled with sample values; null while it is not approved or unknown.
  String? sentText(BotTemplate t) {
    final mine = wordings?.of(t.name);
    final body = mine?.of(WordingLanguage.he).sentBody;
    if (mine != null && body != null) return sample.fillWordingOf(mine, WordingLanguage.he, body);
    final approved = templates == null ? null : t.approvedIn(templates!);
    // The numbers of a wording follow its own order, which only the wordings know.
    return approved == null || approved.custom ? null : sample.fillTemplate(t, approved.bodyText);
  }

  BotSample get sample => BotSample(
    bot: bot,
    paymentInstructions: policy.paymentInstructions,
    formUrl: policy.healthDeclarationFormUrl,
    reviewLink: policy.reviewLink,
  );
}

/// The three sections a page needs, as one value: loading until all have come, failed when one failed.
AsyncValue<BotPageData> watchBotPage(WidgetRef ref) {
  final bot = ref.watch(customerBotProvider);
  final policy = ref.watch(policyProvider);
  final project = ref.watch(projectPolicyProvider);
  final line = ref.watch(whatsappProvider);
  final whatsapp = line.value;
  final faq = ref.watch(faqProvider).value;
  final wordings = ref.watch(templateWordingsProvider).value;
  for (final v in [bot, policy, project]) {
    if (!v.hasValue && v.hasError) return AsyncError(v.error!, v.stackTrace ?? StackTrace.empty);
  }
  if (!bot.hasValue || !policy.hasValue || !project.hasValue) return const AsyncLoading();
  return AsyncData(
    BotPageData(
      bot: bot.requireValue,
      policy: policy.requireValue,
      project: project.requireValue,
      templates: whatsapp?.templates,
      catalog: whatsapp?.catalog,
      faq: faq,
      wordings: wordings,
      templatesFailed: !line.hasValue && line.hasError,
    ),
  );
}

void retryBotPage(WidgetRef ref) {
  for (final retry in [
    ref.read(customerBotProvider.notifier).retry,
    ref.read(policyProvider.notifier).retry,
    ref.read(projectPolicyProvider.notifier).retry,
    // Its own failure is quiet: it is asked again with the rest.
    if (!ref.read(whatsappProvider).hasValue) ref.read(whatsappProvider.notifier).retry,
  ]) {
    retry();
  }
}

/// Runs a save from a sheet and says how it went. A refusal shows the server's message.
Future<void> saveBotSetting(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    if (context.mounted) AppToast.show(context, 'נשמר');
  } on AppError catch (e) {
    if (context.mounted) AppToast.show(context, e.message, tone: FeedbackTone.danger);
  }
}

/// A setting and its value, on one row; the row opens the sheet that changes it.
class BotValueRow extends StatelessWidget {
  const BotValueRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.value,
    this.badge,
    this.onTap,
  });

  final String title;
  final String? subtitle;
  final String value;

  /// Instead of [value], for a setting that still waits for a decision.
  final Widget? badge;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return AppListRow(
      title: title,
      subtitle: subtitle,
      showDivider: false,
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          badge ??
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 160),
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
              ),
          if (onTap != null) ...[
            const SizedBox(width: Space.sm),
            AppGlyphIcon(AppIcons.forward, color: c.iconSecondary),
          ],
        ],
      ),
    );
  }
}

/// A switch with its name and what it does, as a row of a group.
class BotSwitchRow extends StatelessWidget {
  const BotSwitchRow({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String description;
  final bool value;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.groupInset, vertical: Space.md),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                if (context.explain(description) case final text?) Text(text, style: context.under.copyWith(color: c.textSecondary)),
              ],
            ),
          ),
          const SizedBox(width: Space.md),
          AppSwitch(value: value, semanticLabel: title, onChanged: onChanged),
        ],
      ),
    );
  }
}

/// Where a step page sits on the customer's way: "שלב 3 מתוך 7" over the stepper.
class BotStepHeader extends StatelessWidget {
  const BotStepHeader({super.key, required this.step});

  final BotStep step;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: EdgeInsets.fromLTRB(Space.lg, context.onPhone ? Space.lg : Space.md, Space.lg, context.onPhone ? 0 : Space.md),
      decoration: context.onPhone
          ? null
          : BoxDecoration(
              color: c.bgSurface,
              border: Border(bottom: BorderSide(color: c.borderDefault)),
            ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.sm,
        children: [
          Row(
            children: [
              Text(
                'שלב ${step.number} מתוך ${BotStep.values.length}',
                style: context.meta.copyWith(color: c.textSecondary),
              ),
              if (!context.onPhone) ...[
                const Spacer(),
                Text('הדרך של לקוח', style: context.meta.copyWith(color: c.textSecondary)),
              ],
            ],
          ),
          AppStepper(steps: BotStep.values.length, current: step.number),
        ],
      ),
    );
  }
}

/// A line of small print under a page's header. A phone leaves it out.
class BotIntro extends StatelessWidget {
  const BotIntro(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => context.onPhone
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
          child: Text(text, style: context.under.copyWith(color: context.colors.textSecondary)),
        );
}

/// The state of a template on its row: where the studio's own wording stands when it has one, otherwise whether the
/// template is approved (nothing while unknown).
Widget? templateBadge(BotTemplate t, BotPageData data) => wordingBadge(data.wordings?.of(t.name)) ??
    (data.templates == null
        ? null
        : t.approvedIn(data.templates!) == null
        ? const StatusBadge(label: 'לא אושרה', tone: StatusTone.warning, dot: false)
        : const StatusBadge(label: 'מאושרת', tone: StatusTone.success, dot: false));

/// Where the studio's own wording of a template stands, in any language; null for a template without one. One at
/// Meta comes first (it is what staff wait to hear about), then one Meta turned down, then one that is in use.
Widget? wordingBadge(WordingTemplate? t) {
  if (t == null) return null;
  if (t.languages.any((l) => l.waiting != null)) {
    return const StatusBadge(label: 'ממתין למטא', tone: StatusTone.info, dot: false);
  }
  final turnedDown = t.languages.map((l) => l.turnedDown).nonNulls.firstOrNull;
  if (turnedDown != null) {
    return turnedDown.state == WordingState.marketing
        ? const StatusBadge(label: 'סווג כשיווקי', tone: StatusTone.warning, dot: false)
        : const StatusBadge(label: 'נוסח נדחה', tone: StatusTone.danger, dot: false);
  }
  if (t.languages.any((l) => l.inUse != null)) {
    return const StatusBadge(label: 'הנוסח שלכם', tone: StatusTone.success, dot: false);
  }
  return null;
}

/// Templates of the whole journey that Meta has not approved yet (null while unknown).
int? pendingTemplates(BotPageData data) => data.templates == null || data.catalog == null
    ? null
    : data.catalog!.where((t) => t.approvedIn(data.templates!) == null).length;

/// A page of the bot settings: the frame, and the body once everything it reads has come. On a computer the body gets the
/// whole card and keeps to the page's column itself.
class BotPage extends ConsumerWidget {
  const BotPage({super.key, required this.title, required this.builder, this.backTo = SettingsPaths.customerBot, this.skeleton, this.actions});

  final String title;
  final String backTo;
  final Widget Function(BuildContext context, BotPageData data, bool canEdit) builder;

  /// What stands in the body's place while it loads; grey fields when null.
  final Widget? skeleton;

  /// What stands at the end of the page's name; it gets null while the page has nothing to show.
  final List<Widget> Function(BotPageData? data)? actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    final value = watchBotPage(ref);
    final body = SectionView<BotPageData>(
      value: value,
      onRetry: () => retryBotPage(ref),
      skeleton: skeleton ?? const FormSkeleton(fields: 5),
      builder: (context, data) => builder(context, data, admin),
    );
    return SettingsPageFrame(
      title: title,
      backTo: backTo,
      fill: true,
      actions: actions?.call(value.value) ?? const [],
      // Text on a computer can be selected, which needs its place on the screen. A page under another one has none, so its
      // body waits to be built until it is laid out.
      body: context.onCard ? LayoutBuilder(builder: (_, _) => body) : body,
    );
  }
}
