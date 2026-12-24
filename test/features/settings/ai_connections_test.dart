import 'package:companion/core/api/api_client.dart';
import 'package:companion/core/api/mock/mock_api_adapter.dart';
import 'package:companion/core/api/mock/mock_presets.dart';
import 'package:companion/core/api/session_tokens.dart';
import 'package:companion/core/auth/session.dart';
import 'package:companion/core/config/app_config.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/data/settings_repository.dart';
import 'package:companion/features/settings/logic/ai_agents.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:companion/features/settings/sheets/ai_connect_sheet.dart';
import 'package:companion/features/settings/widgets/settings_frame.dart';
import 'package:companion/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finders.dart';
import '../../support/mock_sign_in.dart';
import 'settings_support.dart';

void main() {
  group('connect commands', () {
    const url = 'https://api.example.com/v1/mcp';

    test('each assistant gets the bearer header on the MCP address, with its own command', () {
      expect(
        connectCommand(AiAgent.claude, url: url, token: 'ink_x'),
        'claude mcp add --transport http inkmind $url --header "Authorization: Bearer ink_x"',
      );
      expect(
        connectCommand(AiAgent.gemini, url: url, token: 'ink_x'),
        'gemini mcp add --transport http --header "Authorization: Bearer ink_x" inkmind $url',
      );
      expect(
        connectCommand(AiAgent.chatgpt, url: url, token: 'ink_x'),
        contains(
          'codex mcp add inkmind --url $url --bearer-token-env-var INKMIND_TOKEN',
        ),
      );
      expect(
        connectCommand(AiAgent.chatgpt, url: url, token: 'ink_x'),
        startsWith('export INKMIND_TOKEN=ink_x\n'),
      );
    });

    test('the generic option is the plain address and header, to paste into any MCP client', () {
      expect(
        connectCommand(AiAgent.other, url: url, token: 'ink_x'),
        'URL: $url\nAuthorization: Bearer ink_x',
      );
      expect(AiAgent.other.label, 'אחר');
    });

    test('the address is the server base plus /v1/mcp, whatever trailing slash it has', () {
      expect(mcpUrl('https://api.example.com'), url);
      expect(mcpUrl('https://api.example.com//'), url);
    });

    test('every assistant has step by step instructions that mention the MCP server', () {
      for (final a in AiAgent.values) {
        expect(a.steps.length, greaterThanOrEqualTo(4), reason: a.label);
        expect(a.steps.any((t) => t.contains('MCP')), isTrue, reason: a.label);
      }
    });

    test('an access is named after the assistant and the day', () {
      expect(
        AiAgent.claude.tokenName(DateTime(2026, 12, 13)),
        'Claude · 13.12.26',
      );
    });
  });

  group('chat app connection', () {
    final opened = DateTime(2026, 12, 20, 10);
    AccessToken made(String name, {DateTime? used, DateTime? at, DateTime? revoked}) =>
        AccessToken(
          id: name,
          name: name,
          prefix: 'ink_',
          createdAt: at ?? opened.add(const Duration(minutes: 2)),
          lastUsedAt: used,
          revokedAt: revoked,
        );

    test('waits until an access made for that assistant after the sheet opened exists', () {
      expect(aiConnectProgress([], AiAgent.claude, opened), AiConnectProgress.waiting);
      expect(
        aiConnectProgress([made('ChatGPT · 20.12.26')], AiAgent.claude, opened),
        AiConnectProgress.waiting,
      );
      expect(
        aiConnectProgress(
          [made('Claude · 19.12.26', at: opened.subtract(const Duration(days: 1)))],
          AiAgent.claude,
          opened,
        ),
        AiConnectProgress.waiting,
      );
    });

    test('approved until the assistant makes its first call, then connected', () {
      expect(
        aiConnectProgress([made('Claude · 20.12.26')], AiAgent.claude, opened),
        AiConnectProgress.approved,
      );
      expect(
        aiConnectProgress(
          [made('Claude · 20.12.26', used: opened.add(const Duration(minutes: 3)))],
          AiAgent.claude,
          opened,
        ),
        AiConnectProgress.connected,
      );
    });

    test('a revoked access does not count', () {
      expect(
        aiConnectProgress(
          [made('Claude · 20.12.26', revoked: opened.add(const Duration(minutes: 3)))],
          AiAgent.claude,
          opened,
        ),
        AiConnectProgress.waiting,
      );
    });

    test('the steps send people to Google, not to an emailed code', () {
      for (final a in [AiAgent.claude, AiAgent.chatgpt]) {
        expect(a.chatSteps.join(' '), contains('Google'));
        expect(a.chatSteps.join(' '), isNot(contains('קוד')));
        expect(a.chatAppUrl, isNotNull);
      }
    });

    test('an access ending within two weeks says when', () {
      final now = DateTime(2026, 12, 20);
      AccessToken ends(int days) => AccessToken(
        id: 'a',
        name: 'n',
        prefix: 'ink_',
        createdAt: now,
        expiresAt: now.add(Duration(days: days, hours: 1)),
      );
      expect(accessExpiryNote(ends(6), now), 'פג בעוד 6 ימים');
      expect(accessExpiryNote(ends(1), now), 'פג מחר');
      expect(accessExpiryNote(ends(0), now), 'פג היום');
      expect(accessExpiryNote(ends(30), now), isNull);
    });
  });

  group('access token states', () {
    final now = DateTime(2026, 12, 13);
    AccessToken token({DateTime? expires, DateTime? revoked}) => AccessToken(
      id: 'a',
      name: 'n',
      prefix: 'ink_',
      createdAt: now,
      expiresAt: expires,
      revokedAt: revoked,
    );

    test('works until it is revoked or past its expiry', () {
      expect(token().isActive(now), isTrue);
      expect(
        token(expires: now.add(const Duration(days: 1))).isActive(now),
        isTrue,
      );
      expect(token(expires: now).isActive(now), isFalse);
      expect(token(revoked: now).isActive(now), isFalse);
    });
  });

  group('AI connections page', () {
    testWidgets('an admin sees the four assistants and the empty state', (
      tester,
    ) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.ai,
      );
      // Claude and ChatGPT are offered twice: as a chat app and on the command line.
      expect(find.text('Claude'), findsNWidgets(2));
      expect(find.text('ChatGPT'), findsNWidgets(2));
      expect(find.text('Gemini'), findsOneWidget);
      expect(find.text('אחר'), findsOneWidget);
      expect(
        find.textContaining('עוד לא חיברתם עוזר', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets(
      'connecting makes an access once, shows the command, and copies it',
      (tester) async {
        final repo = FakeSettingsRepository();
        String? copied;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData')
              copied = (call.arguments as Map)['text'] as String;
            return null;
          },
        );
        addTearDown(
          () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          ),
        );
        await pumpSettings(tester, repo, at: SettingsPaths.ai);
        await tester.tap(find.text('Claude').last);
        await settleSettings(tester);
        await tester.tap(button('יצירת גישה'));
        await settleSettings(tester);
        expect(
          repo.calls.where((c) => c.startsWith('createAccessToken Claude')),
          [contains('access=read')],
        );
        expect(find.textContaining('claude mcp add'), findsOneWidget);
        expect(find.textContaining('פעם אחת בלבד'), findsOneWidget);
        expect(find.textContaining('claude mcp list'), findsOneWidget);
        await tester.tap(button('העתקת הפקודה'));
        await settleSettings(tester);
        expect(copied, startsWith('claude mcp add --transport http inkmind '));
        expect(copied, contains('Bearer ink_secret'));
      },
    );

    testWidgets('an access that acts for the member is chosen, said in full, and shown in the list', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.ai);
      await tester.tap(find.text('Claude').last);
      await settleSettings(tester);
      expect(find.textContaining('לא משנה כלום'), findsOneWidget);
      await tester.tap(find.text('נציג צוות'));
      await settleSettings(tester);
      expect(find.textContaining('הודעות וואטסאפ אמיתיות'), findsOneWidget);
      await tester.tap(button('יצירת גישה'));
      await settleSettings(tester);
      expect(repo.calls, contains(allOf(startsWith('createAccessToken Claude'), contains('access=staff'))));
      expect(find.textContaining('נציג צוות · Claude Code'), findsOneWidget);
      expect(find.textContaining('נציג צוות · ', skipOffstage: false), findsNWidgets(2));
    });

    test('an access the app does not know, or none, only looks', () {
      Map<String, dynamic> row(Object? access) => {
        'id': 'a',
        'name': 'n',
        'prefix': 'ink_',
        'createdAt': '2026-12-20T10:00:00.000Z',
        'access': ?access,
      };
      expect(AccessToken.fromJson(row('staff')).access, AiAccess.staff);
      expect(AccessToken.fromJson(row('something')).access, AiAccess.read);
      expect(AccessToken.fromJson(row(null)).access, AiAccess.read);
    });

    testWidgets('a chat app is connected with an address, without making an access', (
      tester,
    ) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.ai);
      await tester.tap(find.text('Claude').first);
      await settleSettings(tester);
      expect(find.textContaining('/v1/mcp'), findsOneWidget);
      expect(find.text('העתקה ופתיחת Claude'), findsOneWidget);
      expect(find.textContaining('ממתין לחיבור של Claude'), findsOneWidget);
      expect(repo.calls.where((c) => c.startsWith('createAccessToken')), isEmpty);
    });

    testWidgets('a live access can be cut off after a confirmation', (
      tester,
    ) async {
      final repo = FakeSettingsRepository(
        tokens: [
          AccessToken(
            id: 't1',
            name: 'Gemini · 1.12.26',
            prefix: 'ink_Ab12',
            createdAt: DateTime.now(),
          ),
        ],
      );
      await pumpSettings(tester, repo, at: SettingsPaths.ai);
      await tester.scrollUntilVisible(find.text('Gemini · 1.12.26'), 200);
      await tester.ensureVisible(find.text('Gemini · 1.12.26'));
      await settleSettings(tester);
      expect(find.text('Gemini · 1.12.26'), findsOneWidget);
      await tester.tap(find.text('Gemini · 1.12.26'));
      await settleSettings(tester);
      await tester.tap(button('ניתוק'));
      await settleSettings(tester);
      expect(repo.calls, contains('revokeAccessToken t1'));
      expect(find.text('נותק'), findsOneWidget);
    });

    testWidgets('an artist is told why there is nothing to do', (tester) async {
      await pumpSettings(
        tester,
        FakeSettingsRepository(),
        at: SettingsPaths.ai,
        role: StaffRole.staff,
      );
      expect(
        find.text('רק בעלים ומנהלים יכולים לשנות את ההגדרות האלה.'),
        findsOneWidget,
      );
      expect(find.text('Claude'), findsNothing);
    });
  });

  group('AI connections page on a computer', () {
    const wide = Size(1440, 900);
    final now = DateTime.now();
    AccessToken access(String id, String name, {AiAccess may = AiAccess.read, int? endsIn, int? revoked, int? used}) => AccessToken(
      id: id,
      name: name,
      prefix: 'ink_',
      access: may,
      createdAt: now.subtract(const Duration(days: 100)),
      lastUsedAt: used == null ? null : now.subtract(Duration(minutes: used)),
      expiresAt: endsIn == null ? null : now.add(Duration(days: endsIn, hours: 1)),
      revokedAt: revoked == null ? null : now.subtract(Duration(days: revoked)),
    );
    List<AccessToken> many() => [
      access('a', 'Claude · 19.12.26', may: AiAccess.staff, used: 12),
      access('b', 'ChatGPT · 1.10.26', endsIn: 6),
      access('c', 'Claude Desktop for Studio Front Desk (MacBook Pro 16, Tel Aviv) · 1.10.26', endsIn: 1),
      access('d', 'Gemini · 2.9.26', endsIn: -3),
      for (var i = 0; i < 4; i++) access('p$i', 'Claude · $i.8.26', revoked: 5),
    ];
    Finder line(String title) => find.ancestor(of: find.text(title), matching: find.byType(SettingsLine)).first;
    Finder within(Finder of, String label) => find.descendant(of: of, matching: find.widgetWithText(AppButton, label));
    Finder commandLine() => line('שורת פקודה (מתקדם)');

    Future<void> openMake(WidgetTester tester, String tool) async {
      await tester.tap(find.text('שורת פקודה (מתקדם)'));
      await settleSettings(tester);
      await tester.tap(within(line(tool), 'חיבור'));
      await settleSettings(tester);
    }

    testWidgets('who is connected stands first, each with its button, and the line itself disconnects nothing', (tester) async {
      final repo = FakeSettingsRepository(tokens: many());
      await pumpSettings(tester, repo, at: SettingsPaths.ai, size: wide);
      expect(find.text('מחוברים (3)'), findsOneWidget);
      expect(find.text('נציג צוות · שימוש אחרון לפני 12 דקות'), findsOneWidget);
      expect(find.text('פג בעוד 6 ימים'), findsOneWidget);
      expect(tester.getTopLeft(find.text('מחוברים (3)')).dy, lessThan(tester.getTopLeft(find.text('חיבור עוזר חדש')).dy));

      await tester.tap(find.text('ChatGPT · 1.10.26'));
      await settleSettings(tester);
      expect(find.text('ניתוק "ChatGPT · 1.10.26"'), findsNothing);
      await tester.tap(within(line('ChatGPT · 1.10.26'), 'ניתוק'));
      await settleSettings(tester);
      expect(find.text('ניתוק "ChatGPT · 1.10.26"'), findsOneWidget);
      await tester.tap(button('ניתוק').last);
      await settleSettings(tester);
      expect(repo.calls, contains('revokeAccessToken b'));
      expect(find.text('מחוברים (2)'), findsOneWidget);
    });

    testWidgets('the ended ones show three, and the rest on request', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(tokens: many()), at: SettingsPaths.ai, size: const Size(1440, 1400));
      expect(find.text('נותק'), findsNWidgets(2));
      expect(find.text('פג תוקף'), findsOneWidget);
      await tester.tap(button('עוד 2 מנותקים'));
      await settleSettings(tester);
      expect(find.text('נותק'), findsNWidgets(4));
      await tester.tap(button('הצגת האחרונים בלבד'));
      await settleSettings(tester);
      expect(find.text('נותק'), findsNWidgets(2));
    });

    testWidgets('with nothing connected it offers the first one, and the command line opens in place', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.ai, size: wide);
      expect(find.text('חיבור עוזר ראשון'), findsOneWidget);
      expect(find.textContaining('עוד לא חיברתם עוזר'), findsOneWidget);
      expect(find.text('Gemini'), findsNothing);
      await tester.tap(commandLine());
      await settleSettings(tester);
      expect(find.text('Gemini'), findsOneWidget);
      expect(find.text('Claude'), findsNWidgets(2));
    });

    testWidgets('both levels stand with what they mean, a refusal stays in the dialog, and the command stands under its step', (tester) async {
      final repo = FakeSettingsRepository(errors: {'createAccessToken': AppError.network});
      await pumpSettings(tester, repo, at: SettingsPaths.ai, size: wide);
      await openMake(tester, 'Gemini');
      expect(find.textContaining('הודעות וואטסאפ אמיתיות'), findsOneWidget);
      expect(find.textContaining('לא משנה כלום'), findsOneWidget);
      await tester.tap(find.text('נציג צוות'));
      await tester.tap(find.text('ללא הגבלה'));
      await settleSettings(tester);
      await tester.tap(button('יצירת גישה'));
      await settleSettings(tester);
      expect(find.text(AppError.network.message), findsOneWidget);
      repo.errors = {};
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await settleSettings(tester);
      expect(repo.calls, contains(allOf(startsWith('createAccessToken Gemini'), contains('access=staff days=null'))));
      final command = tester.getTopLeft(find.byType(AiCommandBlock)).dy;
      expect(command, greaterThan(tester.getTopLeft(find.textContaining('הדביקו את הפקודה')).dy));
      expect(command, lessThan(tester.getTopLeft(find.textContaining('הפעילו את Gemini CLI מחדש')).dy));
    });

    testWidgets('a tool without a name of its own is called an assistant, and both its lines are copied', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.ai, size: wide);
      await openMake(tester, 'אחר');
      expect(find.text('חיבור עוזר אחר'), findsOneWidget);
      expect(find.textContaining('ל-אחר'), findsNothing);
      await tester.tap(button('יצירת גישה'));
      await settleSettings(tester);
      expect(button('העתקת שתי השורות'), findsOneWidget);
    });

    testWidgets('a chat app is watched until it was approved and asked its first question', (tester) async {
      final repo = FakeSettingsRepository();
      await pumpSettings(tester, repo, at: SettingsPaths.ai, size: wide);
      await tester.tap(within(line('Claude'), 'חיבור'));
      await settleSettings(tester);
      expect(find.textContaining('Claude יפתח חלון כניסה'), findsOneWidget);
      expect(find.textContaining('ממתין לחיבור של Claude'), findsOneWidget);
      AccessToken made({DateTime? used}) =>
          AccessToken(id: 'n', name: 'Claude · 24.12.26', prefix: 'ink_', createdAt: DateTime.now(), lastUsedAt: used);
      repo.tokenList.add(made());
      await tester.pump(const Duration(seconds: 5));
      await settleSettings(tester);
      expect(find.textContaining('ממתין לשאלה הראשונה של Claude'), findsOneWidget);
      repo.tokenList[0] = made(used: DateTime.now());
      await tester.pump(const Duration(seconds: 5));
      await settleSettings(tester);
      expect(find.text('Claude מחובר'), findsOneWidget);
      await tester.tap(button('סיום'));
      await settleSettings(tester);
      expect(find.text('מחוברים (1)'), findsOneWidget);
    });

    testWidgets('an artist who came by a link reads why the page is empty', (tester) async {
      await pumpSettings(tester, FakeSettingsRepository(), at: SettingsPaths.ai, role: StaffRole.staff, size: wide);
      expect(find.text('העמוד הזה לבעלים ולמנהלים'), findsOneWidget);
      expect(find.text('Claude'), findsNothing);
    });

    for (final window in const [Size(1024, 700), Size(1100, 768), Size(1920, 1080)]) {
      testWidgets('holds a long name and its dialogs in ${window.width.toInt()} by ${window.height.toInt()}', (tester) async {
        await pumpSettings(tester, FakeSettingsRepository(tokens: many()), at: SettingsPaths.ai, size: window);
        expect(find.textContaining('MacBook Pro'), findsOneWidget);
        await tester.ensureVisible(find.text('שורת פקודה (מתקדם)'));
        await settleSettings(tester);
        await tester.tap(find.text('שורת פקודה (מתקדם)'));
        await settleSettings(tester);
        final connect = within(line('Codex של OpenAI'), 'חיבור');
        await tester.ensureVisible(connect);
        await settleSettings(tester);
        await tester.tap(connect);
        await settleSettings(tester);
        await tester.tap(button('יצירת גישה'));
        await settleSettings(tester);
        expect(find.byType(AiCommandBlock), findsOneWidget);
      });
    }
  });

  test('the demo studio has accesses to list, makes one, and refuses to end one twice', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    Future<SettingsRepository> repo(String preset) async {
      final c = ApiClient(
        config: const AppConfig(apiBaseUrl: 'http://unused', useMockApi: true),
        session: const NoSession(),
        adapter: MockApiAdapter(presetId: preset, latency: Duration.zero),
      );
      await mockSignIn(c);
      return SettingsRepository(c);
    }

    final r = await repo(MockPreset.defaultId);
    final before = await r.accessTokens();
    expect(before.where((t) => t.isActive()), hasLength(2));
    expect(before.first.name, startsWith('Claude · '));
    final made = await r.createAccessToken(name: 'Gemini · 1.1.27', access: AiAccess.staff, expiresInDays: 30);
    expect((await r.accessTokens()).first.id, made.token.id);
    await r.revokeAccessToken(made.token.id);
    expect((await r.accessTokens()).first.isActive(), isFalse);
    await expectLater(r.revokeAccessToken(made.token.id), throwsA(isA<AppError>().having((e) => e.code, 'code', 'access_token_not_found')));
    expect(await (await repo('empty_studio')).accessTokens(), isEmpty);
    expect(await (await repo('edge_content')).accessTokens(), hasLength(13));
  });
}
