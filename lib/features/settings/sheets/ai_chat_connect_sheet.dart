import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_providers.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../team/widgets/team_sheet.dart';
import '../logic/ai_agents.dart';
import 'ai_connect_sheet.dart';

Future<void> showAiChatConnectSheet(BuildContext context, AiAgent agent) =>
    showTeamSheet<void>(context, (_) => AiChatConnectSheet(agent: agent));

/// Connecting a chat app (Claude, ChatGPT): nothing to make or keep secret here. The app is given the server's address,
/// opens a sign-in by itself, and the access it gets shows in the list under it like any other.
class AiChatConnectSheet extends ConsumerWidget {
  const AiChatConnectSheet({super.key, required this.agent});

  final AiAgent agent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final url = mcpUrl(ref.watch(appConfigProvider).apiBaseUrl);
    return TeamSheetFrame(
      title: 'חיבור ל-${agent.label}',
      subtitle: 'באפליקציה או באתר, בלי טרמינל',
      onClose: () => Navigator.of(context).pop(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          Text(
            'הכתובת הזאת היא כל מה ש-${agent.label} צריך. הוא יבקש להתחבר, אתם מאשרים, והגישה תופיע ברשימת המחוברים כאן.',
            style: AppText.bodyMedium.copyWith(
              color: context.colors.textSecondary,
            ),
          ),
          AiCommandBlock(command: url),
          Text(
            'מה עושים עכשיו',
            style: AppText.labelLarge.copyWith(
              color: context.colors.textPrimary,
            ),
          ),
          for (final (i, step) in agent.chatSteps.indexed)
            AiStepRow(number: i + 1, text: step),
        ],
      ),
      footer: SheetActions(
        primaryLabel: 'העתקת הכתובת',
        onPrimary: () async {
          await Clipboard.setData(ClipboardData(text: url));
          if (context.mounted) AppToast.show(context, 'הכתובת הועתקה');
        },
        secondaryLabel: 'סגירה',
        onSecondary: () => Navigator.of(context).pop(),
      ),
    );
  }
}
