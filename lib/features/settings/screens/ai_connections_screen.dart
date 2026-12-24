import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/errors/app_error.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/ai_agents.dart';
import '../sheets/ai_chat_connect_sheet.dart';
import '../sheets/ai_connect_sheet.dart';
import '../state/settings_state.dart';
import '../widgets/ai_agent_mark.dart';
import '../widgets/ai_desk.dart';
import '../widgets/settings_frame.dart';

/// Hand an AI assistant the studio's data: pick which one, get its access, paste one command. Under that, the accesses
/// already made, each of which can be cut off with one tap. An access acts as the member who made it, so an artist, who
/// may not make one, only sees why.
class AiConnectionsScreen extends ConsumerWidget {
  const AiConnectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final admin = ref.watch(settingsViewerProvider).isAdmin;
    return SettingsPageFrame(
      title: 'עוזרי AI',
      subtitle: admin ? _about : null,
      fill: true,
      body: admin
          ? SectionView<List<AccessToken>>(
              value: ref.watch(accessTokensProvider),
              onRetry: ref.read(accessTokensProvider.notifier).retry,
              skeleton: context.onCard ? const AiDeskSkeleton() : const FormSkeleton(fields: 2),
              builder: (context, tokens) => context.onCard
                  ? AiDesk(
                      tokens: tokens,
                      onConnect: (a) => showAiConnectSheet(context, a),
                      onConnectChat: (a) => showAiChatConnectSheet(context, a),
                      onRevoke: (t) => _revoke(context, ref, t),
                      onRefresh: ref.read(accessTokensProvider.notifier).refresh,
                      account: ref.watch(settingsViewerProvider).email,
                    )
                  : AppRefresh(
                      onRefresh: ref.read(accessTokensProvider.notifier).refresh,
                      child: AiConnectionsView(
                        tokens: tokens,
                        onConnect: (a) => showAiConnectSheet(context, a),
                        onConnectChat: (a) => showAiChatConnectSheet(context, a),
                        onRevoke: (t) => _revoke(context, ref, t),
                        account: ref.watch(settingsViewerProvider).email,
                      ),
                    ),
            )
          : context.onCard
          ? const Center(
              child: SingleChildScrollView(
                child: AppEmptyState(
                  icon: AppIcons.lock,
                  title: 'העמוד הזה לבעלים ולמנהלים',
                  description: 'רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.',
                ),
              ),
            )
          : const Padding(
              padding: EdgeInsets.all(Space.lg),
              child: ReadOnlyNotice(),
            ),
    );
  }

  Future<void> _revoke(
    BuildContext context,
    WidgetRef ref,
    AccessToken token,
  ) async {
    final sure = await showAppDialog(
      context,
      title: 'ניתוק "${token.name}"',
      body: 'העוזר שמחובר עם הגישה הזאת יפסיק לעבוד עם הסטודיו מיד. אפשר ליצור גישה חדשה בכל רגע.',
      confirmLabel: 'ניתוק',
      cancelLabel: 'ביטול',
      destructive: true,
    );
    if (sure != true || !context.mounted) return;
    try {
      await ref.read(accessTokensProvider.notifier).revoke(token.id);
      if (context.mounted) AppToast.show(context, 'העוזר נותק');
    } on AppError catch (e) {
      if (context.mounted)
        AppToast.show(context, e.message, tone: FeedbackTone.danger);
    }
  }
}

/// What the page is for.
const _about = 'שאלו עוזר AI על הלקוחות, התורים והתשלומים, או חברו אותו כנציג צוות שעובד באפליקציה בשמכם.';

/// The page on a phone, without any loading of its own.
class AiConnectionsView extends StatelessWidget {
  const AiConnectionsView({
    super.key,
    required this.tokens,
    required this.onConnect,
    required this.onConnectChat,
    required this.onRevoke,
    this.account,
    this.now,
  });

  final List<AccessToken> tokens;
  final void Function(AiAgent agent) onConnect;
  final void Function(AiAgent agent) onConnectChat;
  final void Function(AccessToken token) onRevoke;

