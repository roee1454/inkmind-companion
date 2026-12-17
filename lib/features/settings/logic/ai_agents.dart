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

  /// The steps in the chat app: add a custom connector with the server address, then sign in. No access is pasted.
  List<String> get chatSteps => switch (this) {
    AiAgent.claude => const [
      'פתחו את Claude (באתר claude.ai או באפליקציה) והיכנסו להגדרות, ל"מחברים" (Connectors).',
      'בחרו להוסיף מחבר מותאם אישית והדביקו את הכתובת שהעתקתם.',
      'לחצו "התחברות", היכנסו עם האימייל שלכם והזינו את הקוד שנשלח אליכם, ואשרו את הגישה.',
      'שאלו, למשל: "אילו תורים יש לי מחר?"',
    ],
    AiAgent.chatgpt => const [
      'פתחו את ChatGPT באתר והיכנסו להגדרות, ל"חיבורים" (Connectors).',
      'הוסיפו חיבור מותאם אישית (MCP) והדביקו את הכתובת שהעתקתם.',
      'כשתתבקשו, היכנסו עם האימייל שלכם והזינו את הקוד שנשלח אליכם, ואשרו את הגישה.',
      'שאלו, למשל: "אילו תורים יש לי מחר?"',
    ],
    _ => const [],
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
