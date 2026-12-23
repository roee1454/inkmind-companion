import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/template_wording_models.dart';
import '../data/template_wordings_repository.dart';
import 'settings_state.dart';

/// The studio's wordings of its WhatsApp templates. Every change is followed by a fresh read, because the server asks
/// Meta on each read and Meta sometimes answers a new wording at once.
class TemplateWordingsSection extends SettingsSection<TemplateWordingsData> {
  TemplateWordingsRepository get _wordings => ref.read(templateWordingsRepositoryProvider);

  @override
  Future<TemplateWordingsData> load() => _wordings.list();

  Future<void> submit({required String templateKey, required WordingLanguage language, required String body}) async {
    await _wordings.submit(templateKey: templateKey, language: language, body: body);
    await _changed();
  }

  /// [wordingId] null goes back to the original.
  Future<void> use({required String templateKey, required WordingLanguage language, required String? wordingId}) async {
    await _wordings.use(templateKey: templateKey, language: language, wordingId: wordingId);
    await _changed();
  }

  Future<void> withdraw(String id) async {
    await _wordings.withdraw(id);
    await _changed();
  }

  /// The chat's template list and the badges of the bot pages read the same templates.
  Future<void> _changed() async {
    await refresh();
    ref.invalidate(whatsappProvider);
  }
}

final templateWordingsProvider = AsyncNotifierProvider<TemplateWordingsSection, TemplateWordingsData>(
  TemplateWordingsSection.new,
  retry: (_, _) => null,
);
