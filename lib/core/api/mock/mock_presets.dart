import 'dart:convert';

import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/services.dart' show AssetBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_dataset.dart';

/// A named starting state for the offline (mock) API: who is signed up, which studio, how much data, and what breaks.
///
/// A preset is one file, `assets/mock/presets/<id>.json`, listed in `assets/mock/presets/index.json`. It never copies
/// the base data; it only says what differs from it:
///
/// - `needsBootstrap`: the server has no owner yet (the app opens the first-owner setup).
/// - `defaultRole`: the role of whoever signs in with an email that is not on the team (`owner` when absent).
/// - `latencyMs`: how long each answer takes.
/// - `patch`: `{ "<path under assets/mock>": { fields } }`, shallow-merged onto that base file.
/// - `files`: `{ "<path under assets/mock>": json }`, replaces that base file completely.
/// - `dataset`: a generated, deterministic studio (team, customers with projects and payments, conversations); see
///   [MockDataset]. It fills the standard seed files, but `files` and `patch` still win over it.
/// - `setup`: the state behind the setup checklist card (see `setup_mock.dart`).
/// - `faults`: requests that fail on purpose (server errors, no connection).
///
/// A file that a preset does not mention is read from the base seed, so a new area (projects, calendar, ...) that adds
/// its JSON under `assets/mock/<area>/` is served by every preset right away and can be changed per preset with
/// `files` or `patch`, with no change to this code.
class MockPreset {
  MockPreset._({
    required this.id,
    required this.label,
    required this.description,
    required this.needsBootstrap,
    required this.defaultRole,
    required this.latency,
    required this._files,
    required this._patch,
    required this._dataset,
    required this.setup,
    required this.faults,
  });

  static const defaultId = 'standard';
  static const _dir = 'assets/mock/presets';

  final String id;
  final String label;
  final String description;
  final bool needsBootstrap;

  /// `owner`, `admin` or `staff`: who an unknown email signs in as. Null means the owner.
  final String? defaultRole;
  final Duration latency;
  final Map<String, dynamic> setup;
  final List<MockFault> faults;

  final Map<String, Object?> _files;
  final Map<String, Map<String, dynamic>> _patch;
  final MockDataset? _dataset;
  Map<String, Object?>? _generated;

  /// Reads `assets/mock/presets/<id>.json`. An unknown id is an error, so a typo in a URL or a test never silently
  /// runs the wrong data.
  static Future<MockPreset> load(AssetBundle bundle, String id) async {
    final String text;
    try {
      text = await bundle.loadString('$_dir/$id.json');
    } catch (_) {
      throw ArgumentError.value(id, 'preset', 'No such mock preset. Known: see $_dir/index.json');
    }
    final j = jsonDecode(text) as Map<String, dynamic>;
    return MockPreset._(
      id: id,
      label: j['label'] as String? ?? id,
      description: j['description'] as String? ?? '',
      needsBootstrap: j['needsBootstrap'] as bool? ?? false,
      defaultRole: j['defaultRole'] as String?,
      latency: Duration(milliseconds: (j['latencyMs'] as num?)?.toInt() ?? 250),
      files: {for (final e in ((j['files'] as Map?) ?? const {}).entries) e.key as String: e.value},
      patch: {for (final e in ((j['patch'] as Map?) ?? const {}).entries) e.key as String: Map<String, dynamic>.from(e.value as Map)},
      dataset: j['dataset'] == null ? null : MockDataset(Map<String, dynamic>.from(j['dataset'] as Map)),
      setup: Map<String, dynamic>.from((j['setup'] as Map?) ?? const {}),
      faults: [for (final f in ((j['faults'] as List?) ?? const [])) MockFault.fromJson(Map<String, dynamic>.from(f as Map))],
    );
  }

  /// The presets the picker offers, in file order.
  static Future<List<MockPresetInfo>> index(AssetBundle bundle) async {
    final list = jsonDecode(await bundle.loadString('$_dir/index.json')) as List;
    return [for (final e in list.cast<Map<String, dynamic>>()) MockPresetInfo.fromJson(e)];
  }

