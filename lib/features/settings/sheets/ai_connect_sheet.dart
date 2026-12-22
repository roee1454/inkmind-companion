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
    if (created == null) {
      return TeamSheetFrame(
        title: 'חיבור ל-${agent.label}',
        subtitle: agent.tool,
        onClose: () => Navigator.of(context).pop(),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.lg,
          children: [
            Text(
              '${agent.label} יתחבר לסטודיו בשמכם, ואפשר לנתק אותו בכל רגע.',
              style: AppText.bodyMedium.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
            if (_error != null)
              AppBanner(message: _error!, tone: FeedbackTone.danger),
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
        ),
        footer: SheetActions(
          primaryLabel: _busy ? 'יוצרים…' : 'יצירת גישה',
          onPrimary: _busy ? null : _create,
          secondaryLabel: 'ביטול',
          onSecondary: _busy ? null : () => Navigator.of(context).pop(),
        ),
      );
    }
    final command = connectCommand(agent, url: url, token: created.secret);
    return TeamSheetFrame(
      title: 'הגישה מוכנה',
      subtitle: '${created.token.access.label} · ${agent.tool}',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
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
      ),
      footer: SheetActions(
        primaryLabel: 'העתקת הפקודה',
        onPrimary: () => _copy(command, 'הפקודה הועתקה'),
        secondaryLabel: 'העתקת הגישה בלבד',
        onSecondary: () => _copy(created.secret, 'הגישה הועתקה'),
      ),
    );
  }
}

/// The text to paste, as it will run: left to right, selectable, never wrapped mid-word by the right-to-left page.
class AiCommandBlock extends StatelessWidget {
  const AiCommandBlock({super.key, required this.command});

  final String command;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.all(Space.md),
      decoration: BoxDecoration(
        color: c.bgSubtle,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SelectableText(
          command,
          style: AppText.bodySmall.copyWith(
            color: c.textPrimary,
            fontFamily: 'monospace',
            height: 1.5,
          ),
        ),
      ),
    );
  }
}

/// One numbered step of the instructions.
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
