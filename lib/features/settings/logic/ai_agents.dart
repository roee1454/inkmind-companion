/// The AI assistants a studio member can hand a personal access token to. What each one takes is what its command line
/// accepts: a bearer header on a streamable-HTTP MCP address. The chat apps (claude.ai, ChatGPT on the web) want a sign-in
/// flow instead of a pasted token, so they are not here yet.
enum AiAgent {
  claude('Claude', 'Claude Code', 'הדביקו את הפקודה בטרמינל, ו-Claude Code מתחבר לסטודיו.'),
  chatgpt('ChatGPT', 'Codex של OpenAI', 'הדביקו את שתי השורות בטרמינל, ו-Codex מתחבר לסטודיו.'),
  gemini('Gemini', 'Gemini CLI', 'הדביקו את הפקודה בטרמינל, ו-Gemini מתחבר לסטודיו.'),
  other('אחר', 'עוזר או כלי אחר (MCP)', 'הדביקו את הכתובת ואת כותרת ה-Authorization בהגדרות ה-MCP של העוזר שלכם.');

  const AiAgent(this.label, this.tool, this.howTo);

  /// The name people know it by.
  final String label;

  /// The program the command is for.
  final String tool;

  /// One line: what to do with the command.
  final String howTo;

  /// What the access is called in the list: who it was made for, and when.
  String tokenName(DateTime now) => '$label · ${now.day}.${now.month}.${now.year % 100}';
}

/// The address of the MCP endpoint on the server the app talks to.
String mcpUrl(String apiBaseUrl) => '${apiBaseUrl.replaceFirst(RegExp(r'/+$'), '')}/v1/mcp';

/// The text to paste into [agent]'s command line so it connects to [url] with [token].
String connectCommand(AiAgent agent, {required String url, required String token}) => switch (agent) {
  AiAgent.claude => 'claude mcp add --transport http inkmind $url --header "Authorization: Bearer $token"',
  AiAgent.chatgpt => 'export INKMIND_TOKEN=$token\ncodex mcp add inkmind --url $url --bearer-token-env-var INKMIND_TOKEN',
  AiAgent.gemini => 'gemini mcp add --transport http --header "Authorization: Bearer $token" inkmind $url',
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
