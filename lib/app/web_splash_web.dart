import 'dart:js_interop';
import 'dart:js_interop_unsafe';

/// web/index.html sets `inkmindSplashDone` when its opening video starts fading out (or when it shows none, on a wide
/// screen). Until the page's script has run the flag is missing, which counts as not done.
bool webSplashDone() {
  final v = globalContext['inkmindSplashDone'];
  return v != null && v.isA<JSBoolean>() && (v as JSBoolean).toDart;
}
