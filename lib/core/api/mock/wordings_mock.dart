import '../../../features/settings/logic/wording_rules.dart';
import '../../../features/settings/data/template_wording_models.dart';

/// The WhatsApp template routes of the offline (mock) API: the wordings of the studio's own (BC-101) and the list of
/// templates staff may send, which is worked out from them, so both always tell the same story.
///
/// The seed, `assets/mock/whatsapp/wordings.json`, is the server's answer for a studio with a wording in each state:
/// one in use, one at Meta's review, one Meta filed as marketing and one it refused. Changes live for the life of the
/// app. Nobody plays Meta here: a wording sent from the app stays at review.
class WordingsMock {
  WordingsMock(this._fresh);

  /// Reads a data file with its `@now-…` times resolved (the adapter's own loader).
  final Future<Object?> Function(String relative) _fresh;

  List<Map<String, dynamic>>? _templates;
  List<String> _engine = const [];
  var _seq = 0;

  /// [configured]: the studio's WhatsApp line is connected. [member]: who is signed in.
  Future<Object?> handle(
    String name,
    Map<String, dynamic> body,
    Map<String, String> params, {
    required bool configured,
    required Map<String, dynamic>? member,
  }) async {
    if (_templates == null) {
      final seed = await _fresh('whatsapp/wordings.json') as Map<String, dynamic>;
      _engine = (seed['engine'] as List).cast<String>();
      _templates = (seed['templates'] as List).cast<Map<String, dynamic>>();
    }
    switch (name) {
      case 'wordings.templates':
        return _sendable(configured);
      case 'wordings.list':
        return {
          'canSubmit': configured,
          'templates': configured
              ? _templates
              : [
                  for (final t in _templates!)
                    {
                      ...t,
                      'languages': [
                        for (final l in _languages(t)) {'language': l['language'], 'original': null, 'sent': 'none', 'wordings': <Object>[]},
                      ],
                    },
                ],
        };
    }
    if (member?['role'] == 'staff') throw const WordingsMockProblem('forbidden_action');
    if (!configured) throw const WordingsMockProblem('whatsapp_not_configured');
    switch (name) {
      case 'wordings.submit':
        final template = _template(body['templateKey'] as String?);
        final language = _language(template, body['language'] as String? ?? 'he');
        final text = tidyWording(body['body'] as String? ?? '');
        final variables = [
          for (final v in (template['variables'] as List).cast<Map<String, dynamic>>())
            TemplateVariable(key: v['key'] as String, label: v['label'] as String, exampleHe: '', exampleEn: ''),
        ];
        final problem = wordingProblem(text, variables);
        if (problem != null) throw WordingsMockProblem('template_wording_invalid', problem);
        final wordings = _wordings(language);
        if (wordings.any((w) => w['state'] == 'waiting')) throw const WordingsMockProblem('template_wording_waiting');
        final wording = <String, dynamic>{
          'id': 'mock-wording-${++_seq}',
          'templateKey': template['key'],
          'language': language['language'],
          'body': text,
          'state': 'waiting',
          'inUse': false,
          'reason': null,
          'submittedAt': DateTime.now().toUtc().toIso8601String(),
          'decidedAt': null,
          'submittedByName': member?['name'],
        };
        wordings.insert(0, wording);
        return wording;
      case 'wordings.use':
        final language = _language(_template(body['templateKey'] as String?), body['language'] as String? ?? 'he');
        final id = body['wordingId'] as String?;
        final wordings = _wordings(language);
        final chosen = id == null ? null : wordings.where((w) => w['id'] == id).firstOrNull;
        if (id != null && chosen == null) throw const WordingsMockProblem('template_wording_not_found');
        if (chosen != null && chosen['state'] != 'approved') throw const WordingsMockProblem('template_wording_not_approved');
        for (final w in wordings) {
          w['inUse'] = w['id'] == id;
        }
        _settle(language);
        return null;
      case 'wordings.withdraw':
        for (final t in _templates!) {
          for (final l in _languages(t)) {
            final wordings = _wordings(l);
            final before = wordings.length;
            wordings.removeWhere((w) => w['id'] == params['id']);
            if (wordings.length == before) continue;
            _settle(l);
            return null;
          }
        }
        throw const WordingsMockProblem('template_wording_not_found');
    }
    return null;
  }

