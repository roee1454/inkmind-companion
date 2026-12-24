import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../data/settings_models.dart';
import '../logic/ai_agents.dart';
import '../state/settings_state.dart';

Future<void> showAiConnectSheet(BuildContext context, AiAgent agent) =>
    showTeamSheet<void>(context, (_) => AiConnectSheet(agent: agent));

/// Connecting one assistant in two steps: make its access (a name and how long it lasts), then copy the command that hands
/// it over. The secret exists on screen only in the second step; closing the sheet is the last time it can be copied.
class AiConnectSheet extends ConsumerStatefulWidget {
  const AiConnectSheet({super.key, required this.agent});

  final AiAgent agent;

  @override
  ConsumerState<AiConnectSheet> createState() => _AiConnectSheetState();
}

class _AiConnectSheetState extends ConsumerState<AiConnectSheet> {
  AiAccess _access = AiAccess.read;
  AiAccessLifetime _lifetime = AiAccessLifetime.quarter;
  bool _busy = false;
  String? _error;
  CreatedAccessToken? _created;

  Future<void> _create() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final created = await ref
          .read(accessTokensProvider.notifier)
          .create(
            name: widget.agent.tokenName(DateTime.now()),
            access: _access,
            expiresInDays: _lifetime.days,
          );
      if (mounted) setState(() => _created = created);
    } on AppError catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _copy(String text, String done) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (mounted) AppToast.show(context, done);
  }

  @override
  Widget build(BuildContext context) {
    final agent = widget.agent;
    final created = _created;
    final url = mcpUrl(ref.watch(appConfigProvider).apiBaseUrl);
    final desk = context.onDesk;
    // On a computer the assistant without a name of its own is spoken of as one.
    final unnamed = desk && agent == AiAgent.other;
    if (created == null) {
      return TeamSheetFrame(
        title: unnamed ? 'חיבור עוזר אחר' : 'חיבור ל-${agent.label}',
        subtitle: agent.tool,
        onClose: () => Navigator.of(context).pop(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            Text(
              '${unnamed ? 'העוזר' : agent.label} יתחבר לסטודיו בשמכם, ואפשר לנתק אותו בכל רגע.',
              style: AppText.bodyMedium.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            if (_error != null)
              Semantics(liveRegion: true, child: AppBanner(message: _error!, tone: FeedbackTone.danger)),
            if (desk)
              ..._deskChoices(context)
            else ...[
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.sm,
                children: [
                  Text(
                    'מה הוא יוכל לעשות',
                    style: AppText.labelLarge.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                  AppSegmentedControl(
                    options: [for (final a in AiAccess.values) a.label],
                    selectedIndex: _access.index,
                    onChanged: _busy
                        ? (_) {}
                        : (i) => setState(() => _access = AiAccess.values[i]),
                  ),
                  Text(
                    _access.meaning,
                    style: AppText.bodySmall.copyWith(
                      color: context.colors.textSecondary,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: Space.sm,
                children: [
                  Text(
                    'כמה זמן הגישה תקפה',
                    style: AppText.labelLarge.copyWith(
                      color: context.colors.textPrimary,
                    ),
                  ),
                  AppSegmentedControl(
                    options: [for (final l in AiAccessLifetime.values) l.label],
                    selectedIndex: _lifetime.index,
                    onChanged: _busy
                        ? (_) {}
                        : (i) => setState(
                            () => _lifetime = AiAccessLifetime.values[i],
                          ),
                  ),
                ],
              ),
            ],
          ],
        ),
        footer: SheetActions(
          primaryLabel: _busy ? 'יוצרים…' : 'יצירת גישה',
          onPrimary: _busy ? null : _create,
          loading: desk && _busy,
          secondaryLabel: 'ביטול',
          onSecondary: _busy ? null : () => Navigator.of(context).pop(),
        ),
      );
    }
    final command = connectCommand(agent, url: url, token: created.secret);
    return TeamSheetFrame(
      // Another page of the same dialog: it starts from its top.
      key: desk ? const ValueKey('ready') : null,
      title: 'הגישה מוכנה',
      subtitle: '${created.token.access.label} · ${agent.tool}',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (desk) ...[
            const AppBanner(
              title: 'הגישה מופיעה כאן פעם אחת בלבד',
              message: 'אחרי שסוגרים את החלון אי אפשר לראות אותה שוב, רק לבטל וליצור חדשה.',
              tone: FeedbackTone.warning,
            ),
            AiSteps(steps: agent.steps, command: command, commandAt: agent == AiAgent.other ? 2 : 1),
          ] else ...[
            const AppBanner(
              message: 'הגישה מופיעה כאן פעם אחת בלבד. אחרי שסוגרים את החלון אי אפשר לראות אותה שוב, רק לבטל וליצור חדשה.',
              tone: FeedbackTone.warning,
            ),
            Text(
              'מה עושים עכשיו',
              style: AppText.labelLarge.copyWith(
                color: context.colors.textPrimary,
              ),
            ),
            for (final (i, step) in agent.steps.indexed)
              AiStepRow(number: i + 1, text: step),
            AiCommandBlock(command: command),
          ],
        ],
      ),
      footer: SheetActions(
        primaryLabel: unnamed ? 'העתקת שתי השורות' : 'העתקת הפקודה',
        primaryIcon: AppIcons.copy,
        onPrimary: () => _copy(command, unnamed ? 'שתי השורות הועתקו' : 'הפקודה הועתקה'),
        secondaryLabel: 'העתקת הגישה בלבד',
        secondaryStyle: AppButtonStyle.secondary,
        onSecondary: () => _copy(created.secret, 'הגישה הועתקה'),
      ),
    );
  }

  /// The same two choices on a computer: both levels stand with what they mean, to compare before choosing.
  List<Widget> _deskChoices(BuildContext context) {
    final heading = AppText.labelLarge.copyWith(color: context.colors.textBrand);
    Widget part(List<Widget> children) => IgnorePointer(
      ignoring: _busy,
      child: Opacity(
        opacity: _busy ? 0.5 : 1,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
      ),
    );
    return [
      part([
        Text('מה הוא יוכל לעשות', style: heading),
        for (final a in AiAccess.values)
          AppPickRow(
            plain: true,
            title: a.label,
            detail: a.meaning,
            selected: a == _access,
            divider: a != AiAccess.values.last,
            onTap: _busy ? null : () => setState(() => _access = a),
          ),
      ]),
      part([
        Text('כמה זמן הגישה תקפה', style: heading),
        const SizedBox(height: Space.sm),
        AppSegmentedControl(
          options: [for (final l in AiAccessLifetime.values) l.label],
          selectedIndex: _lifetime.index,
          onChanged: _busy ? (_) {} : (i) => setState(() => _lifetime = AiAccessLifetime.values[i]),
        ),
      ]),
    ];
  }
}

