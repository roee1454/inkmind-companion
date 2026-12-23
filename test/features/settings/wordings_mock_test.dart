import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/mock/mock_presets.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/chats/data/chats_repository.dart';
import 'package:companion/features/settings/data/template_wording_models.dart';
import 'package:companion/features/settings/data/template_wordings_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/mock_sign_in.dart';

/// The wordings repository against the offline API: the generated client reads what the mock serves, and the mock
/// keeps the server's rules (one waiting wording per template and language, only an approved one in use).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ApiClient> client([String preset = MockPreset.defaultId]) async {
    final c = ApiClient(
      config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
      session: const NoSession(),
      adapter: MockApiAdapter(presetId: preset, latency: Duration.zero),
    );
    await mockSignIn(c);
    return c;
  }

  TemplateLanguage he(TemplateWordingsData d, String key) => d.of(key)!.of(WordingLanguage.he);

  test('the demo studio has a wording in every state', () async {
    final data = await TemplateWordingsRepository(await client()).list();
    expect(data.canSubmit, isTrue);
    expect(data.templates.length, 16);
    expect(data.staffOnly.map((t) => t.key), contains('general_update'));

    expect(he(data, 'hold_reminder').inUse?.body, contains('שמרתי לך'));
    expect(he(data, 'hold_reminder').others.single.state, WordingState.approved);
    expect(he(data, 'booking_nudge').waiting, isNotNull);
    expect(he(data, 'booking_nudge').sentBody, he(data, 'booking_nudge').originalBody);
    expect(he(data, 'review_request').turnedDown?.state, WordingState.marketing);
    expect(he(data, 'appointment_reminder_1d').turnedDown?.reason, contains('המבנה לא תקין'));
    expect(he(data, 'nps_request').sentBody, isNull);
    expect(data.of('hold_reminder')!.variables.map((v) => v.key), ['name', 'day', 'time', 'hoursLeft']);
    expect(data.of('hold_reminder')!.variables.first.example(WordingLanguage.en), 'Dana');
  });

  test('a new wording waits, a second one is refused, and withdrawing clears the way', () async {
    final repo = TemplateWordingsRepository(await client());
    const body = 'היי {name}, התור שלך ביום {day} בשעה {time} מחכה לך אצל {artist}, נתראה.';
    await repo.submit(templateKey: 'appointment_reminder_3d', language: WordingLanguage.he, body: body);
    var lang = he(await repo.list(), 'appointment_reminder_3d');
    expect(lang.waiting?.body, body);
    expect(lang.waiting?.submittedByName, isNotEmpty);
    expect(lang.sentBody, lang.originalBody, reason: 'the original keeps going out until Meta approves');

    await expectLater(
      repo.submit(templateKey: 'appointment_reminder_3d', language: WordingLanguage.he, body: '$body 🖤'),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'template_wording_waiting')),
    );
    // The other language has its own review.
    await repo.submit(
      templateKey: 'appointment_reminder_3d',
      language: WordingLanguage.en,
      body: 'Hi {name}, see you on {day} at {time} with {artist}, really looking forward.',
    );

    await repo.withdraw(lang.waiting!.id);
    lang = he(await repo.list(), 'appointment_reminder_3d');
    expect(lang.waiting, isNull);
    await expectLater(
      repo.withdraw('no-such-wording'),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'template_wording_not_found')),
    );
  });

  test('a wording that breaks a rule is refused in the words of the rule', () async {
    final repo = TemplateWordingsRepository(await client());
    await expectLater(
      repo.submit(templateKey: 'booking_nudge', language: WordingLanguage.en, body: '{name} hello there, how are you'),
      throwsA(
        isA<AppError>()
            .having((e) => e.code, 'code', 'template_wording_invalid')
            .having((e) => e.message, 'message', contains('שמתחיל במשתנה')),
      ),
    );
    await expectLater(
      repo.submit(templateKey: 'no_such_template', language: WordingLanguage.he, body: 'שלום לך ולכל המשפחה'),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'template_not_found')),
    );
  });

  test('going back to the original changes what the chat sends, and only an approved wording can be used', () async {
    final c = await client();
    final repo = TemplateWordingsRepository(c);
    final chats = ChatsRepository(c.api);
    Future<String> sent() async => (await chats.templates()).firstWhere((t) => t.displayName == 'תזכורת לשריון').name;
    expect(await sent(), startsWith('hold_reminder_w'));

    await repo.use(templateKey: 'hold_reminder', language: WordingLanguage.he, wordingId: null);
    var lang = he(await repo.list(), 'hold_reminder');
    expect(lang.inUse, isNull);
    expect(lang.sentBody, lang.originalBody);
    expect(await sent(), 'hold_reminder');

    final spare = lang.wordings.last;
    await repo.use(templateKey: 'hold_reminder', language: WordingLanguage.he, wordingId: spare.id);
    lang = he(await repo.list(), 'hold_reminder');
    expect(lang.inUse?.id, spare.id);

    final marketing = he(await repo.list(), 'review_request').turnedDown!;
    await expectLater(
      repo.use(templateKey: 'review_request', language: WordingLanguage.he, wordingId: marketing.id),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'template_wording_not_approved')),
    );
  });

  test('deleting the wording in use puts the original back', () async {
    final repo = TemplateWordingsRepository(await client());
    final used = he(await repo.list(), 'hold_reminder').inUse!;
    await repo.withdraw(used.id);
    final lang = he(await repo.list(), 'hold_reminder');
    expect(lang.inUse, isNull);
    expect(lang.sentBody, lang.originalBody);
  });

  test('an artist reads the wordings and cannot change them', () async {
    final repo = TemplateWordingsRepository(await client('role_artist'));
    final used = he(await repo.list(), 'hold_reminder').inUse!;
    await expectLater(repo.withdraw(used.id), throwsA(isA<AppError>().having((e) => e.status, 'status', 403)));
    await expectLater(
      repo.use(templateKey: 'hold_reminder', language: WordingLanguage.he, wordingId: null),
      throwsA(isA<AppError>().having((e) => e.status, 'status', 403)),
    );
    expect(he(await repo.list(), 'hold_reminder').inUse?.id, used.id);
  });

  test('a studio without WhatsApp has the templates but nothing to send or submit', () async {
    final repo = TemplateWordingsRepository(await client('empty_studio'));
    final data = await repo.list();
    expect(data.canSubmit, isFalse);
    expect(data.templates.length, 16);
    expect(data.templates.every((t) => t.languages.every((l) => l.sentBody == null && l.wordings.isEmpty)), isTrue);
    await expectLater(
      repo.submit(templateKey: 'booking_nudge', language: WordingLanguage.he, body: 'היי {name}, רציתי לבדוק מה שלומך היום'),
      throwsA(isA<AppError>().having((e) => e.code, 'code', 'whatsapp_not_configured')),
    );
  });
}