  static List<Map<String, dynamic>> _languages(Map<String, dynamic> template) =>
      (template['languages'] as List).cast<Map<String, dynamic>>();

  static List<Map<String, dynamic>> _wordings(Map<String, dynamic> language) {
    final list = language['wordings'] as List;
    if (list is List<Map<String, dynamic>>) return list;
    return language['wordings'] = list.cast<Map<String, dynamic>>().toList();
  }

  Map<String, dynamic> _template(String? key) =>
      _templates!.where((t) => t['key'] == key).firstOrNull ?? (throw const WordingsMockProblem('template_not_found'));

  static Map<String, dynamic> _language(Map<String, dynamic> template, String code) =>
      _languages(template).where((l) => l['language'] == code).firstOrNull ??
      (throw const WordingsMockProblem('template_not_found'));

  /// What customers get after a change: the wording in use, else the original when Meta approved it, else nothing.
  static void _settle(Map<String, dynamic> language) {
    final original = language['original'] as Map<String, dynamic>?;
    language['sent'] = _wordings(language).any((w) => w['inUse'] == true)
        ? 'wording'
        : original?['approved'] == true
        ? 'original'
        : 'none';
  }

  /// `GET /v1/whatsapp/templates`: one text per template and language that staff may send now, and the bot's catalog.
  Map<String, dynamic> _sendable(bool configured) {
    final templates = <Map<String, dynamic>>[];
    if (configured) {
      for (final t in _templates!) {
        final variables = (t['variables'] as List).cast<Map<String, dynamic>>();
        for (final l in _languages(t)) {
          final inUse = _wordings(l).where((w) => w['inUse'] == true).firstOrNull;
          final original = l['original'] as Map<String, dynamic>?;
          final body = (inUse?['body'] ?? (original?['approved'] == true ? original!['body'] : null)) as String?;
          if (body == null) continue;
          // The original numbers its variables in the catalog's order; a wording, by where each first appears.
          final used = <String>{for (final m in RegExp(r'\{(\w+)\}').allMatches(body)) m.group(1)!}.toList();
          final order = inUse == null ? [for (final v in variables) v['key'] as String] : used;
          templates.add({
            'id': '${inUse?['id'] ?? t['key']}-${l['language']}',
            'name': inUse == null ? t['key'] : '${t['key']}_w${(inUse['id'] as String).hashCode.toRadixString(16)}',
            'key': t['key'],
            'custom': inUse != null,
            'displayName': t['label'],
            'description': t['description'],
            'language': l['language'],
            'category': 'UTILITY',
            'status': 'APPROVED',
            'bodyText': body.replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '{{${order.indexOf(m.group(1)!) + 1}}}'),
            'params': [
              for (final key in order)
                if (used.contains(key))
                  {
                    'index': order.indexOf(key) + 1,
                    'label': variables.firstWhere((v) => v['key'] == key)['label'],
                    'placeholder': '{{${order.indexOf(key) + 1}}}',
                  },
            ],
            'step': t['step'],
          });
        }
      }
    }
    return {
      'templates': templates,
      'hasApprovedTemplates': templates.isNotEmpty,
      'catalog': configured
          ? [
              for (final t in _templates!)
                if (_engine.contains(t['key']))
                  {
                    'name': t['key'],
                    'displayName': t['label'],
                    'description': t['description'],
                    'step': t['step'],
                    'approvedLanguages': [
                      for (final s in templates)
                        if (s['key'] == t['key']) s['language'],
                    ],
                  },
            ]
          : <Object>[],
    };
  }
}

/// A problem the wordings mock answers with (`assets/mock/errors/<file>.json`).
class WordingsMockProblem implements Exception {
  const WordingsMockProblem(this.file, [this.detail]);

  final String file;

  /// The answer's own words, where the server writes them per case (the rule a wording breaks).
  final String? detail;
}
