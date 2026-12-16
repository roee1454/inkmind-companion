import 'dart:ui' as ui;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chat_models.dart';
import 'pick/system_files_io.dart' if (dart.library.js_interop) 'pick/system_files_web.dart';
import 'shrink/picture_shrink_io.dart' if (dart.library.js_interop) 'shrink/picture_shrink_web.dart';

/// The largest file the server sends (BC-069); a bigger one is refused here, before it uploads.
const attachmentMaxBytes = 25 * 1024 * 1024;

/// Photos are scaled to at most this many pixels on the long side and saved as JPEG at [_quality]: sharp enough to
/// zoom into on a phone, and small enough (about 1 MB) to go to WhatsApp as a picture rather than a file.
const _maxSide = 2560;
const _quality = 85;

/// Opens the system picker. A seam, so widget tests pick without a platform.
abstract interface class AttachmentPicker {
  /// The files picked, in order; empty when the person cancelled. [anchor] is the paperclip on screen, where the
  /// browser's menu should open from.
  Future<List<PickedAttachment>> pick({ui.Rect? anchor});
}

/// The phone's own picker, with no menu of ours before it: on an iPhone it offers the photo library, the camera and
/// files by itself, and Android opens its file picker with the gallery in it (owner, 2026-12-16).
class SystemAttachmentPicker implements AttachmentPicker {
  const SystemAttachmentPicker();

  @override
  Future<List<PickedAttachment>> pick({ui.Rect? anchor}) async {
    final files = await pickSystemFiles(anchor: anchor, quality: _quality);
    return [for (final f in files) await _describe(f.bytes, f.name)];
  }
}

/// A picked file with its content type, from its first bytes where they tell, else from its name; a picture also gets
/// its width and height, so its bubble has the right shape while it uploads.
Future<PickedAttachment> _describe(List<int> raw, String name) async {
  var bytes = raw is Uint8List ? raw : Uint8List.fromList(raw);
  var type = sniffMime(bytes) ?? mimeOfName(name);
  if (type.startsWith('image/') && type != 'image/gif') {
    final smaller = await shrinkPicture(bytes, type, maxSide: _maxSide, quality: _quality / 100);
    if (smaller != null) {
      bytes = smaller;
      type = 'image/jpeg';
    }
  }
  int? width, height;
  if (type == 'image/jpeg' || type == 'image/png' || type == 'image/gif' || type == 'image/webp') {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      width = descriptor.width;
      height = descriptor.height;
      descriptor.dispose();
      buffer.dispose();
    } on Object {
      // A picture the engine cannot read still goes; its bubble takes the default shape.
    }
  }
  return PickedAttachment(bytes: bytes, name: _withExtension(name, type), mime: type, width: width, height: height);
}

/// The type of the common files staff send, from their first bytes.
String? sniffMime(Uint8List b) {
  bool starts(List<int> sig, [int at = 0]) {
    if (b.length < at + sig.length) return false;
    for (var i = 0; i < sig.length; i++) {
      if (b[at + i] != sig[i]) return false;
    }
    return true;
  }

  if (starts([0xff, 0xd8, 0xff])) return 'image/jpeg';
  if (starts([0x89, 0x50, 0x4e, 0x47])) return 'image/png';
  if (starts([0x47, 0x49, 0x46, 0x38])) return 'image/gif';
  if (starts([0x52, 0x49, 0x46, 0x46]) && starts([0x57, 0x45, 0x42, 0x50], 8)) return 'image/webp';
  if (starts([0x25, 0x50, 0x44, 0x46])) return 'application/pdf';
  if (starts([0x66, 0x74, 0x79, 0x70], 4)) {
    final brand = String.fromCharCodes(b.sublist(8, 12));
    if (brand.startsWith('hei') || brand.startsWith('mif1') || brand.startsWith('heix')) return 'image/heic';
    if (brand.startsWith('qt')) return 'video/quicktime';
    return 'video/mp4';
  }
  return null;
}

const _byExtension = {
  'jpg': 'image/jpeg',
  'jpeg': 'image/jpeg',
  'png': 'image/png',
  'gif': 'image/gif',
  'webp': 'image/webp',
  'heic': 'image/heic',
  'pdf': 'application/pdf',
  'mp4': 'video/mp4',
  'mov': 'video/quicktime',
  'mp3': 'audio/mpeg',
  'm4a': 'audio/mp4',
  'doc': 'application/msword',
  'docx': 'application/vnd.openxmlformats-officedocument.wordprocessingml.document',
  'xls': 'application/vnd.ms-excel',
  'xlsx': 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  'txt': 'text/plain',
};

String mimeOfName(String name) => _byExtension[name.split('.').last.toLowerCase()] ?? 'application/octet-stream';

/// A photo the picker re-encoded keeps its old name ("IMG_1459.HEIC"); the customer should see the type it is now.
String _withExtension(String name, String mime) {
  final ext = switch (mime) {
    'image/jpeg' => 'jpg',
    'image/png' => 'png',
    _ => null,
  };
  if (ext == null) return name;
  final dot = name.lastIndexOf('.');
  final current = dot > 0 ? name.substring(dot + 1).toLowerCase() : '';
  if (current == ext || (ext == 'jpg' && current == 'jpeg')) return name;
  return '${dot > 0 ? name.substring(0, dot) : name}.$ext';
}

final attachmentPickerProvider = Provider<AttachmentPicker>((ref) => const SystemAttachmentPicker());
