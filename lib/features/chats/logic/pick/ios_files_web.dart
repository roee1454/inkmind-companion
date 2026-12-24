import 'dart:typed_data';
import 'dart:ui' show VoidCallback;

import '../attachment_picker.dart' show AttachmentSource;

/// Never called: in a browser the picker is the browser's own (`pickSystemFiles`).
Future<List<({Uint8List? bytes, int size, String name})>> pickIosFiles(
  AttachmentSource source, {
  required int maxSide,
  required double quality,
  required int maxBytes,
  VoidCallback? onPreparing,
}) => throw UnsupportedError('pickIosFiles');
