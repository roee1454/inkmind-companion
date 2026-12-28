import 'dart:io';

import 'package:chat_export/export/engine_events.dart';
import 'package:chat_export/export/export_step.dart';
import 'package:chat_export/export/problem.dart';
import 'package:chat_export/system/linux_tools.dart';
import 'package:chat_export/system/mac_tools.dart';
import 'package:chat_export/system/system_tools.dart';
import 'package:chat_export/system/windows_tools.dart';

import 'stand_ins.dart';

const _phone = PhoneSource(udid: 'x', name: 'iPhone של דנה', encrypted: false, apps: [WhatsApp.business]);
const _hardPhone = PhoneSource(udid: 'x', name: 'iPhone של דנה', encrypted: true, apps: WhatsApp.values);
final _backup = BackupSource(
  path: '/b',
  name: 'iPhone של דנה',
  date: DateTime(2026, 12, 3),
  encrypted: false,
  apps: const [WhatsApp.business],
);
final _lockedBackup = BackupSource(path: '/c', name: 'iPhone ישן', date: DateTime(2025, 6, 20), encrypted: true, apps: WhatsApp.values);
final _summary = ExportSummary(
  chats: 214,
  messages: 18420,
  named: 96,
  since: DateTime(2019, 2, 3),
  until: DateTime(2026, 12, 28),
  groups: 12,
  withoutNumber: 2,
);
final _windows = WindowsTools(HandCommands()), _linux = LinuxTools(HandCommands()), _mac = MacTools(HandCommands());

/// Every step the person can stand at, by a name, on the computer it happens on.
final Map<String, (ExportStep, SystemTools?)> everyStep = {
  'phone-none': (const PhoneStep(DeviceState.none), null),
  'phone-several': (const PhoneStep(DeviceState.several), null),
  'phone-trust': (const PhoneStep(DeviceState.trust, name: 'iPhone של דנה'), null),
  'phone-denied': (const PhoneStep(DeviceState.denied), null),
  'phone-locked': (const PhoneStep(DeviceState.locked), null),
  'phone-reading': (const PhoneStep(DeviceState.reading, name: 'iPhone של דנה'), null),
  'driver-windows': (const PhoneStep(DeviceState.noDriver, support: PhoneSupport.missing), _windows),
  'driver-windows-failed': (const PhoneStep(DeviceState.noDriver, support: PhoneSupport.missing, fixFailed: true), _windows),
  'driver-windows-stopped': (const PhoneStep(DeviceState.noDriver, support: PhoneSupport.stopped), _windows),
  'driver-linux-fixing': (const PhoneStep(DeviceState.noDriver, support: PhoneSupport.missing, fixing: true), _linux),
  'ready': (const ReadyStep(_phone, app: WhatsApp.business), null),
  'ready-both-password': (const ReadyStep(_hardPhone, app: WhatsApp.business, wrongPassword: true), null),
  'ready-backup': (ReadyStep(_backup, app: WhatsApp.business), null),
  'backups': (BackupsStep([_backup, _lockedBackup]), null),
  'backups-looking': (const BackupsStep(null), null),
  'backups-none': (const BackupsStep([], nothingThere: true), null),
  'backups-closed': (const BackupsStep([], closed: true), _mac),
  'copy-connecting': (const CopyStep(_phone, stage: ExportStage.connecting), null),
  'copy-passcode': (const CopyStep(_phone, stage: ExportStage.copying, passcode: true), null),
  'copy-start': (const CopyStep(_phone, stage: ExportStage.copying, percent: 1.2), null),
  'copy-middle': (const CopyStep(_phone, stage: ExportStage.copying, percent: 42.4, left: Duration(minutes: 12)), null),
  'copy-stop': (const CopyStep(_phone, stage: ExportStage.copying, percent: 42.4, left: Duration(minutes: 12), asksToStop: true), null),
  'copy-reading': (const CopyStep(_phone, stage: ExportStage.reading, percent: 100), null),
  'done': (DoneStep(_summary, file: File('/home/dana/Downloads/whatsapp-chats-2026-12-28.json'), fromPhone: true), null),
  'done-unsaved': (DoneStep(_summary, file: null, fromPhone: false, saveFailed: true), null),
  for (final problem in ExportProblem.values)
    'problem-${problem.code}': (ProblemStep(problem, detail: 'ValueError: made up', source: _phone), null),
  'problem-backup': (ProblemStep(ExportProblem.notABackup, source: _backup), null),
  'problem-closed': (ProblemStep(ExportProblem.noAccess, source: _backup), _mac),
};
