import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chats/logic/pick/system_files_io.dart' if (dart.library.js_interop) '../../chats/logic/pick/system_files_web.dart';

/// Opens the device's file picker and answers with the file's bytes; null when nothing was picked. The browser's menu
/// opens from the given place, the button that was pressed. A seam, so tests pick without a platform.
typedef PastFilePicker = Future<Uint8List?> Function(Rect? anchor);

final pastFilePickerProvider = Provider<PastFilePicker>((_) => (anchor) async => (await pickSystemFiles(anchor: anchor, quality: 100)).firstOrNull?.bytes);
