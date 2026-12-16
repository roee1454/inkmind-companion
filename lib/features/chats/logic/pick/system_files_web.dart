import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:web/web.dart' as web;

/// The browser's own picker, from a file input laid over [anchor] (the paperclip). Safari on iOS opens its menu from
/// where the input is; a hidden input (what file_picker uses) has no place, so the menu grew out of a glass blob in
/// the middle of the screen and sat over the composer.
Future<List<({Uint8List bytes, String name})>> pickSystemFiles({Rect? anchor, required int quality}) {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true;
  final r = anchor ?? Rect.fromLTWH(web.window.innerWidth - 56.0, web.window.innerHeight - 56.0, 44, 44);
  input.style
    ..position = 'fixed'
    ..left = '${r.left}px'
    ..top = '${r.top}px'
    ..width = '${r.width}px'
    ..height = '${r.height}px'
    ..opacity = '0'
    ..pointerEvents = 'none'
    ..zIndex = '-1';
  final done = Completer<List<({Uint8List bytes, String name})>>();

  Future<void> read() async {
    final list = input.files;
    final out = <({Uint8List bytes, String name})>[];
    for (var i = 0; i < (list?.length ?? 0); i++) {
      final f = list!.item(i)!;
      out.add((bytes: (await f.arrayBuffer().toDart).toDart.asUint8List(), name: f.name));
    }
    return done.complete(out);
  }

  void finish(web.Event e) {
    input.remove();
    if (done.isCompleted) return;
    if (e.type == 'change') {
      read().catchError((Object err, StackTrace st) => done.isCompleted ? null : done.completeError(err, st));
    } else {
      done.complete(const []);
    }
  }

  input.addEventListener('change', finish.toJS);
  input.addEventListener('cancel', finish.toJS);
  // WebKit sends `change` only to an input that is in the document.
  web.document.body!.appendChild(input);
  input.click();
  return done.future;
}
