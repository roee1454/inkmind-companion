import 'package:companion/core/auth/session.dart';
import 'package:companion/features/settings/data/settings_models.dart';
import 'package:companion/features/settings/logic/ai_agents.dart';
import 'package:companion/features/settings/settings_paths.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/finders.dart';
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
}
