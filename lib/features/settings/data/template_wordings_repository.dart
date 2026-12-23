import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:inkmind_api/inkmind_api.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_providers.dart';
import '../../../core/api/problem_mapper.dart';
import 'template_wording_models.dart';

/// The wordings of the studio's WhatsApp templates on the server. The pages never see the generated DTOs.
class TemplateWordingsRepository {
  TemplateWordingsRepository(this._client);

  final ApiClient _client;

  WhatsappApi get _api => _client.api.getWhatsappApi();

  /// Every template with its original and its wordings. The server asks Meta first, so the states are current; it
  /// fails with `whatsapp_connection_failed` when Meta cannot be reached.
  Future<TemplateWordingsData> list() => guard(() async {
    final res = (await _api.templateWordingsControllerList()).data!;
    return TemplateWordingsData(
      canSubmit: res.canSubmit,
      templates: [
        for (final t in res.templates)
          WordingTemplate(
            key: t.key,
            label: t.label,
            when: t.description,
            step: t.step,
            variables: [
              for (final v in t.variables)
                TemplateVariable(key: v.key, label: v.label, exampleHe: v.example.he, exampleEn: v.example.en),
            ],
            languages: [
              for (final l in t.languages)
                TemplateLanguage(
                  language: _language(l.language.value),
                  originalBody: l.original?.body,
                  originalApproved: l.original?.approved ?? false,
                  wordings: [
                    for (final w in l.wordings)
                      TemplateWording(
                        id: w.id,
                        templateKey: w.templateKey,
                        language: _language(w.language.value),
                        body: w.body,
                        state: _state(w.state.value),
                        inUse: w.inUse,
                        reason: w.reason,
                        submittedAt: w.submittedAt,
                        decidedAt: w.decidedAt,
                        submittedByName: w.submittedByName,
                      ),
                  ],
                ),
            ],
          ),
      ],
    );
  });

  /// Sends a new wording to Meta's review. Fails with the server's words: the rule the wording breaks
  /// (`template_wording_invalid`), one already waiting (`template_wording_waiting`), or Meta's own refusal.
  Future<void> submit({required String templateKey, required WordingLanguage language, required String body}) => guard(
    () => _api.templateWordingsControllerSubmit(
      submitWordingDto: SubmitWordingDto(
        templateKey: templateKey,
        language: SubmitWordingDtoLanguageEnum.values.firstWhere((e) => e.value == language.wire),
        body: body,
      ),
    ),
  );

  /// Chooses what customers get: an approved wording, or the original when [wordingId] is null.
  Future<void> use({required String templateKey, required WordingLanguage language, required String? wordingId}) =>
      guard(
        () => _api.templateWordingsControllerUse(
          useWordingDto: UseWordingDto(
            templateKey: templateKey,
            language: UseWordingDtoLanguageEnum.values.firstWhere((e) => e.value == language.wire),
            wordingId: wordingId,
          ),
        ),
      );

  /// Removes a wording here and on Meta.
  Future<void> withdraw(String id) => guard(() => _api.templateWordingsControllerWithdraw(id: id));

  static WordingLanguage _language(String wire) => wire == 'en' ? WordingLanguage.en : WordingLanguage.he;

  static WordingState _state(String wire) => switch (wire) {
    'waiting' => WordingState.waiting,
    'approved' => WordingState.approved,
    'marketing' => WordingState.marketing,
    'rejected' => WordingState.rejected,
    _ => WordingState.stopped,
  };
}

final templateWordingsRepositoryProvider = Provider<TemplateWordingsRepository>(
  (ref) => TemplateWordingsRepository(ref.watch(apiClientProvider)),
);
