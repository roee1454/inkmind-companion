import 'problem.dart';

/// The two WhatsApps an iPhone can have, by the engine's names.
enum WhatsApp {
  business('whatsapp_business', 'WhatsApp Business'),
  personal('whatsapp', 'WhatsApp');

  const WhatsApp(this.id, this.label);

  final String id;
  final String label;

  static List<WhatsApp> listOf(Object? ids) => [
    for (final app in values)
      if ((ids as List? ?? const []).contains(app.id)) app,
  ];
}

/// Where the chats come from.
sealed class ChatSource {
  const ChatSource({required this.name, required this.encrypted, required this.apps});

  final String name;

  /// Its backups have a password, which the engine needs.
  final bool encrypted;
  final List<WhatsApp> apps;
}

class PhoneSource extends ChatSource {
  const PhoneSource({required this.udid, required super.name, required super.encrypted, required super.apps});

  final String udid;
}

/// A backup of an iPhone that Finder or iTunes already left on this computer.
class BackupSource extends ChatSource {
  const BackupSource({required this.path, required this.date, required super.name, required super.encrypted, required super.apps});

  final String path;
  final DateTime? date;
}

enum DeviceState {
  noDriver('no_driver'),
  none('none'),
  several('several'),
  trust('trust'),
  denied('denied'),
  locked('locked'),
  reading('reading'),
  ready('ready');

  const DeviceState(this.code);

  final String code;
}

enum ExportStage { connecting, copying, reading }

/// What the engine found, for the last screen.
class ExportSummary {
  const ExportSummary({
    required this.chats,
    required this.messages,
    required this.named,
    this.since,
    this.until,
    this.groups = 0,
    this.withoutNumber = 0,
  });

  final int chats;
  final int messages;

  /// Chats that carry the name saved in the phone's contacts.
  final int named;
  final DateTime? since;
  final DateTime? until;

  /// Left out: group chats, and chats whose number WhatsApp does not tell.
  final int groups;
  final int withoutNumber;
}

/// One line of the engine's answer.
sealed class EngineEvent {
  const EngineEvent();

  /// Null for a line this version does not know.
  static EngineEvent? fromJson(Map<String, dynamic> json) => switch (json['event']) {
    'device' => DeviceChanged.fromJson(json),
    'stage' => StageStarted(ExportStage.values.byName(json['stage'] as String)),
    'progress' => Progressed((json['percent'] as num).toDouble()),
    'passcode' => PasscodeAsked(waiting: json['waiting'] == true),
    'backups' => BackupsFound([
      for (final backup in json['backups'] as List)
        BackupSource(
          path: backup['path'] as String,
          name: backup['device'] as String? ?? 'iPhone',
          date: DateTime.tryParse(backup['date'] as String? ?? '')?.toLocal(),
          encrypted: backup['encrypted'] == true,
          // An encrypted backup does not say what is in it until it is opened.
          apps: backup['encrypted'] == true ? WhatsApp.values : WhatsApp.listOf(backup['apps']),
        ),
    ], closed: json['closed'] == true),
    'done' => ExportDone(
      ExportSummary(
        chats: json['chats'] as int,
        messages: json['messages'] as int,
        named: json['named'] as int? ?? 0,
        since: DateTime.tryParse(json['since'] as String? ?? '')?.toLocal(),
        until: DateTime.tryParse(json['until'] as String? ?? '')?.toLocal(),
        groups: json['groups'] as int? ?? 0,
        withoutNumber: json['no_number'] as int? ?? 0,
      ),
    ),
    'error' => ExportFailed(ExportProblem.ofCode(json['problem']), json['detail'] as String? ?? ''),
    'cancelled' => const ExportCancelled(),
    _ => null,
  };
}

class DeviceChanged extends EngineEvent {
  const DeviceChanged(this.state, {this.name, this.phone});

  factory DeviceChanged.fromJson(Map<String, dynamic> json) {
    final state = DeviceState.values.firstWhere((s) => s.code == json['state'], orElse: () => DeviceState.none);
    final name = json['name'] as String?;
    return DeviceChanged(
      state,
      name: name,
      phone: state != DeviceState.ready
          ? null
          : PhoneSource(
              udid: json['udid'] as String,
              name: name ?? 'iPhone',
              encrypted: json['encrypted'] == true,
              apps: WhatsApp.listOf(json['apps']),
            ),
    );
  }

  final DeviceState state;
  final String? name;

  /// Set when [state] is [DeviceState.ready].
  final PhoneSource? phone;
}

class StageStarted extends EngineEvent {
  const StageStarted(this.stage);

  final ExportStage stage;
}

class Progressed extends EngineEvent {
  const Progressed(this.percent);

  /// 0 to 100, as the iPhone counts it.
  final double percent;
}

/// The iPhone waits for its passcode to be typed on it, or stopped waiting.
class PasscodeAsked extends EngineEvent {
  const PasscodeAsked({required this.waiting});

  final bool waiting;
}

class BackupsFound extends EngineEvent {
  const BackupsFound(this.backups, {required this.closed});

  final List<BackupSource> backups;

  /// A usual place for backups is there, and macOS does not let this program look inside.
  final bool closed;
}

/// The last event of a run is one of the next three.
class ExportDone extends EngineEvent {
  const ExportDone(this.summary);

  final ExportSummary summary;
}

class ExportFailed extends EngineEvent {
  const ExportFailed(this.problem, [this.detail = '']);

  final ExportProblem problem;

  /// For whoever helps, in English.
  final String detail;
}

class ExportCancelled extends EngineEvent {
  const ExportCancelled();
}
