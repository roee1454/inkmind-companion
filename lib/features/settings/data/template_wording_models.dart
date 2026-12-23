/// The studio's own wordings of its WhatsApp templates: what `GET /whatsapp/template-wordings` answers, as the pages
/// read it. A wording is written here, sent to Meta for approval, and replaces the wording in use once approved.
library;

enum WordingLanguage {
  he('he', 'עברית'),
  en('en', 'English');

  const WordingLanguage(this.wire, this.label);

  final String wire;
  final String label;

  bool get ltr => this == en;
}

/// Where a wording stands at Meta. [marketing]: Meta approved it, but not as a service message, so it is never sent.
/// [stopped]: Meta paused, disabled or deleted it.
enum WordingState { waiting, approved, marketing, rejected, stopped }

/// A value the server fills into a template; staff write it as `{key}`.
class TemplateVariable {
  const TemplateVariable({required this.key, required this.label, required this.exampleHe, required this.exampleEn});

  final String key;
  final String label;
  final String exampleHe;
  final String exampleEn;

  String example(WordingLanguage language) => language == WordingLanguage.en ? exampleEn : exampleHe;
}

class TemplateWording {
  const TemplateWording({
    required this.id,
    required this.templateKey,
    required this.language,
    required this.body,
    required this.state,
    required this.inUse,
    required this.submittedAt,
    this.reason,
    this.decidedAt,
    this.submittedByName,
  });

  final String id;
  final String templateKey;
  final WordingLanguage language;

  /// The text as staff wrote it, with `{name}` variables.
  final String body;
  final WordingState state;

  /// It is what customers get for this template and language.
  final bool inUse;

  /// Why Meta refused it; null unless [state] is [WordingState.rejected].
  final String? reason;
  final DateTime submittedAt;
  final DateTime? decidedAt;
  final String? submittedByName;
}

/// One template in one language: the original on Meta, the wordings sent for it, and which of them customers get.
class TemplateLanguage {
  const TemplateLanguage({
    required this.language,
    required this.originalBody,
    required this.originalApproved,
    required this.wordings,
  });

  final WordingLanguage language;

  /// The original in the form staff write (`{name}`); null when the account has none in this language.
  final String? originalBody;
  final bool originalApproved;

  /// Newest first.
  final List<TemplateWording> wordings;

  TemplateWording? get inUse => wordings.where((w) => w.inUse).firstOrNull;
  TemplateWording? get waiting => wordings.where((w) => w.state == WordingState.waiting).firstOrNull;

  /// The newest wording when Meta turned it down (refused it, or filed it as marketing): what staff should see first.
  TemplateWording? get turnedDown {
    final newest = wordings.firstOrNull;
    return newest != null && (newest.state == WordingState.rejected || newest.state == WordingState.marketing)
        ? newest
        : null;
  }

  /// The text customers get now, with `{name}` variables; null while nothing approved exists in this language.
  String? get sentBody => inUse?.body ?? (originalApproved ? originalBody : null);

  /// What a new wording starts from: the text in use, or the original while it waits for Meta.
  String get draft => inUse?.body ?? originalBody ?? '';

  /// Wordings that are neither in use, waiting, nor the one shown as turned down: what staff can go back to or clear.
  List<TemplateWording> get others => [
    for (final w in wordings)
      if (!w.inUse && w.state != WordingState.waiting && w.id != turnedDown?.id) w,
  ];
}

class WordingTemplate {
  const WordingTemplate({
    required this.key,
    required this.label,
    required this.when,
    required this.step,
    required this.variables,
    required this.languages,
  });

  /// The template's name in the catalog and on Meta (`hold_reminder`).
  final String key;
  final String label;

  /// When it is sent, in one line.
  final String when;

  /// The step of the customer's journey (1 to 7); null for a template outside it.
  final int? step;
  final List<TemplateVariable> variables;
  final List<TemplateLanguage> languages;

  TemplateLanguage of(WordingLanguage language) => languages.firstWhere(
    (l) => l.language == language,
    orElse: () => TemplateLanguage(language: language, originalBody: null, originalApproved: false, wordings: const []),
  );
}

class TemplateWordingsData {
  const TemplateWordingsData({required this.canSubmit, required this.templates});

  /// False while the WhatsApp account cannot send a wording to Meta (the business account is not set up on the server).
  final bool canSubmit;
  final List<WordingTemplate> templates;

  WordingTemplate? of(String key) => templates.where((t) => t.key == key).firstOrNull;

  /// The templates outside the bot's journey: staff pick them in a chat, or an action of theirs sends them.
  List<WordingTemplate> get staffOnly => [
    for (final t in templates)
      if (t.step == null) t,
  ];
}
