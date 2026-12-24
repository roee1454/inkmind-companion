import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/platform/url_opener.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../logic/ai_agents.dart';
import '../state/settings_state.dart';
import 'ai_connect_sheet.dart';

Future<void> showAiChatConnectSheet(BuildContext context, AiAgent agent) =>
    showTeamSheet<void>(context, (_) => AiChatConnectSheet(agent: agent));

/// Connecting a chat app (Claude, ChatGPT): nothing to make or keep secret here. The app is given the server's address,
/// opens a browser sign-in with Google by itself, and this sheet watches the list of accesses until the app has made
/// its first call, so the member sees that it worked without leaving.
class AiChatConnectSheet extends ConsumerStatefulWidget {
  const AiChatConnectSheet({super.key, required this.agent});

  final AiAgent agent;

  @override
  ConsumerState<AiChatConnectSheet> createState() => _AiChatConnectSheetState();
}

class _AiChatConnectSheetState extends ConsumerState<AiChatConnectSheet> {
  static const _poll = Duration(seconds: 4);

  late final DateTime _openedAt = DateTime.now().subtract(
    const Duration(minutes: 1),
  );
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(_poll, (_) {
      if (_progress() == AiConnectProgress.connected) {
        _timer?.cancel();
        return;
      }
      unawaited(ref.read(accessTokensProvider.notifier).refresh());
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  AiConnectProgress _progress() => aiConnectProgress(
    ref.read(accessTokensProvider).value ?? const [],
    widget.agent,
    _openedAt,
  );

  Future<void> _copyAndOpen(String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!mounted) return;
    AppToast.show(context, 'הכתובת הועתקה');
    final target = widget.agent.chatAppUrl;
    if (target != null) await ref.read(urlOpenerProvider).open(target);
  }

  @override
  Widget build(BuildContext context) {
    final agent = widget.agent;
    final progress = aiConnectProgress(
      ref.watch(accessTokensProvider).value ?? const [],
      agent,
      _openedAt,
    );
    if (progress == AiConnectProgress.connected) {
      return _Connected(agent: agent);
    }
    final url = mcpUrl(ref.watch(appConfigProvider).apiBaseUrl);
    final c = context.colors;
    final desk = context.onDesk;
    return TeamSheetFrame(
      title: 'חיבור ל-${agent.label}',
      subtitle: context.explain('באפליקציה או באתר, בלי טרמינל'),
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          if (desk)
            AiSteps(
              steps: [
                for (final (i, step) in agent.chatSteps.indexed)
                  i == agent.chatSteps.length - 1 ? '${agent.label} יפתח חלון כניסה. $step' : step,
              ],
              command: url,
              commandAt: 1,
            )
          else ...[
            Text(
              'הדביקו את הכתובת כמחבר חדש. ${agent.label} יפתח חלון כניסה, ואתם מאשרים שם.',
              style: AppText.bodyMedium.copyWith(color: c.textSecondary),
            ),
            AiCommandBlock(command: url),
            for (final (i, step) in agent.chatSteps.indexed)
              AiStepRow(number: i + 1, text: step),
          ],
          Container(
            padding: const EdgeInsets.all(Space.md),
            decoration: BoxDecoration(
              color: context.inset,
              borderRadius: Radii.circular(desk ? Radii.inner : Radii.md),
            ),
            child: Row(
              spacing: Space.md,
              children: [
                const AppSpinner(),
                Expanded(
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      progress == AiConnectProgress.approved
                          ? 'אושר. ממתין לשאלה הראשונה של ${agent.label}…'
                          : 'ממתין לחיבור של ${agent.label}…',
                      style: AppText.bodyMedium.copyWith(color: c.textPrimary),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: agent.chatAppUrl == null
            ? 'העתקת הכתובת'
            : 'העתקה ופתיחת ${agent.label}',
        primaryIcon: AppIcons.copy,
        onPrimary: () => _copyAndOpen(url),
        secondaryLabel: 'סגירה',
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}

class _Connected extends ConsumerWidget {
  const _Connected({required this.agent});

  final AiAgent agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final email = ref.watch(settingsViewerProvider).email;
    if (context.onDesk) return _desk(context, email);
    return TeamSheetFrame(
      title: '${agent.label} מחובר',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          const Center(child: _DoneSign()),
          Text(
            '${email == null ? 'אושר' : 'אושר עם $email'}. אפשר לשאול אותו עכשיו: "אילו תורים יש לי מחר?". הגישה תקפה 90 יום, ואפשר לנתק אותה בכל רגע מהרשימה.',
            textAlign: TextAlign.center,
            style: AppText.bodyMedium.copyWith(color: c.textSecondary),
          ),
        ],
      ),
      footer: SheetActions(
        primaryLabel: 'סיום',
        onPrimary: () => Navigator.of(context).pop(),
      ),
    );
  }

  /// On a computer the dialog has done its work, so it says so in a small one.
  Widget _desk(BuildContext context, String? email) {
    final c = context.colors;
    final quiet = AppText.bodyMedium.copyWith(color: c.textSecondary);
    void close() => Navigator.of(context).pop();
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kSmallDialogWidth),
      child: TeamSheetFrame(
        title: '${agent.label} מחובר',
        onClose: close,
        body: Column(
          spacing: Space.sm,
          children: [
            const _DoneSign(),
            const SizedBox.shrink(),
            Text(email == null ? 'אושר.' : 'אושר עם \u2066$email\u2069.', textAlign: TextAlign.center, style: quiet),
            Text('אפשר לשאול אותו עכשיו:', textAlign: TextAlign.center, style: quiet),
            Text('"אילו תורים יש לי מחר?"', textAlign: TextAlign.center, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
            // Two lines of about the same length.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 240),
              child: Text('הגישה תקפה 90 יום, ואפשר לנתק אותה בכל רגע מהרשימה.', textAlign: TextAlign.center, style: quiet),
            ),
          ],
        ),
        footer: DialogEnterTarget(onEnter: close, child: AppButton(label: 'סיום', expand: true, onPressed: close)),
      ),
    );
  }
}

class _DoneSign extends StatelessWidget {
  const _DoneSign();

  @override
  Widget build(BuildContext context) => Container(
    width: 72,
    height: 72,
    decoration: BoxDecoration(
      color: context.colors.bgSuccessSubtle,
      shape: BoxShape.circle,
    ),
    child: AppGlyphIcon(AppIcons.check, size: 36, color: context.colors.textSuccess),
  );
}