  /// The preset's own version of a seed file (`customers/list.json`, ...), or null when the base seed is used.
  Object? fileFor(String relative) {
    if (_files.containsKey(relative)) return _files[relative];
    final dataset = _dataset;
    if (dataset == null) return null;
    return (_generated ??= dataset.build())[relative];
  }

  /// Fields to merge over the base seed file, or null.
  Map<String, dynamic>? patchFor(String relative) => _patch[relative];

  /// The first fault that fires for this request, or null. Counts the request against every rule that matches it.
  MockFault? faultFor(String method, String path) {
    MockFault? hit;
    for (final f in faults) {
      if (f.fires(method, path) && hit == null) hit = f;
    }
    return hit;
  }
}

/// One entry of `presets/index.json`.
class MockPresetInfo {
  const MockPresetInfo({required this.id, required this.label, required this.description, required this.group});

  factory MockPresetInfo.fromJson(Map<String, dynamic> j) => MockPresetInfo(
    id: j['id'] as String,
    label: j['label'] as String,
    description: j['description'] as String? ?? '',
    group: j['group'] as String? ?? '',
  );

  final String id;
  final String label;
  final String description;

  /// Headline the picker files it under (the first one of a run is shown as a section title).
  final String group;
}

/// A request that fails on purpose. `path` is a regular expression on the request path (`/v1/...`).
///
/// `kind` is `status` (answers `status` with a problem+json body) or `connection` (no answer at all, like a dead
/// network). It skips the first `after` matching requests, then fires on every `every`-th one (every one when null),
/// at most `times` times.
class MockFault {
  MockFault({
    required this.method,
    required this.path,
    required this.kind,
    required this.status,
    required this.after,
    required this.every,
    required this.times,
    required this.code,
    required this.detail,
  });

  factory MockFault.fromJson(Map<String, dynamic> j) => MockFault(
    method: (j['method'] as String? ?? '*').toUpperCase(),
    path: RegExp(j['path'] as String? ?? '.*'),
    kind: j['kind'] as String? ?? 'status',
    status: (j['status'] as num?)?.toInt() ?? 500,
    after: (j['after'] as num?)?.toInt() ?? 0,
    every: (j['every'] as num?)?.toInt(),
    times: (j['times'] as num?)?.toInt(),
    code: j['code'] as String? ?? 'server_error',
    detail: j['detail'] as String? ?? 'שגיאה בשרת (מדומה).',
  );

  final String method;
  final RegExp path;
  final String kind;
  final int status;
  final int after;
  final int? every;
  final int? times;
  final String code;
  final String detail;

  var _seen = 0;
  var _fired = 0;

  bool get isConnection => kind == 'connection';

  Map<String, dynamic> get problem => {'status': status, 'code': code, 'detail': detail};

  bool fires(String requestMethod, String requestPath) {
    if (method != '*' && method != requestMethod) return false;
    if (!path.hasMatch(requestPath)) return false;
    final n = ++_seen - after;
    if (n <= 0) return false;
    final e = every;
    if (e != null && n % e != 0) return false;
    if (times != null && _fired >= times!) return false;
    _fired++;
    return true;
  }
}

/// Which preset the running app uses. Resolution order: the page URL (`?preset=empty_studio`, web), then
/// `--dart-define=MOCK_PRESET=empty_studio`, then [MockPreset.defaultId].
///
/// Switching at run time goes through [select]; the app root rebuilds its provider scope on every change (see
/// `MockPresetHost`), so everything restarts from the new preset's data, signed out.
abstract final class MockPresetSelection {
  static const _fromDefine = String.fromEnvironment('MOCK_PRESET');

  static final ValueNotifier<String> current = ValueNotifier<String>(_initial());

  static String _initial() {
    final fromUrl = Uri.base.queryParameters['preset'];
    if (fromUrl != null && fromUrl.isNotEmpty) return fromUrl;
    return _fromDefine.isNotEmpty ? _fromDefine : MockPreset.defaultId;
  }

  static void select(String id) => current.value = id;
}

/// The preset the current provider scope was started with. Tests override it.
final mockPresetIdProvider = Provider<String>((ref) => MockPresetSelection.current.value);
