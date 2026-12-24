import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/settings_models.dart';
import '../logic/ai_agents.dart';
import 'ai_agent_mark.dart';
import 'settings_frame.dart';

/// The AI assistants page on a computer: who is connected stands first, then the ways to connect one (a chat app straight
/// away, the command line folded into one line), and at the end the accesses that no longer work.
class AiDesk extends StatefulWidget {
  const AiDesk({
    super.key,
    required this.tokens,
    required this.onConnect,
    required this.onConnectChat,
    required this.onRevoke,
    this.onRefresh,
    this.account,
    this.now,
  });

  final List<AccessToken> tokens;
  final ValueChanged<AiAgent> onConnect;
  final ValueChanged<AiAgent> onConnectChat;
  final ValueChanged<AccessToken> onRevoke;
  final Future<void> Function()? onRefresh;

  /// The signed-in member's address: every access here acts as them.
  final String? account;

  /// For tests; the clock otherwise.
  final DateTime? now;

  @override
  State<AiDesk> createState() => _AiDeskState();
}

class _AiDeskState extends State<AiDesk> {
  bool _commandLine = false;
  bool _allPast = false;

  static const _shownPast = 3;

  /// Under this width a badge beside the button would leave the words no room: it goes before the note.
  static const double _narrow = 380;

  @override
  Widget build(BuildContext context) {
    final at = widget.now ?? DateTime.now();
    final live = widget.tokens.where((t) => t.isActive(at)).toList();
    final past = widget.tokens.where((t) => !t.isActive(at)).toList();
    final first = widget.tokens.isEmpty;
    final account = widget.account;
    return SettingsForm(
      onRefresh: widget.onRefresh,
      children: [
        if (live.isNotEmpty)
          SettingsGroup(
            title: 'מחוברים (${live.length})',
            intro: 'עובדים בשמכם${account == null ? '' : ', עם \u2066$account\u2069'}. כדי לשנות מה עוזר יכול לעשות, מנתקים ומחברים אותו מחדש.',
            margin: EdgeInsets.zero,
            children: [for (final t in live) _access(t, at)],
          ),
        _connect(first: first),
        if (first)
          const SettingsGroup(
            title: 'מחוברים',
            intro: 'עוד לא חיברתם עוזר. הגישות שתיצרו יופיעו כאן, ואפשר לנתק אותן בכל רגע.',
            margin: EdgeInsets.zero,
            children: [],
          ),
        if (past.isNotEmpty) _past(past, at),
      ],
    );
  }

  Widget _access(AccessToken token, DateTime at) {
    final works = token.isActive(at);
    final expiry = accessExpiryNote(token, at);
    final ends = expiry == null ? null : StatusBadge(label: expiry, tone: StatusTone.warning, dot: false);
    return LayoutBuilder(
      key: ValueKey(token.id),
      builder: (context, box) => _accessLine(token, at, works: works, ends: ends, narrow: box.maxWidth < _narrow),
    );
  }

  Widget _accessLine(AccessToken token, DateTime at, {required bool works, required bool narrow, Widget? ends}) => SettingsLine(
    leading: _Tile(faded: !works, child: _mark(AiAgent.ofName(token.name))),
    title: token.name,
    quiet: !works,
    noteMark: narrow ? ends : null,
    note: '${token.access.label} · ${accessLastUse(token, at)}',
    state: token.revokedAt != null
        ? const StatusBadge(label: 'נותק', tone: StatusTone.neutral, dot: false)
        : !works
        ? const StatusBadge(label: 'פג תוקף', tone: StatusTone.warning, dot: false)
        : null,
    control: !works
        ? null
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!narrow) ?ends,
              SettingsLineAction('ניתוק', onPressed: () => widget.onRevoke(token)),
            ],
          ),
  );

  Widget _mark(AiAgent agent) => AiAgentMark(agent, glyphColor: context.colors.textBrand);

  Widget _connect({required bool first}) => SettingsGroup(
    title: first ? 'חיבור עוזר ראשון' : 'חיבור עוזר חדש',
    intro: 'נותנים לעוזר כתובת ומתחברים עם חשבון Google של הסטודיו.',
    margin: EdgeInsets.zero,
    children: [
      for (final a in AiAgent.values.where((a) => a.hasChatApp)) _assistant(a, 'באפליקציה או באתר', widget.onConnectChat),
      SettingsLine(
        leading: _Tile(child: AppGlyphIcon(AppIcons.sliders, size: 20, color: context.colors.textBrand)),
        title: 'שורת פקודה (מתקדם)',
        note: 'Claude Code, Codex, Gemini CLI או כלי אחר',
        expanded: _commandLine,
        onTap: () => setState(() => _commandLine = !_commandLine),
        below: !_commandLine
            ? null
            : Padding(
                padding: const EdgeInsetsDirectional.only(start: _Tile.size + Space.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final a in AiAgent.values) ...[
                      Container(height: 1, color: context.colors.borderHair),
                      _assistant(a, a.tool, widget.onConnect),
                    ],
                  ],
                ),
              ),
      ),
    ],
  );

  Widget _assistant(AiAgent agent, String where, ValueChanged<AiAgent> onConnect) => SettingsLine(
    leading: _Tile(child: _mark(agent)),
    title: agent.label,
    note: where,
    control: AppButton(label: 'חיבור', style: AppButtonStyle.secondary, size: AppButtonSize.small, onPressed: () => onConnect(agent)),
  );

  Widget _past(List<AccessToken> all, DateTime at) {
    final hidden = all.length - _shownPast;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SettingsGroup(
          title: 'מנותקים',
          margin: EdgeInsets.zero,
          children: [for (final t in _allPast ? all : all.take(_shownPast)) _access(t, at)],
        ),
        if (hidden > 0)
          SettingsMoreButton(
            label: _allPast
                ? 'הצגת האחרונים בלבד'
                : hidden == 1
                ? 'עוד מנותק אחד'
                : 'עוד $hidden מנותקים',
            open: _allPast,
            onPressed: () => setState(() => _allPast = !_allPast),
          ),
      ],
    );
  }
}

/// What stands before a line of this page: the platform's logo, or a glyph, on a small outlined tile. The line says the
/// name, so the logo does not.
class _Tile extends StatelessWidget {
  const _Tile({required this.child, this.faded = false});

  final Widget child;

  /// The access no longer works.
  final bool faded;

  static const double size = 40;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: context.colors.bgSurface,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: context.colors.borderDefault),
      ),
      child: faded ? Opacity(opacity: 0.55, child: child) : child,
    ),
  );
}

/// The page while it loads.
class AiDeskSkeleton extends StatelessWidget {
  const AiDeskSkeleton({super.key});

  @override
  Widget build(BuildContext context) => SettingsForm(
    children: [for (final (heading, title) in const [(110.0, 130.0), (140.0, 90.0)]) _group(heading, title)],
  );

  Widget _group(double heading, double title) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Padding(padding: const EdgeInsets.symmetric(vertical: Space.sm), child: AppSkeleton(width: heading, height: 18)),
      SettingsGroup(
        margin: EdgeInsets.zero,
        children: [
          for (final less in const [0.0, 26.0])
            SettingsLineSkeleton(
              titleWidth: title - less,
              note: title + 60,
              mark: const AppSkeleton(width: _Tile.size, height: _Tile.size, radius: Radii.md),
              end: const AppSkeleton(width: 72, height: 36, radius: Radii.full),
            ),
        ],
      ),
    ],
  );
}