/// The text to paste, as it will run: left to right, selectable, never wrapped mid-word by the right-to-left page.
class AiCommandBlock extends StatelessWidget {
  const AiCommandBlock({super.key, required this.command});

  final String command;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    return Container(
      padding: desk ? const EdgeInsets.symmetric(horizontal: 14, vertical: Space.md) : const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: context.inset,
        borderRadius: Radii.circular(desk ? Radii.inner : Radii.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SelectableText(
          command,
          style: desk
              ? AppText.code.copyWith(color: c.textPrimary)
              : AppText.bodySmall.copyWith(
                  color: c.textPrimary,
                  fontFamily: 'monospace',
                  height: 1.5,
                ),
        ),
      ),
    );
  }
}

/// The steps on a computer, each beside its number, with the text to paste under the step that asks for it.
class AiSteps extends StatelessWidget {
  const AiSteps({super.key, required this.steps, required this.command, required this.commandAt});

  final List<String> steps;
  final String command;

  /// Which step the command stands under, from 0.
  final int commandAt;

  /// What is typed or looked for as it is written.
  static final _typed = RegExp(r'(?:claude|codex|gemini) mcp list|\(HTTP, "streamable HTTP"\)|/mcp|~/\.zshrc|Bearer|export|Authorization');

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 14,
    children: [
      for (final (i, step) in steps.indexed)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.md,
          children: [
            Container(
              width: 26,
              height: 26,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: context.colors.bgAccentSubtle, shape: BoxShape.circle),
              child: Text('${i + 1}', style: AppText.labelMedium.copyWith(color: context.colors.textBrand, height: 1)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.sm,
                children: [
                  Text.rich(TextSpan(children: _words(step)), style: AppText.bodyMedium.copyWith(color: context.colors.textPrimary)),
                  if (i == commandAt) AiCommandBlock(command: command),
                ],
              ),
            ),
          ],
        ),
    ],
  );

  /// A command inside the Hebrew sentence keeps its own direction, its own letters and one line.
  static List<InlineSpan> _words(String step) {
    final spans = <InlineSpan>[];
    var from = 0;
    for (final m in _typed.allMatches(step)) {
      spans.add(TextSpan(text: step.substring(from, m.start)));
      final words = m[0]!.replaceAll(' ', '\u00A0');
      spans.add(
        words.startsWith('(')
            ? TextSpan(text: '(\u2066${words.substring(1, words.length - 1)}\u2069)')
            : TextSpan(text: '\u2066$words\u2069', style: const TextStyle(fontFamily: AppText.codeFamily, fontSize: 14)),
      );
      from = m.end;
    }
    return spans..add(TextSpan(text: step.substring(from)));
  }
}

/// One numbered step of the instructions on a phone.
class AiStepRow extends StatelessWidget {
  const AiStepRow({super.key, required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Space.sm,
      children: [
        SizedBox(
          width: 20,
          child: Text(
            '$number.',
            style: AppText.bodyMedium.copyWith(color: c.textSecondary),
          ),
        ),
        Expanded(
          child: Text(
            text,
            style: AppText.bodyMedium.copyWith(color: c.textPrimary),
          ),
        ),
      ],
    );
  }
}
