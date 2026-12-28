import 'dart:io';

/// Runs the computer's own programs. The one place that starts them, so a test can stand in for the computer.
class Commands {
  const Commands();

  /// True when the program ran and said that it worked.
  Future<bool> succeeds(String program, List<String> arguments) async {
    try {
      return (await Process.run(program, arguments)).exitCode == 0;
    } on ProcessException {
      return false; // there is no such program on this computer
    }
  }

  /// Starts a program that runs until it is stopped. Null when this computer does not have it.
  Future<Running?> start(String program, List<String> arguments) async {
    try {
      final process = await Process.start(program, arguments);
      process.stdout.drain<void>().ignore();
      process.stderr.drain<void>().ignore();
      return Running(process.kill);
    } on ProcessException {
      return null;
    }
  }

  Future<bool> exists(String file) => File(file).exists();
}

class Running {
  const Running(this.stop);

  final void Function() stop;
}