  /// The signed-in member's address: every access here acts as them.
  final String? account;

  /// For tests; the clock otherwise.
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final at = now ?? DateTime.now();
    final live = tokens.where((t) => t.isActive(at)).toList();
    final past = tokens.where((t) => !t.isActive(at)).toList();
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: Space.xxl),
      children: [
        if (!context.onPhone)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.lg, Space.lg, 0),
            child: Text(
              _about,
              style: AppText.bodyMedium.copyWith(color: c.textSecondary),
            ),
          ),
        SettingsGroup(
          title: context.onPhone ? 'חיבור עוזר' : 'חיבור עוזר חדש',
          footer: 'הדרך הפשוטה: נותנים לעוזר כתובת ומתחברים עם חשבון Google של הסטודיו. בלי טרמינל ובלי להעתיק גישה.',
          children: [
            for (final a in AiAgent.values.where((a) => a.hasChatApp))
              SettingsNavRow(
                leading: AiAgentMark(a),
                title: a.label,
                subtitle: 'באפליקציה או באתר',
                status: const SettingsStateText('חיבור'),
                onTap: () => onConnectChat(a),
              ),
          ],
        ),
        SettingsGroup(
          title: context.onPhone ? 'שורת פקודה' : 'שורת פקודה (מתקדם)',
          footer: 'הגישה מוצגת פעם אחת, יחד עם ההוראות לחיבור. החיבור הוא דרך שורת הפקודה של כל עוזר (Claude Code, Codex, Gemini CLI).',
          children: [
            for (final a in AiAgent.values)
              SettingsNavRow(
                leading: AiAgentMark(a),
                title: a.label,
                subtitle: a.tool,
                status: const SettingsStateText('חיבור'),
                onTap: () => onConnect(a),
              ),
          ],
        ),
        if (tokens.isEmpty && !context.onPhone)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, 0),
            child: Text(
              'עוד לא חיברתם עוזר. הגישות שתיצרו יופיעו כאן, ושם אפשר לנתק אותן.',
              style: AppText.bodySmall.copyWith(color: c.textTertiary),
            ),
          )
        else ...[
          if (live.isNotEmpty)
            SettingsGroup(
              title: 'מחוברים · ${live.length}',
              footer: 'ניתוק חותך את הגישה מיד. כדי לשנות מה עוזר יכול לעשות, מנתקים ומחברים אותו מחדש.',
              children: [
                for (final t in live)
                  _TokenRow(
                    token: t,
                    now: at,
                    account: account,
                    onTap: () => onRevoke(t),
                  ),
              ],
            ),
          if (past.isNotEmpty)
            SettingsGroup(
              title: 'מנותקים',
              children: [for (final t in past) _TokenRow(token: t, now: at, account: account)],
            ),
        ],
      ],
    );
  }
}

class _TokenRow extends StatelessWidget {
  const _TokenRow({
    required this.token,
    required this.now,
    this.account,
    this.onTap,
  });

  final AccessToken token;
  final DateTime now;
  final String? account;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final expiry = accessExpiryNote(token, now);
    return AppListRow(
      title: token.name,
      subtitle: [token.access.label, if (!context.onPhone) ?account, accessLastUse(token, now)].join(' · '),
      showChevron: false,
      showDivider: false,
      onTap: onTap,
      trailing: token.revokedAt != null
          ? const StatusBadge(
              label: 'נותק',
              tone: StatusTone.neutral,
              dot: false,
            )
          : token.isExpired(now)
          ? const StatusBadge(
              label: 'פג תוקף',
              tone: StatusTone.warning,
              dot: false,
            )
          : expiry != null
          ? StatusBadge(label: expiry, tone: StatusTone.warning, dot: false)
          : AppGlyphIcon(
              AppIcons.trash,
              color: context.colors.iconSecondary,
              size: 20,
              semanticLabel: 'ניתוק',
            ),
    );
  }
}
