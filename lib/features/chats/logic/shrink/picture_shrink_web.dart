import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:web/web.dart' as web;

/// The browser hands over the original photo (often 5 MB or more, which WhatsApp would only take as a file), so the
/// browser itself scales it on a canvas and saves it as JPEG. Null when the picture is already small or cannot be read.
Future<Uint8List?> shrinkPicture(Uint8List bytes, String mime, {required int maxSide, required double quality}) async {
  final url = web.URL.createObjectURL(web.Blob([bytes.toJS].toJS, web.BlobPropertyBag(type: mime)));
  try {
    final img = web.HTMLImageElement()..src = url;
    await img.decode().toDart;
    final w = img.naturalWidth, h = img.naturalHeight;
    if (w == 0 || h == 0) return null;
    final scale = (maxSide / (w > h ? w : h)).clamp(0.0, 1.0);
    if (scale == 1.0 && mime == 'image/jpeg' && bytes.length <= 2 * 1024 * 1024) return null;
    final canvas = web.HTMLCanvasElement()
      ..width = (w * scale).round()
      ..height = (h * scale).round();
    final ctx = canvas.getContext('2d')! as web.CanvasRenderingContext2D;
    ctx.drawImage(img, 0, 0, canvas.width, canvas.height);
    final done = Completer<web.Blob?>();
    canvas.toBlob(((web.Blob? b) => done.complete(b)).toJS, 'image/jpeg', quality.toJS);
    final blob = await done.future;
    if (blob == null) return null;
    final out = (await blob.arrayBuffer().toDart).toDart.asUint8List();
    return out.length < bytes.length || mime != 'image/jpeg' ? out : null;
  } on Object {
    return null;
  } finally {
    web.URL.revokeObjectURL(url);
  }
}
