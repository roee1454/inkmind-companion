import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:web/web.dart' as web;

/// The browser's own picker, from a file input laid over [anchor] (the paperclip). Safari on iOS grows its menu out of
/// a picture of the input; for an input it does not paint (hidden, or opacity 0) it has no picture and grows the menu
/// out of a glass blob in the middle of the screen. So the input is painted, on top, with nothing in it to see.
Future<List<({Uint8List bytes, String name})>> pickSystemFiles({Rect? anchor, required int quality}) {
  _addStyle();
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true
    ..className = _inputClass;
  final r = anchor ?? Rect.fromLTWH(web.window.innerWidth - 56.0, web.window.innerHeight - 56.0, 44, 44);
  input.style
    ..position = 'fixed'
    ..left = '${r.left}px'
    ..top = '${r.top}px'
    ..width = '${r.width}px'
    ..height = '${r.height}px'
    ..pointerEvents = 'none'
    ..zIndex = '2147483647';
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

const _inputClass = 'inkmind-file-input';

/// The file input draws a button and the chosen file's name; both are made see-through, the input itself stays painted.
void _addStyle() {
  if (web.document.getElementById('$_inputClass-style') != null) return;
  final style = web.HTMLStyleElement()
    ..id = '$_inputClass-style'
    ..textContent = '.$_inputClass{margin:0;padding:0;border:0;background:transparent;color:transparent;font-size:0;'
        'overflow:hidden;-webkit-appearance:none;appearance:none}'
        '.$_inputClass::file-selector-button,.$_inputClass::-webkit-file-upload-button{opacity:0;border:0;'
        'background:transparent;color:transparent;width:100%;height:100%}';
  web.document.head!.appendChild(style);
}
