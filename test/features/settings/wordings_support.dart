import 'dart:async';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/template_wording_models.dart';
import 'package:companion/features/settings/data/template_wordings_repository.dart';

const nameVariable = TemplateVariable(key: 'name', label: 'שם הלקוח/ה', exampleHe: 'דנה', exampleEn: 'Dana');
const dayVariable = TemplateVariable(key: 'day', label: 'יום ותאריך', exampleHe: 'חמישי 24.12', exampleEn: 'Thursday 24.12');
const timeVariable = TemplateVariable(key: 'time', label: 'שעה', exampleHe: '10:00', exampleEn: '10:00');

const holdOriginal = 'היי {name}, המועד שלך ביום {day} בשעה {time} עדיין שמור לך.';

TemplateWording wordingOf({
  String id = 'w1',
  String templateKey = 'hold_reminder',
  WordingLanguage language = WordingLanguage.he,
  String body = 'היי {name}, שמרתי לך את יום {day} בשעה {time}, מחכה לתשובה.',
  WordingState state = WordingState.approved,
  bool inUse = false,
  String? reason,
  String? by = 'רועי',
}) => TemplateWording(
  id: id,
  templateKey: templateKey,
  language: language,
  body: body,
  state: state,
  inUse: inUse,
  reason: reason,
  submittedAt: DateTime(2026, 12, 20, 9),
  decidedAt: state == WordingState.waiting ? null : DateTime(2026, 12, 20, 11),
  submittedByName: by,
);

/// The hold reminder (step 3) with an approved original in both languages and the given Hebrew wordings.
WordingTemplate holdTemplate({List<TemplateWording> wordings = const [], bool originalApproved = true, String? original = holdOriginal}) =>
    WordingTemplate(
      key: 'hold_reminder',
      label: 'תזכורת לשריון',
      when: 'במקום ההודעה הקבועה, אחרי 24 שעות שקט.',
      step: 3,
      variables: const [nameVariable, dayVariable, timeVariable],
      languages: [
        TemplateLanguage(language: WordingLanguage.he, originalBody: original, originalApproved: originalApproved, wordings: wordings),
        const TemplateLanguage(
          language: WordingLanguage.en,
          originalBody: 'Hi {name}, your slot on {day} at {time} is still held for you.',
          originalApproved: true,
          wordings: [],
        ),
      ],
    );

/// The nudge (step 1), which this account has no approved original for.
const nudgeTemplate = WordingTemplate(
  key: 'booking_nudge',
  label: 'תזכורת אחרי שקט',
  when: 'כשהלקוח לא ענה בזמן שנקבע.',
  step: 1,
  variables: [nameVariable],
  languages: [
    TemplateLanguage(language: WordingLanguage.he, originalBody: null, originalApproved: false, wordings: []),
    TemplateLanguage(language: WordingLanguage.en, originalBody: null, originalApproved: false, wordings: []),
  ],
);

/// A template only staff send (no step).
const updateTemplate = WordingTemplate(
  key: 'general_update',
  label: 'עדכון כללי',
  when: 'פתיחה מחודשת של חלון ההודעות מול הלקוח/ה.',
  step: null,
  variables: [nameVariable],
  languages: [
    TemplateLanguage(language: WordingLanguage.he, originalBody: 'היי {name}, רציתי לעדכן אותך.', originalApproved: true, wordings: []),
    TemplateLanguage(language: WordingLanguage.en, originalBody: null, originalApproved: false, wordings: []),
  ],
);

/// An in-memory server for the template wordings: it keeps them the way the real one does (one waiting per template
/// and language, only an approved one can be used) and records what was asked.
class FakeTemplateWordings implements TemplateWordingsRepository {
  FakeTemplateWordings({List<WordingTemplate>? templates, this.canSubmit = true, this.errors = const {}, this.gates = const {}})
    : templates = templates ?? [nudgeTemplate, holdTemplate(), updateTemplate];

  List<WordingTemplate> templates;
  bool canSubmit;

  /// Calls that fail, by name (`list`, `submit`, `use`, `withdraw`).
  Map<String, AppError> errors;

  /// Calls that wait until their completer finishes, by the same names.
  Map<String, Completer<void>> gates;

  final calls = <String>[];
  var _seq = 0;

  Future<void> _enter(String call) async {
    final gate = gates[call];
    if (gate != null) await gate.future;
    final error = errors[call];
    if (error != null) throw error;
  }

  void _replace(String key, WordingLanguage language, List<TemplateWording> Function(List<TemplateWording> old) change) {
    templates = [
      for (final t in templates)
        if (t.key != key)
          t
        else
          WordingTemplate(
            key: t.key,
            label: t.label,
            when: t.when,
            step: t.step,
            variables: t.variables,
            languages: [
              for (final l in t.languages)
                if (l.language != language)
                  l
                else
                  TemplateLanguage(
                    language: l.language,
                    originalBody: l.originalBody,
                    originalApproved: l.originalApproved,
                    wordings: change(l.wordings),
                  ),
            ],
          ),
    ];
  }

  static TemplateWording _copy(TemplateWording w, {required bool inUse}) => TemplateWording(
    id: w.id,
    templateKey: w.templateKey,
    language: w.language,
    body: w.body,
    state: w.state,
    inUse: inUse,
    reason: w.reason,
    submittedAt: w.submittedAt,
    decidedAt: w.decidedAt,
    submittedByName: w.submittedByName,
  );

  @override
  Future<TemplateWordingsData> list() async {
    calls.add('list');
    await _enter('list');
    return TemplateWordingsData(canSubmit: canSubmit, templates: templates);
  }

  @override
  Future<void> submit({required String templateKey, required WordingLanguage language, required String body}) async {
    calls.add('submit $templateKey ${language.wire} $body');
    await _enter('submit');
    _replace(
      templateKey,
      language,
      (old) => [
        TemplateWording(
          id: 'new${++_seq}',
          templateKey: templateKey,
          language: language,
          body: body,
          state: WordingState.waiting,
          inUse: false,
          submittedAt: DateTime(2026, 12, 23, 12),
          submittedByName: 'דנה כהן',
        ),
        ...old,
      ],
    );
  }

  @override
  Future<void> use({required String templateKey, required WordingLanguage language, required String? wordingId}) async {
    calls.add('use $templateKey ${language.wire} $wordingId');
    await _enter('use');
    _replace(templateKey, language, (old) => [for (final w in old) _copy(w, inUse: w.id == wordingId)]);
  }

  @override
  Future<void> withdraw(String id) async {
    calls.add('withdraw $id');
    await _enter('withdraw');
    for (final t in templates) {
      for (final l in t.languages) {
        if (l.wordings.any((w) => w.id == id)) {
          _replace(t.key, l.language, (old) => [for (final w in old) if (w.id != id) w]);
          return;
        }
      }
    }
  }
}
