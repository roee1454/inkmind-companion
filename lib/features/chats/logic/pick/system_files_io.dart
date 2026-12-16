import 'dart:typed_data';
import 'dart:ui' show Rect;

import 'package:file_picker/file_picker.dart';

/// The phone's own picker. Android re-encodes pictures at [quality] on the way out.
Future<List<({Uint8List bytes, String name})>> pickSystemFiles({Rect? anchor, required int quality}) async {
  final files = await FilePicker.pickFiles(compressionQuality: quality);
  return [for (final f in files) (bytes: await f.readAsBytes(), name: f.name)];
}
