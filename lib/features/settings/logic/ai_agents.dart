import '../data/settings_models.dart';
import 'settings_format.dart' show ago;

/// The AI assistants a studio member can hand a personal access token to. What each one takes is what its command line
/// accepts: a bearer header on a streamable-HTTP MCP address. The chat apps (claude.ai, ChatGPT on the web) want a sign-in
/// flow instead of a pasted token, so they are not here yet.
enum AiAgent {
  claude('Claude', 'Claude Code'),
  chatgpt('ChatGPT', 'Codex של OpenAI'),
  gemini('Gemini', 'Gemini CLI'),
  other('אחר', 'עוזר או כלי אחר (MCP)');

  const AiAgent(this.label, this.tool);

  /// The name people know it by.
  final String label;

  /// The program the command is for.
  final String tool;

  /// Whose access this is, by the name it was given ([tokenName], or the server's own for a chat app).
  static AiAgent ofName(String name) => values.firstWhere((a) => a != other && name.startsWith(a.label), orElse: () => other);

  /// The steps from "I have the command" to "the assistant answers about the studio", in order.
  List<String> get steps => switch (this) {
    AiAgent.claude => const [
      'פתחו טרמינל במחשב שבו Claude Code מותקן.',
      'הדביקו את הפקודה ולחצו Enter. היא מוסיפה את הסטודיו כשרת MCP בשם inkmind.',
      'הריצו claude mcp list ווודאו ש-inkmind מופיע. בתוך Claude Code אפשר גם להקליד /mcp.',
      'שאלו, למשל: "אילו תורים יש לי מחר?"',
    ],
    AiAgent.chatgpt => const [
      'פתחו טרמינל במחשב שבו Codex מותקן.',
      'הדביקו את שתי השורות והריצו אותן באותו חלון. השורה הראשונה שומרת את הגישה במשתנה סביבה, והשנייה מוסיפה את הסטודיו כשרת MCP בשם inkmind.',
      'הריצו codex mcp list ווודאו ש-inkmind מופיע.',
      'המשתנה חי רק בחלון הזה. כדי שיישאר, הוסיפו את שורת ה-export לקובץ ההגדרות של הטרמינל (למשל ‎~/.zshrc‎).',
      'שאלו, למשל: "אילו תורים יש לי מחר?"',
    ],
    AiAgent.gemini => const [
      'פתחו טרמינל במחשב שבו Gemini CLI מותקן.',
      'הדביקו את הפקודה ולחצו Enter. היא מוסיפה את הסטודיו כשרת MCP בשם inkmind.',
      'הריצו gemini mcp list ווודאו ש-inkmind מופיע, ואז הפעילו את Gemini CLI מחדש.',
      'שאלו, למשל: "אילו תורים יש לי מחר?"',
    ],
    AiAgent.other => const [
      'פתחו את הגדרות ה-MCP של העוזר ובחרו להוסיף שרת מרוחק (HTTP, "streamable HTTP").',
      'הדביקו את הכתובת בשדה ה-URL.',
      'הוסיפו כותרת בשם Authorization עם הערך Bearer ואחריו הגישה (העתיקו את שתי השורות כמו שהן).',
      'שמרו ובדקו שהעוזר מציג את הכלים של INKMIND, ואז שאלו אותו על הסטודיו.',
    ],
  };

  /// Whether the assistant has a chat app (not only a command line) that connects by signing in.
  bool get hasChatApp => this == AiAgent.claude || this == AiAgent.chatgpt;

  /// The steps in the chat app: add a custom connector with the server address, then sign in with Google. No access is pasted.
  List<String> get chatSteps => switch (this) {
    AiAgent.claude => const [
      'ב-Claude: הגדרות › מחברים › הוספת מחבר מותאם אישית.',
      'הדביקו את הכתובת ולחצו התחברות.',
      'היכנסו עם Google, בחרו אם הוא נציג צוות או בצפייה בלבד, ואשרו.',
    ],
    AiAgent.chatgpt => const [
      'ב-ChatGPT: הגדרות › חיבורים (Connectors) › הוספת חיבור מותאם אישית (MCP).',
      'הדביקו את הכתובת ולחצו התחברות.',
      'היכנסו עם Google, בחרו אם הוא נציג צוות או בצפייה בלבד, ואשרו.',
    ],
    _ => const [],
  };

  /// Where the chat app keeps its connectors, opened next to copying the address.
  Uri? get chatAppUrl => switch (this) {
    AiAgent.claude => Uri.parse('https://claude.ai/settings/connectors'),
    AiAgent.chatgpt => Uri.parse('https://chatgpt.com/#settings/Connectors'),
    _ => null,
  };

  /// What the access is called in the list: who it was made for, and when.
  String tokenName(DateTime now) =>
      '$label · ${now.day}.${now.month}.${now.year % 100}';
}

/// The address of the MCP endpoint on the server the app talks to.
String mcpUrl(String apiBaseUrl) =>
    '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/v1/mcp';

/// The text to paste into [agent]'s command line so it connects to [url] with [token].
String connectCommand(
  AiAgent agent, {
  required String url,
  required String token,
}) => switch (agent) {
  AiAgent.claude =>
    'claude mcp add --transport http inkmind $url --header "Authorization: Bearer $token"',
  AiAgent.chatgpt =>
    'export INKMIND_TOKEN=$token\ncodex mcp add inkmind --url $url --bearer-token-env-var INKMIND_TOKEN',
  AiAgent.gemini =>
    'gemini mcp add --transport http --header "Authorization: Bearer $token" inkmind $url',
  AiAgent.other => 'URL: $url\nAuthorization: Bearer $token',
};

/// How long a new access lasts, as the choices on the connect sheet.
enum AiAccessLifetime {
  month('30 יום', 30),
  quarter('90 יום', 90),
  none('ללא הגבלה', null);

  const AiAccessLifetime(this.label, this.days);

  final String label;
  final int? days;
}

/// Where a chat-app connection stands while its sheet is open.
enum AiConnectProgress {
  /// Nothing yet: the assistant has not been approved.
  waiting,

  /// Approved in the browser; the assistant has not asked anything yet.
  approved,

  /// The assistant made its first call.
  connected,
}

/// Reads the list of accesses for the one an OAuth sign-in made for [agent] since the sheet opened ([since]). The server
/// names it "assistant · date" and stamps its first use, so no extra route is needed.
AiConnectProgress aiConnectProgress(
  List<AccessToken> tokens,
  AiAgent agent,
  DateTime since,
) {
  final mine = tokens.where(
    (t) =>
        t.revokedAt == null &&
        t.name.startsWith('${agent.label} ·') &&
        !t.createdAt.isBefore(since),
  );
  if (mine.isEmpty) return AiConnectProgress.waiting;
  return mine.any((t) => t.lastUsedAt != null)
      ? AiConnectProgress.connected
      : AiConnectProgress.approved;
}

/// When an access was last used, in words.
String accessLastUse(AccessToken token, DateTime now) =>
    token.lastUsedAt == null ? 'עוד לא היה בשימוש' : 'שימוש אחרון ${ago(token.lastUsedAt!, now: now)}';

/// "פג בעוד 6 ימים" when an access ends within two weeks, otherwise null.
String? accessExpiryNote(AccessToken token, DateTime now) {
  final end = token.expiresAt;
  if (end == null || !token.isActive(now)) return null;
  final days = end.difference(now).inDays;
  if (days > 14) return null;
  return days < 1
      ? 'פג היום'
      : days == 1
      ? 'פג מחר'
      : 'פג בעוד $days ימים';
}
