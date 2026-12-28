import 'dart:io';

import 'package:path_provider/path_provider.dart';

/// Where the program keeps what it needs, and where the finished file goes.
class Folders {
  Folders(this.own, {this.downloads});

  static Future<Folders> ofThisComputer() async =>
      Folders(await getApplicationSupportDirectory(), downloads: await getDownloadsDirectory());

  /// The program's own folder.
  final Directory own;

  /// Null on a computer that has none.
  final Directory? downloads;

  RandomAccessFile? _held;

  /// The iPhones that trust this computer, so that the question comes up once.
  String get state => _inside('phones');

  /// The engine works in a folder of its own in here, and removes it before it says how the work ended.
  String get work => _inside('work');

  File get _fresh => File(_inside('whatsapp-chats.json'));

  String get output => _fresh.path;

  String _inside(String name) => '${own.path}${Platform.pathSeparator}$name';

  /// Removes what a run that was cut off (the power went out) left behind: somebody's private chats. While another window of
  /// the program is open they are its own work, and stay.
  Future<void> clean() async {
    await own.create(recursive: true);
    try {
      _held = await (await File(_inside('open')).open(mode: FileMode.write)).lock();
    } on FileSystemException {
      return;
    }
    final work = Directory(this.work);
    if (await work.exists()) await work.delete(recursive: true);
    if (await _fresh.exists()) await _fresh.delete();
  }

  Future<void> close() async {
    final held = _held;
    _held = null;
    await held?.close();
  }

  /// Moves the finished file to the downloads folder. Null when it cannot stand there, and it waits at [output].
  Future<File?> keep(DateTime day) async {
    final downloads = this.downloads;
    if (downloads == null) return null;
    try {
      await downloads.create(recursive: true);
      final file = await _free(downloads, fileName(day));
      await _fresh.copy(file.path);
      await _fresh.delete();
      return file;
    } on FileSystemException {
      return null;
    }
  }

  static String fileName(DateTime day) => 'whatsapp-chats-${day.toIso8601String().substring(0, 10)}.json';

  /// The first name that no file has yet: an earlier export is never written over.
  Future<File> _free(Directory folder, String name) async {
    final dot = name.lastIndexOf('.');
    for (var i = 1; ; i++) {
      final file = File('${folder.path}${Platform.pathSeparator}${i == 1 ? name : '${name.substring(0, dot)} ($i)${name.substring(dot)}'}');
      if (!await file.exists()) return file;
    }
  }
}
