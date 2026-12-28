import 'dart:io';

import '../system/system_tools.dart';
import 'engine_events.dart';
import 'problem.dart';

/// Where the person stands. Each has a view of its own in screens/.
sealed class ExportStep {
  const ExportStep();
}

/// Waiting for an iPhone that can be read.
class PhoneStep extends ExportStep {
  const PhoneStep(this.state, {this.name, this.support = PhoneSupport.working, this.fixing = false, this.fixFailed = false});

  /// Null until the first look ends.
  final DeviceState? state;

  /// The iPhone's own name, once it told it.
  final String? name;

  /// What to repair when [state] is [DeviceState.noDriver], and how the repair goes.
  final PhoneSupport support;
  final bool fixing;
  final bool fixFailed;
}

/// Choosing a backup that is already on this computer.
class BackupsStep extends ExportStep {
  const BackupsStep(this.backups, {this.closed = false, this.nothingThere = false});

  /// Null while they are being looked for.
  final List<BackupSource>? backups;

  /// The system does not let this program look in the usual place.
  final bool closed;

  /// The folder that was just picked has no backup in it.
  final bool nothingThere;
}

/// Everything is there, and the person starts.
class ReadyStep extends ExportStep {
  const ReadyStep(this.source, {required this.app, this.wrongPassword = false});

  final ChatSource source;

  /// The WhatsApp to take the chats of.
  final WhatsApp app;

  /// The password that was just given is not the backup's.
  final bool wrongPassword;

  ReadyStep withApp(WhatsApp app) => ReadyStep(source, app: app, wrongPassword: wrongPassword);
}

class CopyStep extends ExportStep {
  const CopyStep(
    this.source, {
    required this.stage,
    this.percent = 0,
    this.left,
    this.passcode = false,
    this.asksToStop = false,
    this.stopping = false,
  });

  final ChatSource source;
  final ExportStage stage;
  final double percent;

  /// How long it still takes; null while nobody can tell.
  final Duration? left;

  /// The iPhone waits for its passcode.
  final bool passcode;

  /// The person asked to stop, or to close the window, and was asked whether they mean it.
  final bool asksToStop;
  final bool stopping;

  CopyStep copyWith({ExportStage? stage, double? percent, Duration? left, bool? passcode, bool? asksToStop, bool? stopping}) => CopyStep(
    source,
    stage: stage ?? this.stage,
    percent: percent ?? this.percent,
    left: left ?? this.left,
    passcode: passcode ?? this.passcode,
    asksToStop: asksToStop ?? this.asksToStop,
    stopping: stopping ?? this.stopping,
  );
}

class DoneStep extends ExportStep {
  const DoneStep(this.summary, {required this.file, required this.fromPhone, this.saveFailed = false});

  final ExportSummary summary;

  /// Null when it could not stand in the downloads folder: the person picks where it goes.
  final File? file;

  /// There is a cable to pull out.
  final bool fromPhone;

  /// The place that was picked did not take the file.
  final bool saveFailed;
}

class ProblemStep extends ExportStep {
  const ProblemStep(this.problem, {this.detail = '', this.source});

  final ExportProblem problem;
  final String detail;

  /// What was being copied; null when it did not come that far.
  final ChatSource? source;
}
